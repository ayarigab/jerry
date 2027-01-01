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
        var movedAt: Date? = nil
        var drawing = false
        var rules: [Rule] = []
        var path: [CGPoint] = []
        var end: (x: Float, y: Float)? = nil
        var pressed = false, fired = false, moved = false, captured = false, rejected = false
    }
    private var sessions: [Int: Session] = [:]
    private var watcher: Timer?
    func start() {
        guard backend.isSupported, badFrames < 20 else { unsupported = true; return }
        CursorLock.shared.install()
        deviceCount = backend.start()
        // Picks up trackpads connected or removed while running.
        watcher = Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            guard let self, self.backend.changed() else { return }
            self.stop(); self.start()
        }
        watcher?.tolerance = 5   // lets macOS batch wake-ups
    }

    func stop() {
        watcher?.invalidate()
        backend.stop()
        sessions = [:]; deviceCount = 0
        HUD.endDraw()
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
            if s.drawing { HUD.endDraw() }
            if s.drawing {
                // A straight stroke is a swipe if one is set up, otherwise try the shapes.
                if recording != nil || !swipe(s, straightOnly: true) { finish(s) }
                return
            }
            if swipe(s) { return }
            if !s.fired, !s.pressed, !s.moved, !s.rejected, Date().timeIntervalSince(s.began) < 0.25 {
                if let r = s.rules.first(where: { $0.trigger == .tap }) { perform(r, true) }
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
            let front = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
            new.rejected = buttonDown || (store.ignoreTyping &&
                CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: .keyDown) < 0.3)
            new.app = front
            new.flags = heldFlags()
            new.drawing = !shapeRules(new).isEmpty || (recording != nil && (new.flags != 0 || new.fingers >= 3))
            new.path = [CGPoint(x: CGFloat(x), y: CGFloat(y))]
            new.end = (x, y)
            new.rules = matching(new)
            sessions[id] = new
            Log.add("touch \(zone.rawValue), fingers \(touches.count), keys \(new.flags), matches \(new.rules.count), drawing \(new.drawing), ignored \(new.rejected), app \(front ?? "-")")
            #if DEBUG
            Meter.shared.lastTouch = "\(zone.rawValue), \(touches.count) finger(s)"
            #endif
            return
        }
        guard var s = old, !s.rejected else { return }
        // Keep updating the latest endpoint even if a finger lifts on the final frame.
        guard touches.count == s.fingers else {
            sessions[id] = s
            return
        }
        s.end = (x, y)   // only full-finger frames, so lifting one finger can't skew the direction
        if s.movedAt == nil, hypot(x - s.x0, y - s.y0) > 0.03 { s.movedAt = Date() }
        defer { sessions[id] = s }

        if s.drawing {
            if buttonDown { s.rejected = true; HUD.endDraw(); Log.add("shape cancelled: click"); return }
            if hypot(x - s.x0, y - s.y0) > 0.03 {
                s.captured = true
                CursorLock.shared.lock()
            }
            // Skips near-identical points, so long strokes stay cheap.
            let point = CGPoint(x: CGFloat(x), y: CGFloat(y))
            if let last = s.path.last, hypot(point.x - last.x, point.y - last.y) < 0.006 { return }
            s.path.append(point)
            if s.captured { HUD.draw(s.path) }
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
            if let r = pressRules.first(where: { $0.trigger == .press }) { perform(r, true); s.fired = true }
        }
        let wanted: Trigger = s.pressed ? .pressSlide : .slide
        let slides = rules.filter { $0.trigger == wanted && (!free || $0.modifiers != 0) }
        let hasSwipe = rules.contains { $0.trigger.isSwipe }
        guard !slides.isEmpty else { return }
        let vertical = s.zone != .top && s.zone != .bottom

        if !s.captured {
            let along = abs(vertical ? y - s.y0 : x - s.x0)
            let across = abs(vertical ? x - s.x0 : y - s.y0)
            // Moving off the edge, dragging, or a hand that was resting is not a gesture.
            if (buttonDown && (pressRules.isEmpty || along > 0.08)) || (across > 0.05 && across > along)
                || (resting && s.moved && s.flags == 0) {
                Log.add("slide cancelled: along \(along), across \(across), click \(buttonDown)")
                s.rejected = true
                return
            }
            // Let a quick edge flick reach swipe(_:) unless it clearly continues as a slide.
            let captureThreshold: Float = hasSwipe ? max(Float(store.step) * 1.5, 0.14) : 0.03
            guard along > captureThreshold, along > across * 1.4 else { return }
            s.captured = true
            CursorLock.shared.lock()
        }
        let delta = vertical ? y - s.y : x - s.x
        let step = max(Float(store.step), 0.01)
        let count = Int(abs(delta) / step)
        guard count > 0 else { return }
        for r in slides where r.kind.repeats || !s.fired {
            // Fast slides give several steps; the remainder carries to the next frame.
            for _ in 0..<(r.kind.repeats ? min(count, 4) : 1) { perform(r, delta > 0) }
            haptic()
            s.fired = true
        }
        let used = Float(count) * step * (delta > 0 ? 1 : -1)
        if vertical { s.y += used } else { s.x += used }
    }

    private func heldFlags() -> UInt {
        UInt(CGEventSource.flagsState(.combinedSessionState).rawValue)
            & NSEvent.ModifierFlags([.command, .option, .control, .shift]).rawValue
    }

    // Shapes need held keys or 3+ fingers, so ordinary pointing is never read as drawing.
    private func shapeRules(_ s: Session) -> [Rule] {
        Store.shared.rules.filter {
            $0.trigger == .shape && ($0.enabled || $0.id == recording) && $0.fingers == s.fingers
                && $0.modifiers == s.flags && (s.flags != 0 || s.fingers >= 3)
                && ($0.id == recording || $0.isAllowed(forApp: s.app))
        }
    }

    private func finish(_ s: Session) {
        guard !s.rejected, s.movedAt != nil else { return }
        guard let drawn = Shape.normalize(s.path) else {
            if recording != nil { HUD.show(t("Draw a bigger shape")) }
            return
        }
        if let id = recording {
            guard let i = Store.shared.rules.firstIndex(where: { $0.id == id }) else { recording = nil; return }
            let rule = Store.shared.rules[i]
            guard rule.fingers == s.fingers, rule.modifiers == s.flags else {
                HUD.show(t("Use the gesture's finger count and Hold keys") + " (\(rule.fingers))")
                return
            }
            Store.shared.rules[i].shape = drawn
            recording = nil
            haptic()
            HUD.show(t("Shape saved"))
            return
        }
        let scored = shapeRules(s).compactMap { r -> (rule: Rule, score: Double)? in
            guard let shape = r.shape else { return nil }
            var score = Shape.score(drawn, shape)
            if r.kind == .openJerry, shape == Store.openRule.shape {
                score = Shape.jVariants.reduce(score) { min($0, Shape.score(drawn, $1)) }
            }
            return (r, score)
        }
        Log.add("shape scores: \(scored.map { "\($0.rule.kind.rawValue) \(String(format: "%.2f", $0.score))" }.joined(separator: ", ")) (needs < 0.20)")
        guard let best = scored.min(by: { $0.score < $1.score }), best.score < 0.2 else {
            HUD.show(t("shape not recognised"))
            return
        }
        perform(best.rule, true)
        haptic()
    }

    private func perform(_ rule: Rule, _ forward: Bool) {
        Log.add("run \(rule.kind.rawValue), forward \(forward)")
        #if DEBUG
        let blocked = AXIsProcessTrusted() ? "" : t(" (BLOCKED: no Accessibility)")
        Meter.shared.lastAction = "\(rule.kind.rawValue)\(blocked) at \(Date().formatted(date: .omitted, time: .standard))"
        #endif
        HUD.show(tEnum(rule.kind.rawValue))
        rule.run(forward: forward)
    }

    // One rule per trigger: an app-specific rule beats "all apps", then the upper one wins.
    private func matching(_ s: Session) -> [Rule] {
        let flags = heldFlags()
        let hits = Store.shared.rules.filter {
            $0.enabled && ($0.zone == s.zone || ($0.zone == .anywhere && $0.trigger.isSwipe))
                && $0.fingers == s.fingers && $0.modifiers == flags
                // Swipes always need a Hold key, and two or more fingers away from the edges.
                && (!$0.trigger.isSwipe || (flags != 0 && (s.zone != .anywhere || s.fingers >= 2))) && $0.isAllowed(forApp: s.app)
        }
        var seen = Set<Trigger>()
        return (hits.filter { $0.app != nil } + hits.filter { $0.app == nil })
            .filter { seen.insert($0.trigger).inserted }
    }

    // A quick, straight flick. In the middle of the pad it needs 3+ fingers or a Hold key,
    // so pointing and scrolling are never taken over.
    private func swipe(_ s: Session, straightOnly: Bool = false) -> Bool {
        // Timed from when movement starts, so resting a moment first is fine.
        guard !s.rejected, !s.fired, let end = s.end, let start = s.movedAt,
              Date().timeIntervalSince(start) < 0.6 else { return false }
        let dx = end.x - s.x0, dy = end.y - s.y0
        let major = max(abs(dx), abs(dy)), minor = min(abs(dx), abs(dy))
        guard major > 0.13, major > minor * 1.4 else { return false }
        if straightOnly {
            let length = zip(s.path, s.path.dropFirst()).reduce(CGFloat(0)) { $0 + hypot($1.1.x - $1.0.x, $1.1.y - $1.0.y) }
            guard CGFloat(hypot(dx, dy)) > length * 0.9 else { return false }
        }
        let wanted: Trigger = abs(dx) > abs(dy) ? (dx > 0 ? .swipeRight : .swipeLeft) : (dy > 0 ? .swipeUp : .swipeDown)
        guard let r = s.rules.first(where: { $0.trigger == wanted }) else { return false }
        perform(r, true)
        haptic()
        return true
    }

    private func haptic() {
        if Store.shared.haptics {
            NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
        }
    }
}
