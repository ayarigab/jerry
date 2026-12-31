//
//  Engine.swift
//  jerry
//
//  Created by Ayariga Bright on 30/12/2026.
//

import AppKit
import Combine

// Drops pointer and scroll events while a gesture is captured. Needs Accessibility.
final class CursorLock {
    static let shared = CursorLock()
    private var tap: CFMachPort?
    private var anchor: CGPoint?
    var ready: Bool { tap != nil }

    func install() {
        guard tap == nil else { return }
        let types: [CGEventType] = [.mouseMoved, .leftMouseDragged, .scrollWheel]
        let mask = types.reduce(CGEventMask(0)) { $0 | (CGEventMask(1) << $1.rawValue) }
        tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: mask, callback: { _, type, event, _ in CursorLock.shared.filter(type, event) },
            userInfo: nil)
        guard let port = tap else { return }
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, port, 0), .commonModes)
        CGEvent.tapEnable(tap: port, enable: false)
    }

    private func filter(_ type: CGEventType, _ event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if anchor != nil, let port = tap { CGEvent.tapEnable(tap: port, enable: true) }
        } else if let point = anchor {
            CGWarpMouseCursorPosition(point)
            return nil
        }
        return Unmanaged.passUnretained(event)
    }

    func lock() {
        guard anchor == nil, let port = tap else { return }
        anchor = CGEvent(source: nil)?.location
        CGEvent.tapEnable(tap: port, enable: true)
    }
    func unlock() {
        anchor = nil
        if let port = tap { CGEvent.tapEnable(tap: port, enable: false) }
        CGAssociateMouseAndMouseCursorPosition(1)
    }
}

#if DEBUG
final class Meter: ObservableObject {
    static let shared = Meter()
    @Published var pressure: Float = 0
    @Published var lastTouch = "none yet"
    @Published var lastAction = "none yet"
    var updated = Date.distantPast
}
#endif

final class Engine: ObservableObject {
    static let shared = Engine()
    @Published var deviceCount = 0
    @Published var paused = false
    @Published var unsupported = false
    private let backend = MultitouchBackend()
    private var badFrames = 0
    @Published var recording: UUID?

    private struct Session {
        let zone: Zone, fingers: Int, x0: Float, y0: Float
        var x: Float, y: Float
        let began = Date()
        var app: String? = nil
        var flags: UInt = 0
        var drawing = false
        var rules: [Rule] = []
        var path: [CGPoint] = []
        var pressed = false, fired = false, moved = false, captured = false, rejected = false
    }
    private var sessions: [Int: Session] = [:]
    func start() {
        guard backend.isSupported, badFrames < 20 else { unsupported = true; return }
        CursorLock.shared.install()
        deviceCount = backend.start()
    }

    func stop() {
        backend.stop()
        sessions = [:]; deviceCount = 0
        CursorLock.shared.unlock()
    }

    func layoutFailed() {
        badFrames += 1
        if badFrames == 20 { unsupported = true; stop() }
    }

    func handle(_ id: Int, _ touches: [Touch]) {
        let store = Store.shared
        guard !touches.isEmpty else {
            guard let s = sessions.removeValue(forKey: id) else { return }
            if s.captured { CursorLock.shared.unlock() }
            if s.drawing { finish(s); return }
            if !s.fired, !s.pressed, !s.moved, !s.rejected, Date().timeIntervalSince(s.began) < 0.25 {
                for r in s.rules where r.trigger == .tap { perform(r, true) }
            }
            return
        }
        let n = Float(touches.count)
        let x = touches.reduce(0) { $0 + $1.x } / n
        let y = touches.reduce(0) { $0 + $1.y } / n
        let pressure = touches.map(\.pressure).max() ?? 0
        #if DEBUG
        if NSApp.isActive, Date().timeIntervalSince(Meter.shared.updated) > 0.15 {
            Meter.shared.pressure = pressure
            Meter.shared.updated = Date()
        }
        #endif
        let buttonDown = CGEventSource.buttonState(.combinedSessionState, button: .left)

        let old = sessions[id]
        if old == nil || (touches.count > old!.fingers && !old!.captured) {
            let e = Float(store.edge)
            let zone: Zone = x < e ? .left : x > 1 - e ? .right : y > 1 - e ? .top : y < e ? .bottom : .anywhere
            var new = Session(zone: zone, fingers: touches.count, x0: x, y0: y, x: x, y: y)
            new.rejected = buttonDown || (store.ignoreTyping &&
                CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown) < 0.3)
            new.app = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
            new.flags = NSEvent.modifierFlags.intersection([.command, .option, .control, .shift]).rawValue
            new.drawing = !shapeRules(new).isEmpty
            new.path = [CGPoint(x: CGFloat(x), y: CGFloat(y))]
            new.rules = matching(new)
            sessions[id] = new
            #if DEBUG
            Meter.shared.lastTouch = "\(zone.rawValue), \(touches.count) finger(s)"
            #endif
            return
        }
        guard var s = old, touches.count == s.fingers, !s.rejected else { return }
        defer { sessions[id] = s }

        if s.drawing {
            if buttonDown { s.rejected = true; return }
            if hypot(x - s.x0, y - s.y0) > 0.03 {
                s.captured = true
                CursorLock.shared.lock()
            }
            s.path.append(CGPoint(x: CGFloat(x), y: CGFloat(y)))
            return
        }

        let resting = !s.moved && Date().timeIntervalSince(s.began) > 0.8
        if hypot(x - s.x0, y - s.y0) > 0.03 { s.moved = true }
        let rules = s.rules
        if rules.isEmpty { return }
        // A one or two finger gesture in the middle of the pad would hijack normal use.
        let free = s.zone == .anywhere && s.fingers < 3
        let pressRules = rules.filter { $0.trigger == .press || $0.trigger == .pressSlide }

        if !s.pressed, pressure > Float(store.force), !pressRules.isEmpty, !free || pressRules[0].modifiers != 0 {
            s.pressed = true; s.captured = true
            s.x = x; s.y = y
            CursorLock.shared.lock()
            haptic()
            for r in pressRules where r.trigger == .press { perform(r, true); s.fired = true }
        }
        let wanted: Trigger = s.pressed ? .pressSlide : .slide
        let slides = rules.filter { $0.trigger == wanted && (!free || $0.modifiers != 0) }
        guard !slides.isEmpty else { return }
        let vertical = s.zone != .top && s.zone != .bottom

        if !s.captured {
            let along = abs(vertical ? y - s.y0 : x - s.x0)
            let across = abs(vertical ? x - s.x0 : y - s.y0)
            // Moving off the edge, dragging, or a hand that was resting is not a gesture.
            if buttonDown || (across > 0.03 && across > along) || (resting && s.moved) {
                s.rejected = true
                return
            }
            guard along > 0.03, along > across * 2 else { return }
            s.captured = true
            CursorLock.shared.lock()
        }
        let delta = vertical ? y - s.y : x - s.x
        guard abs(delta) >= Float(store.step) else { return }
        for r in slides where r.kind.repeats || !s.fired {
            perform(r, delta > 0)
            haptic()
            s.fired = true
        }
        s.x = x; s.y = y
    }

    // Shapes need held keys or 3+ fingers, so ordinary pointing is never read as drawing.
    private func shapeRules(_ s: Session) -> [Rule] {
        Store.shared.rules.filter {
            $0.trigger == .shape && ($0.enabled || $0.id == recording) && $0.fingers == s.fingers
                && $0.modifiers == s.flags && (s.flags != 0 || s.fingers >= 3)
                && ($0.id == recording || $0.app == nil || $0.app == s.app)
        }
    }

    private func finish(_ s: Session) {
        guard !s.rejected, let drawn = Shape.normalize(s.path) else { return }
        let rules = shapeRules(s)
        if let id = recording, rules.contains(where: { $0.id == id }),
           let i = Store.shared.rules.firstIndex(where: { $0.id == id }) {
            Store.shared.rules[i].shape = drawn
            recording = nil
            haptic()
            return
        }
        let scored = rules.compactMap { r in r.shape.map { (rule: r, score: Shape.score(drawn, $0)) } }
        guard let best = scored.min(by: { $0.score < $1.score }), best.score < 0.15 else {
            #if DEBUG
            Meter.shared.lastAction = "shape not recognised"
            #endif
            return
        }
        perform(best.rule, true)
        haptic()
    }

    private func perform(_ rule: Rule, _ forward: Bool) {
        #if DEBUG
        let blocked = AXIsProcessTrusted() ? "" : " (BLOCKED: no Accessibility)"
        Meter.shared.lastAction = "\(rule.kind.rawValue)\(blocked) at \(Date().formatted(date: .omitted, time: .standard))"
        #endif
        rule.run(forward: forward)
    }

    private func matching(_ s: Session) -> [Rule] {
        let flags = NSEvent.modifierFlags.intersection([.command, .option, .control, .shift]).rawValue
        return Store.shared.rules.filter {
            $0.enabled && $0.zone == s.zone && $0.fingers == s.fingers && $0.modifiers == flags
                && ($0.app == nil || $0.app == s.app)
        }
    }

    private func haptic() {
        if Store.shared.haptics {
            NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
        }
    }
}
