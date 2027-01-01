//
//  jerryApp.swift
//  jerry
//
//  Created by Ayariga Bright on 30/12/2026.
//

import SwiftUI
import ServiceManagement
import Carbon.HIToolbox

@main
struct JerryApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    var body: some Scene { Settings { EmptyView() } }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuDelegate {
    static weak var shared: AppDelegate?
    private var item: NSStatusItem?
    private var hotKey: EventHotKeyRef?
    private var activity: NSObjectProtocol?
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ note: Notification) {
        NSApp.setActivationPolicy(.accessory)
        Self.applyTheme()
        Self.shared = self
        installStatusItem()
        registerHotKey()
        // Stops App Nap from delaying gestures while no window is open.
        activity = ProcessInfo.processInfo.beginActivity(
            options: .userInitiatedAllowingIdleSystemSleep, reason: "Trackpad gestures")
        // Cmd-Q closes the interface only. The gesture engine keeps running.
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
            guard flags == .command, event.charactersIgnoringModifiers?.lowercased() == "q",
                  NSApp.modalWindow == nil else { return event }
            self?.hideUI()
            return nil
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(didWake), name: NSWorkspace.didWakeNotification, object: nil)
        Engine.shared.start()
        requestPermission()
        Task { @MainActor in
            Updater.shared.autoCheck()
        }
    }

    private func installStatusItem() {
        guard item == nil else { return }
        let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        status.button?.image = NSImage(systemSymbolName: "hand.tap", accessibilityDescription: "Jerry")
        status.button?.appearsDisabled = paused
        let menu = NSMenu()
        func add(_ key: String, _ action: Selector, _ shortcut: String,
                 _ mask: NSEvent.ModifierFlags = .command) -> NSMenuItem {
            let entry = menu.addItem(withTitle: t(key), action: action, keyEquivalent: shortcut)
            entry.keyEquivalentModifierMask = mask
            entry.representedObject = key
            return entry
        }
        _ = add("Settings", #selector(show), "j", [.control, .option, .command])
        add("Pause Gestures", #selector(togglePause(_:)), "p").state = paused ? .on : .off
        _ = add("Reload Devices", #selector(reload), "r")
        menu.addItem(.separator())
        _ = add("Hide Jerry (keeps running)", #selector(hideUI), "q")
        _ = add("Quit Jerry Completely", #selector(quit), "q", [.command, .option])
        menu.delegate = self
        status.menu = menu
        item = status
    }

    @objc func hideUI() {
        window?.close()
        if let item { NSStatusBar.system.removeStatusItem(item) }
        item = nil
    }

    @objc func quit() { NSApp.terminate(nil) }

    private func registerHotKey() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            DispatchQueue.main.async { AppDelegate.shared?.show() }
            return noErr
        }, 1, &spec, nil, nil)
        let id = EventHotKeyID(signature: OSType(0x4A525259), id: 1)
        let result = RegisterEventHotKey(UInt32(kVK_ANSI_J), UInt32(controlKey | optionKey | cmdKey),
            id, GetApplicationEventTarget(), 0, &hotKey)
        if result != noErr { NSLog("Jerry hot key failed: \(result)") }
    }

    @objc private func didWake() {
        reload()
        Task { @MainActor in Updater.shared.autoCheck() }
    }

    // Asks on first launch, then starts working as soon as access is allowed.
    private func requestPermission() {
        let prompt = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        guard !AXIsProcessTrustedWithOptions([prompt: true] as CFDictionary) else { return }
        show()
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
            guard AXIsProcessTrusted() else { return }
            timer.invalidate()
            self?.reload()
            self?.show()
        }
    }

    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows: Bool) -> Bool {
        show(); return true
    }

    func applicationWillTerminate(_ note: Notification) {
        Store.shared.save()
        Engine.shared.stop()
    }

    private var paused = false

    @objc func reload() {
        Engine.shared.stop()
        if !paused { Engine.shared.start() }
    }

    @objc func togglePause(_ sender: NSMenuItem) {
        paused.toggle()
        Engine.shared.paused = paused
        sender.state = paused ? .on : .off
        item?.button?.appearsDisabled = paused
        reload()
    }

    static func applyTheme() {
        switch UserDefaults.standard.string(forKey: "theme") {
        case "light": NSApp.appearance = NSAppearance(named: .aqua)
        case "dark": NSApp.appearance = NSAppearance(named: .darkAqua)
        default: NSApp.appearance = nil
        }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        for entry in menu.items {
            if let key = entry.representedObject as? String { entry.title = t(key) }
        }
    }

    func windowWillClose(_ notification: Notification) {
        Engine.shared.recording = nil
        window?.contentViewController = nil
        window = nil
    }

    @objc func show() {
        installStatusItem()
        if window == nil {
            let w = NSWindow(contentViewController: NSHostingController(rootView: ContentView()))
            w.title = "Jerry"
            w.isReleasedWhenClosed = false
            w.delegate = self
            w.contentMinSize = NSSize(width: 820, height: 480)
            w.center()
            window = w
        }
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

enum LoginItem {
    private static var plist: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/jerry.login.plist")
    }
    static var isOn: Bool {
        if #available(macOS 13, *) { return SMAppService.mainApp.status == .enabled }
        return FileManager.default.fileExists(atPath: plist.path)
    }
    static func set(_ on: Bool) {
        do {
            if #available(macOS 13, *) {
                try? FileManager.default.removeItem(at: plist)   // left by older builds
                if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            } else if on, let exe = Bundle.main.executablePath {
                try FileManager.default.createDirectory(at: plist.deletingLastPathComponent(), withIntermediateDirectories: true)
                let dict: [String: Any] = ["Label": "jerry.login", "ProgramArguments": [exe], "RunAtLoad": true]
                try PropertyListSerialization.data(fromPropertyList: dict, format: .xml, options: 0).write(to: plist)
            } else {
                try FileManager.default.removeItem(at: plist)
            }
        } catch { NSLog("Jerry login item: \(error)") }
    }
}
