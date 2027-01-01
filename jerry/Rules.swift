//
//  Rules.swift
//  jerry
//
//  Created by Ayariga Bright on 30/12/2026.
//

import AppKit
import Combine

enum Zone: String, Codable, CaseIterable { case left, right, top, bottom, anywhere }
enum Trigger: String, Codable, CaseIterable { case slide, press, pressSlide, tap, shape, swipeLeft, swipeRight, swipeUp, swipeDown }
enum Kind: String, Codable, CaseIterable {
    case volume, brightness, keyboardLight, keystroke, open, shell, mute, playPause, nextTrack, previousTrack, middleClick, lockScreen, screenshot, missionControl, tabs, zoom, undoRedo, desktops, copy, paste, cut, selectAll, save, find, newTab, closeTab, reopenTab, back, forward, reload, spotlight, emoji, minimize, hideApp, quitApp, fullScreen, forceQuit, invertColors, screenZoom, voiceOver, leftHalf, rightHalf, topHalf, bottomHalf, topLeftQuarter, topRightQuarter, bottomLeftQuarter, bottomRightQuarter, leftThird, centerThird, rightThird, leftTwoThirds, rightTwoThirds, maximizeWindow, centerWindow, restoreWindow, nextDisplay, typeText, pasteText, appleShortcut, spotlightApps, spotlightClipboard, openJerry
    // key code and flags for slide up/right, then slide down/left
    // cmd 0x100000, shift 0x20000, option 0x80000, control 0x40000, arrows 0xA00000
    static let keys: [Kind: [(CGKeyCode, UInt64)]] = [
        .tabs: [(48, 0x40000), (48, 0x60000)], .zoom: [(24, 0x100000), (27, 0x100000)],
        .undoRedo: [(6, 0x120000), (6, 0x100000)], .desktops: [(124, 0xA40000), (123, 0xA40000)],
        .screenZoom: [(24, 0x180000), (27, 0x180000)],
        .copy: [(8, 0x100000)], .paste: [(9, 0x100000)], .cut: [(7, 0x100000)], .selectAll: [(0, 0x100000)],
        .save: [(1, 0x100000)], .find: [(3, 0x100000)], .newTab: [(17, 0x100000)], .closeTab: [(13, 0x100000)],
        .reopenTab: [(17, 0x120000)], .back: [(33, 0x100000)], .forward: [(30, 0x100000)], .reload: [(15, 0x100000)],
        .spotlight: [(49, 0x100000)], .emoji: [(49, 0x140000)], .minimize: [(46, 0x100000)],
        .hideApp: [(4, 0x100000)], .quitApp: [(12, 0x100000)], .fullScreen: [(3, 0x140000)],
        .forceQuit: [(53, 0x180000)], .invertColors: [(28, 0x1C0000)], .voiceOver: [(96, 0x900000)]
    ]
    var needsValue: Bool { [Kind.open, .shell, .typeText, .pasteText, .appleShortcut].contains(self) }
    var repeats: Bool { self == .volume || self == .brightness || self == .keyboardLight || (Kind.keys[self]?.count ?? 0) > 1 }
}

struct Rule: Codable, Identifiable {
    var id = UUID()
    var enabled = true
    var zone = Zone.left
    var trigger = Trigger.slide
    var fingers = 1
    var modifiers: UInt = 0
    var kind = Kind.brightness
    var value = ""          // keystroke "code:flags", app path or URL, or shell command
    var app: String?            // nil = all apps (optional keeps old saved rules loading)
    var excludedApps: [String]? // per-gesture excluded bundle IDs
    var invert: Bool?
    var shape: [Double]?

    func isAllowed(forApp frontApp: String?) -> Bool {
        // Apps listed under "Globally Excluded apps" block every gesture.
        let global = UserDefaults.standard.string(forKey: "excluded")?.split(separator: ",") ?? []
        if let frontApp, global.contains(Substring(frontApp)) { return false }
        if let frontApp, let excluded = excludedApps, excluded.contains(frontApp) {
            return false
        }
        return app == nil || app == frontApp
    }

    func run(forward direction: Bool) {
        let forward = direction != (invert ?? false)
        switch kind {
        case .openJerry: DispatchQueue.main.async { AppDelegate.shared?.show() }
        case .volume: mediaKey(forward ? 0 : 1)
        case .brightness: mediaKey(forward ? 2 : 3)
        case .keyboardLight: mediaKey(forward ? 21 : 22)
        case .keystroke:
            let p = value.split(separator: ":").compactMap { UInt64($0) }
            if p.count == 2 { press(CGKeyCode(p[0]), p[1]) }
        case .mute: mediaKey(7)
        case .playPause: mediaKey(16)
        case .nextTrack: mediaKey(17)
        case .previousTrack: mediaKey(18)
        case .lockScreen: press(12, 0x140000)    // ctrl-cmd-Q
        case .screenshot: press(23, 0x120000)    // cmd-shift-5
        case .missionControl:
            NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/Mission Control.app"))
        case .middleClick:
            let at = CGEvent(source: nil)?.location ?? .zero
            for type in [CGEventType.otherMouseDown, .otherMouseUp] {
                CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: at, mouseButton: .center)?
                    .post(tap: .cghidEventTap)
            }
        case .open:
            let url = value.hasPrefix("/") ? URL(fileURLWithPath: value) : URL(string: value)
            if url.map({ NSWorkspace.shared.open($0) }) != true { NSSound.beep() }
        case .shell:
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/bin/zsh")
            task.arguments = ["-c", value]
            runTimed(task)
        default: if !Actions.run(kind, value) { runShortcut(forward) }
        }
    }

    private func runShortcut(_ forward: Bool) {
        guard let pair = Kind.keys[kind] else { return }
        let key = forward ? pair[0] : pair[pair.count - 1]
        press(key.0, key.1)
    }

    private func press(_ code: CGKeyCode, _ flags: UInt64) {
        for down in [true, false] {
            let e = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: down)
            e?.flags = CGEventFlags(rawValue: flags)
            e?.post(tap: .cghidEventTap)
        }
    }

    private func mediaKey(_ key: Int) {
        for flags in [0xA00, 0xB00] {
            NSEvent.otherEvent(with: .systemDefined, location: .zero,
                modifierFlags: NSEvent.ModifierFlags(rawValue: UInt(flags)), timestamp: 0,
                windowNumber: 0, context: nil, subtype: 8, data1: key << 16 | flags, data2: -1)?
                .cgEvent?.post(tap: .cghidEventTap)
        }
    }
}

// Runs a command or Shortcut, reports failure, and stops it after 60 seconds.
func runTimed(_ task: Process) {
    task.terminationHandler = { if $0.terminationStatus != 0 { HUD.show(t("Command failed")) } }
    do { try task.run() } catch { NSSound.beep(); return }
    DispatchQueue.global().asyncAfter(deadline: .now() + 60) { if task.isRunning { task.terminate() } }
}

final class Store: ObservableObject {
    static let shared = Store()
    // Command + draw a J with two fingers. One finger would freeze the pointer during Command-clicks.
    static let openRule = Rule(zone: .anywhere, trigger: .shape, fingers: 2,
        modifiers: NSEvent.ModifierFlags.command.rawValue, kind: .openJerry,
        shape: Shape.normalize([(0.62, 0.75), (0.62, 0.40), (0.58, 0.30), (0.50, 0.26), (0.42, 0.30), (0.38, 0.40)]
            .map { CGPoint(x: $0.0, y: $0.1) }))
    static let defaults = [
        openRule,
        Rule(zone: .left, kind: .brightness),
        Rule(zone: .right, kind: .volume),
        Rule(zone: .top, kind: .keyboardLight)
    ]
    private static func read<T>(_ key: String, _ fallback: T) -> T {
        UserDefaults.standard.object(forKey: key) as? T ?? fallback
    }
    @Published var rules: [Rule] {
        didSet { scheduleSave() }
    }
    // Typing in a field changes rules on every key, so writes are grouped.
    private var pendingSave: DispatchWorkItem?
    private func scheduleSave() {
        pendingSave?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.save() }
        pendingSave = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: work)
    }
    func save() {
        pendingSave?.cancel()
        UserDefaults.standard.set(try? JSONEncoder().encode(rules), forKey: "rules")
    }
    @Published var edge: Double = Store.read("edge", 0.1) { didSet { UserDefaults.standard.set(edge, forKey: "edge") } }
    @Published var step: Double = Store.read("step", 0.06) { didSet { UserDefaults.standard.set(step, forKey: "step") } }
    @Published var force: Double = Store.read("force", 1.8) { didSet { UserDefaults.standard.set(force, forKey: "force") } }
    @Published var haptics: Bool = Store.read("haptics", true) { didSet { UserDefaults.standard.set(haptics, forKey: "haptics") } }

    @Published var ignoreTyping: Bool = Store.read("ignoreTyping", true) { didSet { UserDefaults.standard.set(ignoreTyping, forKey: "ignoreTyping") } }

    func exportRules() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "jerry_gestures.json"
        if panel.runModal() == .OK, let url = panel.url {
            try? JSONEncoder().encode(rules).write(to: url)
        }
    }
    func importRules() {
        let panel = NSOpenPanel()
        guard panel.runModal() == .OK, let url = panel.url,
              let data = try? Data(contentsOf: url),
              let new = try? JSONDecoder().decode([Rule].self, from: data) else { return }
        // Imported executable/keystroke rules start switched off so a shared file can't run code unreviewed.
        rules = new.map { r in var r = r; if r.kind.needsValue || r.kind == .keystroke { r.enabled = false }; return r }
    }

    private init() {
        let data = UserDefaults.standard.data(forKey: "rules")
        // keep a copy if saved gestures can no longer be read
        if let d = data, (try? JSONDecoder().decode([Rule].self, from: d)) == nil {
            UserDefaults.standard.set(d, forKey: "rules.backup")
        }
        rules = data.flatMap { try? JSONDecoder().decode([Rule].self, from: $0) } ?? Store.defaults
        // Add the J gesture once for people who already have saved gestures.
        if !UserDefaults.standard.bool(forKey: "addedOpenJerry") {
            if !rules.contains(where: { $0.kind == .openJerry }) {
                rules.insert(Store.openRule, at: 0)
                UserDefaults.standard.set(try? JSONEncoder().encode(rules), forKey: "rules")
            }
            UserDefaults.standard.set(true, forKey: "addedOpenJerry")
        }
    }
}
