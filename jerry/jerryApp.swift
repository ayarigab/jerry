//
//  jerryApp.swift
//  jerry
//
//  Created by Ayariga Bright on 30/12/2026.
//

import SwiftUI
import ServiceManagement

@main
struct JerryApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    var body: some Scene { Settings { EmptyView() } }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuDelegate {
    private var item: NSStatusItem!
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ note: Notification) {
        NSApp.setActivationPolicy(.accessory)
        Self.applyTheme()
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "hand.tap", accessibilityDescription: "Jerry")
        let menu = NSMenu()
        menu.addItem(withTitle: "Settings…", action: #selector(show), keyEquivalent: ",")
        menu.addItem(withTitle: "Pause Gestures", action: #selector(togglePause(_:)), keyEquivalent: "p")
        menu.addItem(withTitle: "Reload Devices", action: #selector(reload), keyEquivalent: "r")
        menu.addItem(withTitle: "Quit Jerry", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.delegate = self
        item.menu = menu
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(reload), name: NSWorkspace.didWakeNotification, object: nil)
        Engine.shared.start()
        requestPermission()
        Task { @MainActor in
            Updater.shared.autoCheck()
        }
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

    func applicationWillTerminate(_ note: Notification) { Engine.shared.stop() }

    private var paused = false

    @objc func reload() {
        Engine.shared.stop()
        if !paused { Engine.shared.start() }
        Task { @MainActor in
            Updater.shared.autoCheck()
        }
    }

    @objc func togglePause(_ sender: NSMenuItem) {
        paused.toggle()
        Engine.shared.paused = paused
        sender.state = paused ? .on : .off
        item.button?.appearsDisabled = paused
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
        let keys = ["Settings", "Pause Gestures", "Reload Devices", "Quit Jerry"]
        for (entry, key) in zip(menu.items, keys) { entry.title = t(key) }
    }

    func windowWillClose(_ notification: Notification) {
        Engine.shared.recording = nil
        window = nil
    }

    @objc func show() {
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
