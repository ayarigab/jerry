//
//  ContentView.swift
//  jerry
//
//  Created by Ayariga Bright on 30/12/2026.
//

import SwiftUI
import AppKit

private enum NavSection: Int, CaseIterable, Identifiable {
    case gestures = 0
    case settings = 1
    case about = 2

    var id: Int { rawValue }

    var titleKey: String {
        switch self {
        case .gestures: return "Gestures"
        case .settings: return "Settings"
        case .about: return "About"
        }
    }

    var icon: String {
        switch self {
        case .gestures: return "hand.tap"
        case .settings: return "gearshape"
        case .about: return "info.circle"
        }
    }
}

// MARK: - Curated Accessible Accent Presets

struct AccentPreset: Identifiable, Equatable {
    let id: String
    let name: String
    let r: Double
    let g: Double
    let b: Double

    var color: Color { Color(red: r, green: g, blue: b) }

    var onAccent: Color {
        let luminance = 0.2126 * r + 0.7152 * g + 0.0722 * b
        return luminance > 0.56 ? Color(red: 0.08, green: 0.09, blue: 0.12) : .white
    }

    static let system = AccentPreset(id: "system", name: "System", r: -1, g: -1, b: -1)

    static let presets: [AccentPreset] = [
        .init(id: "cobalt",     name: "Cobalt",     r: 0.11, g: 0.42, b: 0.92),
        .init(id: "indigo",     name: "Indigo",     r: 0.31, g: 0.33, b: 0.88),
        .init(id: "violet",     name: "Violet",     r: 0.52, g: 0.31, b: 0.88),
        .init(id: "plum",       name: "Plum",       r: 0.64, g: 0.25, b: 0.64),
        .init(id: "magenta",    name: "Magenta",    r: 0.80, g: 0.20, b: 0.54),
        .init(id: "crimson",    name: "Crimson",    r: 0.82, g: 0.18, b: 0.26),
        .init(id: "coral",      name: "Coral",      r: 0.88, g: 0.36, b: 0.24),
        .init(id: "terracotta", name: "Terracotta", r: 0.74, g: 0.39, b: 0.25),
        .init(id: "amber",      name: "Amber",      r: 0.86, g: 0.53, b: 0.07),
        .init(id: "gold",       name: "Gold",       r: 0.72, g: 0.56, b: 0.08),
        .init(id: "emerald",    name: "Emerald",    r: 0.09, g: 0.62, b: 0.39),
        .init(id: "forest",     name: "Forest",     r: 0.13, g: 0.49, b: 0.32),
        .init(id: "teal",       name: "Teal",       r: 0.06, g: 0.58, b: 0.62),
        .init(id: "cyan",       name: "Cyan",       r: 0.07, g: 0.52, b: 0.76),
        .init(id: "slate",      name: "Slate",      r: 0.33, g: 0.43, b: 0.56),
        .init(id: "graphite",   name: "Graphite",   r: 0.36, g: 0.38, b: 0.42),
    ]

    static func resolved(id: String) -> (color: Color, onAccent: Color, isSystem: Bool) {
        if let match = presets.first(where: { $0.id == id }) {
            return (match.color, match.onAccent, false)
        }
        return (.accentColor, .white, true)
    }
}

struct ContentView: View {
    @ObservedObject var store = Store.shared
    @ObservedObject var engine = Engine.shared
    @AppStorage("lang") private var lang = "system"
    @AppStorage("theme") private var theme = "system"
    @AppStorage("accentPreset") private var accentPreset = "system"
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @AppStorage("hud") private var hud = true
    @State private var selection: NavSection = .gestures
    @State private var login = LoginItem.isOn
    @State private var pendingDeleteRule: Rule?
    @State private var confirmResetDefaults = false

    private var palette: AccentPalette {
        let resolved = AccentPreset.resolved(id: accentPreset)
        return AccentPalette(color: resolved.color, onAccent: resolved.onAccent, isSystem: resolved.isSystem)
    }

    private var motion: Animation? {
        reduceMotion ? nil : .spring(response: 0.24, dampingFraction: 0.86)
    }

    var body: some View {
        NavigationSplitView {
            List(NavSection.allCases, selection: $selection) { section in
                Label(t(section.titleKey), systemImage: section.icon)
                    .tag(section)
                    .padding(.vertical, 4)
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 186, ideal: 208, max: 240)
            .safeAreaInset(edge: .bottom) {
                sidebarFooter
            }
        } detail: {
            VStack(spacing: 14) {
                statusBanners
                detailContent
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(canvasBackground)
        }
        .frame(minWidth: 880, idealWidth: 980, minHeight: 560, idealHeight: 650)
        .tint(palette.color)
        .accentColor(palette.color)
        .environment(\.accentPalette, palette)
        .environment(\.layoutDirection, L.code == "ar" ? .rightToLeft : .leftToRight)
        .animation(motion, value: selection)
        .confirmationDialog(
            t("Delete this gesture?"),
            isPresented: Binding(
                get: { pendingDeleteRule != nil },
                set: { if !$0 { pendingDeleteRule = nil } }
            ),
            presenting: pendingDeleteRule
        ) { rule in
            Button(t("Delete"), role: .destructive) {
                withAnimation(motion) {
                    store.rules.removeAll { $0.id == rule.id }
                }
                pendingDeleteRule = nil
            }
            Button(t("Cancel"), role: .cancel) {
                pendingDeleteRule = nil
            }
        } message: { rule in
            Text("\(rule.zone.rawValue.capitalized) · \(rule.trigger.rawValue.capitalized) · \(rule.kind.rawValue)")
        }
        .confirmationDialog(
            t("Reset all gestures to defaults?"),
            isPresented: $confirmResetDefaults
        ) {
            Button(t("Reset to Defaults"), role: .destructive) {
                withAnimation(motion) { store.rules = Store.defaults }
            }
            Button(t("Cancel"), role: .cancel) {}
        } message: {
            Text(t("Your current custom gestures and shapes will be replaced."))
        }
        .id(lang)
    }

    private var sidebarFooter: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(engine.paused ? Color.orange : (engine.deviceCount > 0 ? Color.green : Color.secondary))
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)
            Text(engine.paused ? t("Paused") : (engine.deviceCount > 0 ? t("Active") : t("Idle")))
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    @ViewBuilder
    private var statusBanners: some View {
        if engine.unsupported {
            StatusBanner(severity: .warning, title: t("Unsupported on this macOS version"),
                subtitle: t("Touch input is unavailable. Look for a newer Jerry release."),
                actionTitle: t("Releases")) {
                if let url = URL(string: "https://github.com/ayarigab/jerry/releases") { NSWorkspace.shared.open(url) }
            }
        } else if !AXIsProcessTrusted() {
            StatusBanner(
                severity: .warning,
                title: t("Accessibility access is needed"),
                subtitle: t("Grant permission so Jerry can read global gestures and post actions."),
                actionTitle: t("Open Accessibility Settings")
            ) {
                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                    NSWorkspace.shared.open(url)
                }
            }
            .transition(bannerTransition)
        } else if engine.deviceCount == 0 && !engine.paused {
            StatusBanner(
                severity: .info,
                title: t("No touch device found"),
                subtitle: t("Connect a supported trackpad or reload devices."),
                actionTitle: t("Reload Devices")
            ) {
                engine.stop()
                engine.start()
            }
            .transition(bannerTransition)
        }
    }

    private var bannerTransition: AnyTransition {
        reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity)
    }

    @ViewBuilder
    private var detailContent: some View {
        switch selection {
        case .gestures:
            gesturesView
        case .settings:
            settingsView
        case .about:
            aboutView
        }
    }

    private var canvasBackground: some View {
        Color(nsColor: .windowBackgroundColor).ignoresSafeArea()
    }

    // MARK: - Gestures

    private var gesturesView: some View {
        VStack(spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(t("Gestures")).font(.title2.bold())
                    Text("\(store.rules.count) \(t("configured"))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button { store.importRules() } label: { Label(t("Import…"), systemImage: "square.and.arrow.down") }
                    Button { store.exportRules() } label: { Label(t("Export…"), systemImage: "square.and.arrow.up") }
                    Divider()
                    Button(role: .destructive) { confirmResetDefaults = true } label: {
                        Label(t("Reset to Defaults"), systemImage: "arrow.counterclockwise")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .controlSize(.large)
                .fixedSize()
                .accessibilityLabel("More")

                PresetMenu().controlSize(.large)

                Button {
                    let newRule = Rule()
                    store.rules.insert(newRule, at: 0)
                    pendingScrollRuleID = newRule.id
                } label: {
                    Label(t("Add Gesture"), systemImage: "plus")
                }
                .jerryButton(prominent: true)
            }

            GeometryReader { geo in
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14, alignment: .top),
                            count: geo.size.width >= 1320 ? 2 : 1), spacing: 14) {
                            ForEach($store.rules) { $rule in
                                RuleRow(rule: $rule) {
                                    pendingDeleteRule = rule
                                }
                                .id(rule.id)
                                .dropDestination(for: String.self) { ids, _ in
                                    guard let dragged = ids.first else { return false }
                                    withAnimation(motion) { store.move(dragged, to: rule.id) }
                                    return true
                                }
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.top, 6)
                        .padding(.bottom, 18)
                    }
                    .onChange(of: pendingScrollRuleID) { target in
                        guard let id = target else { return }
                        proxy.scrollTo(id, anchor: .top)
                        pendingScrollRuleID = nil
                    }
                }
            }

        }
    }

    @State private var pendingScrollRuleID: UUID?

    // MARK: - Settings

    private var settingsView: some View {
        GeometryReader { geo in
        ScrollView {
            let columns = geo.size.width >= 940
                ? AnyLayout(HStackLayout(alignment: .top, spacing: 14))
                : AnyLayout(VStackLayout(spacing: 14))
            VStack(alignment: .leading, spacing: 14) {
                Text(t("Settings")).font(.title2.bold())

                columns {
                SettingsSection(title: t("Appearance"), icon: "paintbrush") {
                    LabeledContent(t("Language")) {
                        Picker("", selection: $lang) {
                            Text(t("System")).tag("system")
                            ForEach(Array(zip(
                                ["en"] + L.codes,
                                ["English", "Français", "中文", "日本語", "हिन्दी", "العربية", "Português", "Deutsch", "Русский"]
                            )), id: \.0) { code, label in
                                Text(label).tag(code)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 190)
                    }

                    LabeledContent(t("Theme")) {
                        Picker("", selection: $theme) {
                            Label(t("System"), systemImage: "circle.lefthalf.filled").tag("system")
                            Label(t("Light"), systemImage: "sun.max").tag("light")
                            Label(t("Dark"), systemImage: "moon").tag("dark")
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                        .frame(width: 250)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(t("Accent color"))
                            Spacer()
                            Text(AccentPreset.presets.first(where: { $0.id == accentPreset })?.name ?? t("System"))
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                            if accentPreset != "system" {
                                Button(t("Reset")) {
                                    withAnimation(motion) { accentPreset = "system" }
                                }
                                .jerryButton(compact: true)
                            }
                        }

                        AccentPresetGrid(selection: $accentPreset)
                    }
                }

                VStack(spacing: 14) {
                SettingsSection(title: t("Sensitivity"), icon: "slider.horizontal.3") {
                    metricSlider(title: t("Edge width"), value: $store.edge, range: 0.05...0.25, unit: "%", scale: 100)
                    metricSlider(title: t("Slide distance"), value: $store.step, range: 0.02...0.15, unit: "%", scale: 100)
                    metricSlider(title: t("Press threshold"), value: $store.force, range: 0.8...4.0, unit: "", scale: 1)
                }

                SettingsSection(title: t("Updates"), icon: "arrow.triangle.2.circlepath") { UpdatesView() }

                SettingsSection(title: t("Globally Excluded apps"), icon: "nosign") { ExcludedAppsView() }

                SettingsSection(title: t("Behavior"), icon: "hand.raised") {
                    SwitchRow(title: t("Show action HUD"), icon: "text.bubble", isOn: $hud)
                    SwitchRow(title: t("Haptic feedback"), icon: "waveform", isOn: $store.haptics)
                    SwitchRow(title: t("Ignore touches while typing"), icon: "keyboard", isOn: $store.ignoreTyping)
                    SwitchRow(title: t("Launch at login"), icon: "power", isOn: Binding(
                        get: { login },
                        set: { LoginItem.set($0); login = LoginItem.isOn }
                    ))
                    Button(t("Quit Jerry Completely"), role: .destructive) { NSApp.terminate(nil) }
                        .jerryButton()
                }

                SettingsSection(title: t("Diagnostics log"), icon: "stethoscope") { DiagnosticsView() }

                #if DEBUG
                SettingsSection(title: t("Developer"), icon: "hammer") {
                    LabeledContent(t("Devices"), value: "\(engine.deviceCount)")
                    LiveStatus(threshold: store.force)
                }
                #endif
                }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 8)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        }
        .onChange(of: theme) { _ in AppDelegate.applyTheme() }
    }

    private func metricSlider(
        title: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        unit: String,
        scale: Double
    ) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: unit.isEmpty ? "%.2f" : "%.0f%@", value.wrappedValue * scale, unit))
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            Slider(value: value, in: range)
        }
    }

    // MARK: - About

    private var aboutView: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(palette.color.opacity(0.14))
                    .frame(width: 92, height: 92)
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: 42, weight: .semibold))
                    .foregroundStyle(palette.color)
            }
            .accessibilityHidden(true)

            Text("Jerry").font(.largeTitle.bold())
            if let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String, !version.isEmpty {
                Text("v\(version)")
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            Text(t("Custom trackpad gestures for your Mac"))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Divider().frame(maxWidth: 320).padding(.vertical, 4)

            Text(t("Copyright © 2026 Naaba Technologies LLC · GPLv3 License"))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .modifier(Card(cornerRadius: 18))
    }
}

// MARK: - Accent Swatch Grid

private struct AccentPresetGrid: View {
    @Binding var selection: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let columns = Array(repeating: GridItem(.flexible(minimum: 28, maximum: 44), spacing: 8), count: 8)

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
            ForEach(AccentPreset.presets) { preset in
                let isSelected = selection == preset.id
                Button {
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                        selection = isSelected ? "system" : preset.id
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(preset.color)
                            .frame(width: 26, height: 26)
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(preset.onAccent)
                        }
                    }
                    .frame(width: 34, height: 34)
                    .background(
                        Circle()
                            .stroke(isSelected ? preset.color : Color.primary.opacity(0.12), lineWidth: isSelected ? 2.5 : 1)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(preset.name)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

// MARK: - Accent & Surface System

struct AccentPalette {
    let color: Color
    let onAccent: Color
    let isSystem: Bool
}

private struct AccentPaletteKey: EnvironmentKey {
    static let defaultValue = AccentPalette(color: .accentColor, onAccent: .white, isSystem: true)
}

private extension EnvironmentValues {
    var accentPalette: AccentPalette {
        get { self[AccentPaletteKey.self] }
        set { self[AccentPaletteKey.self] = newValue }
    }
}

struct Card: ViewModifier {
    var cornerRadius: CGFloat = 12
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(shape.fill(Color(nsColor: .controlBackgroundColor)))
            .overlay(shape.stroke(contrast == .increased ? Color.primary.opacity(0.6) : Color(nsColor: .separatorColor)))
    }
}

extension View {
    @ViewBuilder
    func jerryButton(prominent: Bool = false, compact: Bool = false) -> some View {
        let size: ControlSize = compact ? .regular : .large
        if !prominent {
            buttonStyle(.bordered).controlSize(size)
        } else if #available(macOS 26, *) {
            buttonStyle(.glassProminent).controlSize(size)
        } else {
            buttonStyle(.borderedProminent).controlSize(size)
        }
    }
}

private struct SwitchRow: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon).frame(width: 22).foregroundStyle(.secondary).accessibilityHidden(true)
            Text(title)
            Spacer()
            Toggle(title, isOn: $isOn).toggleStyle(.switch).labelsHidden()
        }
    }
}

private struct SettingsSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content
    @Environment(\.accentPalette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(palette.color)
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(Card())
    }
}

private struct StatusBanner: View {
    enum Severity { case warning, info }
    let severity: Severity
    let title: String
    let subtitle: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: severity == .warning ? "exclamationmark.triangle.fill" : "info.circle.fill")
                .font(.title3)
                .foregroundStyle(severity == .warning ? .orange : .blue)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.callout.weight(.semibold))
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button(actionTitle, action: action)
                .jerryButton(prominent: severity == .warning)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(Card(cornerRadius: 12))
    }
}

#if DEBUG
struct LiveStatus: View {
    @ObservedObject var meter = Meter.shared
    let threshold: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(String(format: "Live pressure %.2f / %.2f", meter.pressure, threshold))
                .monospacedDigit()
            Text("Last touch: \(meter.lastTouch)")
            Text("Last action: \(meter.lastAction)")
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }
}
#endif

// MARK: - Rule Row

struct RuleRow: View {
    @Binding var rule: Rule
    let delete: () -> Void
    @State private var monitor: Any?
    @ObservedObject var engine = Engine.shared
    @Environment(\.accentPalette) private var palette

    private var needsShapeGuardWarning: Bool {
        rule.trigger == .shape && rule.modifiers == 0 && rule.fingers < 3
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "line.3.horizontal")
                    .foregroundStyle(.secondary)
                    .frame(width: 20, height: 24)
                    .contentShape(Rectangle())
                    .draggable(rule.id.uuidString)
                    .help(t("Drag to reorder"))

                Toggle(t("Enabled"), isOn: $rule.enabled)
                    .toggleStyle(.switch)
                    .labelsHidden()

                Group {
                picker(t("Zone"), $rule.zone, icon: "rectangle.inset.filled")
                    .disabled(rule.trigger == .shape)
                    .opacity(rule.trigger == .shape ? 0.4 : 1)
                picker(t("Trigger"), $rule.trigger, icon: "hand.point.up.left")

                Stepper(value: $rule.fingers, in: 1...5) {
                    Label("\(t("Fingers")): \(rule.fingers)", systemImage: "hand.raised.fingers.spread")
                        .monospacedDigit()
                }
                .fixedSize()

                Spacer(minLength: 8)

                #if DEBUG
                Button(t("Test 2s")) {
                    let r = rule
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { r.run(forward: true) }
                }
                .jerryButton(compact: true)
                #endif
                }
                .disabled(!rule.enabled)

                Button(action: delete) {
                    Image(systemName: "trash")
                }
                .jerryButton(compact: true)
                .accessibilityLabel(t("Delete"))
            }

            Divider().opacity(0.4)

            HStack(spacing: 8) {
                Text(t("Hold"))
                    .font(.callout.weight(.medium))
                    .foregroundStyle(.secondary)

                modifierChip("⌘", .command)
                modifierChip("⌥", .option)
                modifierChip("⌃", .control)
                modifierChip("⇧", .shift)

                picker("Action", $rule.kind, icon: "bolt")

            }
            .disabled(!rule.enabled)

            if rule.kind == .keystroke || rule.kind.needsValue {
                HStack(spacing: 8) {
                if rule.kind == .keystroke {
                    Button(action: record) {
                        Label(
                            monitor != nil ? t("Press keys…") : (rule.value.isEmpty ? t("Record") : keyName(rule.value)),
                            systemImage: rule.value.isEmpty ? "record.circle" : "checkmark.circle.fill"
                        )
                    }
                    .jerryButton(compact: true)
                } else if rule.kind.needsValue {
                    if rule.kind == .open {
                        Button(action: choose) {
                            Label(t("Choose…"), systemImage: "folder")
                        }
                        .jerryButton(compact: true)
                    }
                    TextField(
                        rule.kind == .shell ? t("Command") : t("App path or URL"),
                        text: $rule.value
                    )
                    .textFieldStyle(.roundedBorder)
                    .frame(minWidth: 0, maxWidth: .infinity)
                }
                }
                .disabled(!rule.enabled)
            }

            HStack(spacing: 12) {
                Menu {
                    Button(t("All apps")) { rule.app = nil }
                    Divider()
                    ForEach(NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }, id: \.processIdentifier) { running in
                        Button(running.localizedName ?? "App") { rule.app = running.bundleIdentifier }
                    }
                } label: {
                    Label(rule.app ?? t("All apps"), systemImage: "app.badge")
                }
                .menuStyle(.borderlessButton)
                .fixedSize()

                Menu {
                    let excluded = rule.excludedApps ?? []
                    if !excluded.isEmpty {
                        Button(t("Clear excluded")) { rule.excludedApps = nil }
                        Divider()
                    }
                    ForEach(NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }, id: \.processIdentifier) { running in
                        if let bundleID = running.bundleIdentifier {
                            let isExcluded = excluded.contains(bundleID)
                            Button {
                                var next = excluded
                                if isExcluded {
                                    next.removeAll { $0 == bundleID }
                                } else {
                                    next.append(bundleID)
                                }
                                rule.excludedApps = next.isEmpty ? nil : next
                            } label: {
                                Label(running.localizedName ?? bundleID, systemImage: isExcluded ? "checkmark.circle.fill" : "nosign")
                            }
                        }
                    }
                } label: {
                    let count = rule.excludedApps?.count ?? 0
                    Label(count == 0 ? t("Exclude app") : t("Excluded (\\(count))").replacingOccurrences(of: "\\(count)", with: "\(count)"), systemImage: "nosign")
                }
                .menuStyle(.borderlessButton)
                .fixedSize()

                Toggle(isOn: Binding(
                    get: { rule.invert ?? false },
                    set: { rule.invert = $0 }
                )) {
                    Label(t("Reverse direction"), systemImage: "arrow.left.arrow.right")
                }
                .toggleStyle(.checkbox)
                .disabled(rule.trigger != .slide && rule.trigger != .pressSlide)

                Spacer()
            }
            .disabled(!rule.enabled)

            if rule.trigger.isSwipe, rule.modifiers == 0 || (rule.zone == .anywhere && rule.fingers < 2) {
                Text(t("Swipes need a Hold key, and 2+ fingers for Anywhere"))
                    .font(.caption).foregroundStyle(.orange)
            }

            if rule.trigger == .shape {
                Divider().opacity(0.4)
                HStack(spacing: 12) {
                    let isRecording = engine.recording == rule.id
                    Button {
                        engine.recording = isRecording ? nil : rule.id
                    } label: {
                        Label(
                            t(isRecording ? "Cancel recording" : (rule.shape == nil ? "Record shape" : "Re-record")),
                            systemImage: isRecording ? "stop.circle.fill" : "scribble.variable"
                        )
                    }
                    .jerryButton(prominent: isRecording, compact: true)
                    .disabled(needsShapeGuardWarning)

                    Text(needsShapeGuardWarning
                        ? t("Tick a Hold key or use 3+ fingers")
                        : t("Keep Hold keys down while drawing"))
                        .font(.caption)
                        .foregroundStyle(needsShapeGuardWarning ? .orange : .secondary)

                    Spacer()

                    if let points = rule.shape {
                        ShapePreview(points: points, strokeColor: palette.color)
                    }
                }
                .disabled(!rule.enabled)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(Card())
        .safeAreaInset(edge: .bottom) { ConflictBadge(rule: rule) }
        .opacity(rule.enabled ? 1 : 0.65)
        .onDisappear(perform: stopRecording)
        .onChange(of: rule.kind) { _ in stopRecording() }
        .onChange(of: rule.enabled) { on in
            guard !on else { return }
            if engine.recording == rule.id { engine.recording = nil }
            stopRecording()
        }
    }

    private func picker<T: Hashable & CaseIterable & RawRepresentable>(
        _ title: String,
        _ value: Binding<T>,
        icon: String
    ) -> some View where T.RawValue == String, T.AllCases: RandomAccessCollection {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .font(.caption)
                .accessibilityHidden(true)
            Picker(t(title), selection: value) {
                ForEach(T.allCases, id: \.self) { item in
                    Text(tEnum(item.rawValue))
                        .tag(item)
                }
            }
            .labelsHidden()
            .frame(width: title == "Action" ? 170 : 120)
        }
    }

    private func modifierChip(_ label: String, _ flag: NSEvent.ModifierFlags) -> some View {
        Toggle(isOn: Binding(
            get: { rule.modifiers & flag.rawValue != 0 },
            set: { rule.modifiers = $0 ? rule.modifiers | flag.rawValue : rule.modifiers & ~flag.rawValue }
        )) {
            Text(label).frame(width: 18)
        }
        .toggleStyle(.button)
    }

    private func choose() {
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.canChooseDirectories = true
        if panel.runModal() == .OK, let url = panel.url { rule.value = url.path }
    }

    private func stopRecording() {
        if let m = monitor { NSEvent.removeMonitor(m); monitor = nil }
    }

    private func keyName(_ value: String) -> String {
        let p = value.split(separator: ":").compactMap { UInt64($0) }
        guard p.count == 2 else { return t("Recorded") }
        let flags = CGEventFlags(rawValue: p[1])
        let mods = [(CGEventFlags.maskControl, "⌃"), (.maskAlternate, "⌥"), (.maskShift, "⇧"), (.maskCommand, "⌘")]
            .filter { flags.contains($0.0) }.map { $0.1 }.joined()
        let special: [UInt64: String] = [36: "↩", 48: "⇥", 49: "Space", 51: "⌫", 53: "⎋", 123: "←", 124: "→", 125: "↓", 126: "↑"]
        let event = CGEvent(keyboardEventSource: nil, virtualKey: CGKeyCode(p[0]), keyDown: true)
        let typed = event.flatMap { NSEvent(cgEvent: $0)?.charactersIgnoringModifiers?.uppercased() }
        return mods + (special[p[0]] ?? typed ?? "#\(p[0])")
    }

    private func record() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            // Escape on its own cancels.
            if event.keyCode == 53, event.modifierFlags.intersection([.command, .option, .control, .shift]).isEmpty {
                stopRecording()
                return nil
            }
            rule.value = "\(event.keyCode):\(event.cgEvent?.flags.rawValue ?? 0)"
            if let m = monitor { NSEvent.removeMonitor(m) }
            monitor = nil
            return nil
        }
    }
}

private struct ShapePreview: View {
    let points: [Double]
    let strokeColor: Color

    var body: some View {
        Path { p in
            for i in stride(from: 0, to: points.count - 1, by: 2) {
                let point = CGPoint(x: 24 + points[i] * 40, y: 24 - points[i + 1] * 40)
                if i == 0 {
                    p.addEllipse(in: CGRect(x: point.x - 3, y: point.y - 3, width: 6, height: 6))
                    p.move(to: point)
                } else {
                    p.addLine(to: point)
                }
            }
        }
        .stroke(strokeColor, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
        .environment(\.layoutDirection, .leftToRight)
        .frame(width: 48, height: 48)
        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(strokeColor.opacity(0.08)))
    }
}
