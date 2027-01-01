//
//  Extras.swift
//  jerry
//
//  Created by Ayariga Bright on 31/12/2026.
//  Copyright © 2026 Naaba Techs LLC. All rights reserved.
//

import SwiftUI
import Combine

extension Trigger {
    var isSwipe: Bool { [.swipeLeft, .swipeRight, .swipeUp, .swipeDown].contains(self) }
}

enum Actions {
    // x, y, width, height as fractions of the screen, measured from the top left
    private static let slots: [Kind: [CGFloat]] = [
        .leftHalf: [0, 0, 0.5, 1], .rightHalf: [0.5, 0, 0.5, 1], .topHalf: [0, 0, 1, 0.5], .bottomHalf: [0, 0.5, 1, 0.5],
        .topLeftQuarter: [0, 0, 0.5, 0.5], .topRightQuarter: [0.5, 0, 0.5, 0.5],
        .bottomLeftQuarter: [0, 0.5, 0.5, 0.5], .bottomRightQuarter: [0.5, 0.5, 0.5, 0.5],
        .leftThird: [0, 0, 1/3, 1], .centerThird: [1/3, 0, 1/3, 1], .rightThird: [2/3, 0, 1/3, 1],
        .leftTwoThirds: [0, 0, 2/3, 1], .rightTwoThirds: [1/3, 0, 2/3, 1], .maximizeWindow: [0, 0, 1, 1]
    ]
    private static var previous: [(window: AXUIElement, frame: CGRect)] = []
    private static var pending: (count: Int, items: [NSPasteboardItem])?

    static func run(_ kind: Kind, _ value: String) -> Bool {
        switch kind {
        case .typeText: type(value)
        case .pasteText: paste(value)
        case .appleShortcut:
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/shortcuts")
            p.arguments = ["run", value]
            runTimed(p)
        case .spotlightApps: spotlight(tab: 18)
        case .spotlightClipboard: spotlight(tab: 21)
        case .centerWindow, .restoreWindow, .nextDisplay: window(kind)
        default:
            guard slots[kind] != nil else { return false }
            window(kind)
        }
        return true
    }

    private static func key(_ code: CGKeyCode, _ flags: CGEventFlags) {
        for down in [true, false] {
            let e = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: down)
            e?.flags = flags
            e?.post(tap: .cghidEventTap)
        }
    }

    private static func type(_ text: String) {
        let units = Array(text.utf16)
        for start in stride(from: 0, to: units.count, by: 20) {
            let chunk = Array(units[start..<min(start + 20, units.count)])
            for down in [true, false] {
                let e = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: down)
                e?.flags = []
                e?.keyboardSetUnicodeString(stringLength: chunk.count, unicodeString: chunk)
                e?.post(tap: .cghidEventTap)
            }
        }
    }

    // Pastes text, or the file itself when the value is a path to one.
    private static func paste(_ value: String) {
        let board = NSPasteboard.general
        // Back-to-back pastes keep the person's original clipboard.
        let saved: [NSPasteboardItem]
        if let p = pending, p.count == board.changeCount {
            saved = p.items
        } else {
            saved = (board.pasteboardItems ?? []).map { item in
                let copy = NSPasteboardItem()
                for type in item.types {
                    if let data = item.data(forType: type) { copy.setData(data, forType: type) }
                }
                return copy
            }
        }
        board.clearContents()
        if value.hasPrefix("/"), FileManager.default.fileExists(atPath: value) {
            board.writeObjects([URL(fileURLWithPath: value) as NSURL])
        } else {
            board.setString(value, forType: .string)
        }
        let mine = board.changeCount
        pending = (mine, saved)
        key(9, .maskCommand)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            guard pending?.count == mine else { return }
            pending = nil
            guard board.changeCount == mine, !saved.isEmpty else { return }  // don't overwrite a newer copy
            board.clearContents()
            board.writeObjects(saved)
        }
    }

    private static func spotlight(tab: CGKeyCode) {
        key(49, .maskCommand)
        if #available(macOS 26, *) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { key(tab, .maskCommand) }
        }
    }

    private static func window(_ kind: Kind) {
        guard let app = NSWorkspace.shared.frontmostApplication else { return }
        let ax = AXUIElementCreateApplication(app.processIdentifier)
        AXUIElementSetMessagingTimeout(ax, 0.3)          // a hung app must not stall Jerry
        var ref: CFTypeRef?
        guard AXUIElementCopyAttributeValue(ax, kAXFocusedWindowAttribute as CFString, &ref) == .success,
              let found = ref, CFGetTypeID(found) == AXUIElementGetTypeID() else { return NSSound.beep() }
        let w = found as! AXUIElement

        var origin = CGPoint.zero, size = CGSize.zero
        var p: CFTypeRef?, s: CFTypeRef?
        AXUIElementCopyAttributeValue(w, kAXPositionAttribute as CFString, &p)
        AXUIElementCopyAttributeValue(w, kAXSizeAttribute as CFString, &s)
        guard let pv = p, let sv = s else { return }
        AXValueGetValue(pv as! AXValue, .cgPoint, &origin)
        AXValueGetValue(sv as! AXValue, .cgSize, &size)
        let old = CGRect(origin: origin, size: size)

        guard let primary = NSScreen.screens.first?.frame.height else { return }
        let areas = NSScreen.screens.map { screen -> CGRect in
            let v = screen.visibleFrame
            return CGRect(x: v.minX, y: primary - v.maxY, width: v.width, height: v.height)
        }
        let i = areas.firstIndex { $0.contains(CGPoint(x: old.midX, y: old.midY)) } ?? 0
        let a = areas[i]
        let index = previous.firstIndex { CFEqual($0.window, w) }
        var target: CGRect
        switch kind {
        case .restoreWindow:
            guard let index else { return NSSound.beep() }
            target = previous.remove(at: index).frame
        case .centerWindow:
            target = CGRect(x: a.midX - old.width / 2, y: a.midY - old.height / 2, width: old.width, height: old.height)
        case .nextDisplay:
            let b = areas[(i + 1) % areas.count]
            target = CGRect(x: b.minX + (old.minX - a.minX) / a.width * b.width,
                            y: b.minY + (old.minY - a.minY) / a.height * b.height,
                            width: min(old.width, b.width), height: min(old.height, b.height))
        default:
            guard let f = slots[kind] else { return }
            target = CGRect(x: a.minX + f[0] * a.width, y: a.minY + f[1] * a.height,
                            width: f[2] * a.width, height: f[3] * a.height)
        }
        if kind != .restoreWindow, index == nil {
            previous.append((w, old))
            if previous.count > 50 { previous.removeFirst() }
        }

        if let to = AXValueCreate(.cgPoint, &target.origin), let dim = AXValueCreate(.cgSize, &target.size) {
            AXUIElementSetAttributeValue(w, kAXSizeAttribute as CFString, dim)
            AXUIElementSetAttributeValue(w, kAXPositionAttribute as CFString, to)
            AXUIElementSetAttributeValue(w, kAXSizeAttribute as CFString, dim)
        }
    }
}

// Newer gestures sit at the top of the list and win over identical ones below.
struct ConflictBadge: View {
    @ObservedObject private var store = Store.shared
    let rule: Rule

    private var overridden: Bool {
        guard rule.enabled, let i = store.rules.firstIndex(where: { $0.id == rule.id }) else { return false }
        let ruleEx = Set(rule.excludedApps ?? [])
        return store.rules[..<i].contains { r in
            guard r.enabled, r.trigger == rule.trigger, r.fingers == rule.fingers,
                r.modifiers == rule.modifiers, r.app == rule.app,
                Set(r.excludedApps ?? []) == ruleEx else { return false }
            guard r.trigger == .shape else { return r.zone == rule.zone }
            return Shape.score(r.shape ?? [], rule.shape ?? []) < 0.15
        }
    }

    var body: some View {
        if overridden {
            Label(t("Same gesture as one above. Only the upper one runs."), systemImage: "exclamationmark.triangle")
                .font(.caption).foregroundStyle(.orange)
        }
    }
}

struct ExcludedAppsView: View {
    @AppStorage("excluded") private var excluded = ""
    private var ids: [String] { excluded.split(separator: ",").map(String.init) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(ids, id: \.self) { id in
                HStack {
                    Text(id)
                    Spacer()
                    Button(t("Remove")) { excluded = ids.filter { $0 != id }.joined(separator: ",") }
                }
            }
            Menu(t("Add app")) {
                ForEach(NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }, id: \.processIdentifier) { app in
                    Button(app.localizedName ?? t("App")) {
                        guard let id = app.bundleIdentifier, !ids.contains(id) else { return }
                        excluded = (ids + [id]).joined(separator: ",")
                    }
                }
            }
            .fixedSize()
        }
    }
}

extension Store {
    func move(_ id: String, to target: UUID) {
        guard let from = rules.firstIndex(where: { $0.id.uuidString == id }),
              let to = rules.firstIndex(where: { $0.id == target }), from != to else { return }
        rules.move(fromOffsets: IndexSet(integer: from), toOffset: to > from ? to + 1 : to)
    }
}

enum Preset: String, CaseIterable {
    case browser = "Browser", editor = "Editor", media = "Media"

    func rules(for app: String) -> [Rule] {
        func swipe(_ trigger: Trigger, _ kind: Kind) -> Rule {
            Rule(zone: .anywhere, trigger: trigger, fingers: 2,
                 modifiers: NSEvent.ModifierFlags.option.rawValue, kind: kind, app: app)
        }
        switch self {
        case .browser:
            return [swipe(.swipeLeft, .back), swipe(.swipeRight, .forward), Rule(zone: .top, kind: .tabs, app: app)]
        case .editor:
            return [swipe(.swipeUp, .find), swipe(.swipeDown, .save), Rule(zone: .top, kind: .undoRedo, app: app)]
        case .media:
            return [swipe(.swipeLeft, .previousTrack), swipe(.swipeRight, .nextTrack), swipe(.swipeUp, .playPause)]
        }
    }
}

struct PresetMenu: View {
    var body: some View {
        Menu(t("Add preset")) {
            ForEach(Preset.allCases, id: \.self) { preset in
                Menu(t(preset.rawValue)) {
                    ForEach(NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }, id: \.processIdentifier) { running in
                        Button(running.localizedName ?? t("App")) { add(preset, running.bundleIdentifier) }
                    }
                }
            }
        }
        .fixedSize()
    }

    private func add(_ preset: Preset, _ app: String?) {
        guard let app else { return }
        let store = Store.shared
        // Gestures the app already has are left alone.
        let new = preset.rules(for: app).filter { n in
            !store.rules.contains { $0.app == app && $0.trigger == n.trigger && $0.zone == n.zone
                && $0.fingers == n.fingers && $0.modifiers == n.modifiers }
        }
        store.rules.insert(contentsOf: new, at: 0)
    }
}

// Opt-in, kept in memory only, and limited to the last 200 lines.
final class Log: ObservableObject {
    static let shared = Log()
    @Published private(set) var lines: [String] = []

    static func add(_ text: @autoclosure () -> String) {
        guard UserDefaults.standard.bool(forKey: "diagnostics") else { return }
        shared.lines.append("\(Date().formatted(date: .omitted, time: .standard))  \(text())")
        if shared.lines.count > 200 { shared.lines.removeFirst() }
    }
    func clear() { lines = [] }
}

struct DiagnosticsView: View {
    @ObservedObject private var log = Log.shared
    @AppStorage("diagnostics") private var on = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(t("Record diagnostics"), isOn: $on).toggleStyle(.switch)
            if !log.lines.isEmpty {
                ScrollView {
                    Text(log.lines.suffix(40).reversed().joined(separator: "\n"))
                        .font(.caption.monospaced()).textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(height: 140)
                HStack {
                    Button(t("Copy")) {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(log.lines.joined(separator: "\n"), forType: .string)
                    }
                    Button(t("Clear")) { log.clear() }
                }
            }
        }
    }
}

