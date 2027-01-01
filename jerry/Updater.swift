import SwiftUI
import Combine

// Release assets are named Jerry-<version>-<build>-macos<min>-<arch>.dmg
@MainActor
final class Updater: ObservableObject {
    static let shared = Updater()
    private let repo = "ayarigab/jerry"
    private let team = "6X566R9P46"
    @Published var status = ""
    @Published var busy = false
    @Published var ready = false
    @Published var found: (version: String, build: String, url: URL)?

    private struct Release: Decodable {
        struct Asset: Decodable { let name: String; let browser_download_url: URL }
        let draft: Bool, prerelease: Bool, assets: [Asset]
    }

    private var arch: String {
        #if arch(arm64)
        return "arm64"
        #else
        return "x86_64"
        #endif
    }
    private func info(_ key: String) -> String { Bundle.main.object(forInfoDictionaryKey: key) as? String ?? "0" }
    private func newer(_ a: (String, String), than b: (String, String)) -> Bool {
        let v = a.0.compare(b.0, options: .numeric)
        return v == .orderedDescending || (v == .orderedSame && a.1.compare(b.1, options: .numeric) == .orderedDescending)
    }

    func autoCheck() {
        let d = UserDefaults.standard
        guard d.bool(forKey: "autoUpdate"), Date().timeIntervalSince1970 - d.double(forKey: "lastCheck") > 86_400 else { return }
        Task { await check() }
    }

    func check() async {
        guard !busy, let api = URL(string: "https://api.github.com/repos/\(repo)/releases?per_page=15") else { return }
        busy = true
        defer { busy = false }
        do {
            let (data, response) = try await URLSession.shared.data(from: api)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
            let os = ProcessInfo.processInfo.operatingSystemVersion.majorVersion
            var best = (version: info("CFBundleShortVersionString"), build: info("CFBundleVersion"), url: api)
            for r in try JSONDecoder().decode([Release].self, from: data) where !r.draft && !r.prerelease {
                for asset in r.assets {
                    let p = asset.name.replacingOccurrences(of: ".dmg", with: "").split(separator: "-").map(String.init)
                    guard asset.name.hasSuffix(".dmg"), p.count == 5, p[0] == "Jerry",
                        let min = Int(p[3].dropFirst(5).prefix { $0.isNumber }), min <= os,
                        p[4] == arch || p[4] == "universal",
                        asset.browser_download_url.absoluteString.hasPrefix("https://github.com/\(repo)/"),
                        newer((p[1], p[2]), than: (best.version, best.build)) else { continue }
                    best = (p[1], p[2], asset.browser_download_url)
                }
            }
            found = best.url == api ? nil : best
            if found != nil { HUD.show(t("Update available")) }
            status = found.map { "Version \($0.version) (\($0.build)) is available" } ?? t("Jerry is up to date")
            UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "lastCheck")
        } catch { status = t("Could not check for update Please try again.") }
    }

    // Opens the download only if it is notarized and signed by our team.
    func install() async {
        guard !busy, let url = found?.url else { return }
        busy = true
        defer { busy = false }
        status = t("Downloading…")
        do {
            let (temp, _) = try await URLSession.shared.download(from: url)
            let file = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
                .appendingPathComponent(url.lastPathComponent)
            try? FileManager.default.removeItem(at: file)
            try FileManager.default.moveItem(at: temp, to: file)
            let rule = "-R=anchor apple generic and certificate leaf[subject.OU] = \"\(team)\""
            let path = file.path
            let trusted = await Task.detached {
                Self.passes("/usr/bin/codesign", ["--verify", rule, path])
                    && Self.passes("/usr/sbin/spctl", ["-a", "-t", "open", "--context", "context:primary-signature", path])
            }.value
            guard trusted else {
                try? FileManager.default.removeItem(at: file)
                status = t("Download rejected: signature or notarization failed")
                return
            }
            status = t("Installing…")
            let app = Bundle.main.bundleURL
            let id = Bundle.main.bundleIdentifier ?? ""
            let installed = await Task.detached { Self.swap(app, from: path, id: id, rule: rule) }.value
            if installed {
                try? FileManager.default.removeItem(at: file)
                ready = true
                status = t("Update installed. Restart to finish.")
            } else {
                status = t("Quit Jerry, then drag the new copy to Applications")
                NSWorkspace.shared.open(file)
            }
        } catch { status = t("Download failed due to unknown error") }
    }

    // Mounts the DMG, checks the app inside, then replaces the running copy in one step.
    nonisolated private static func swap(_ app: URL, from dmg: String, id: String, rule: String) -> Bool {
        let fm = FileManager.default
        guard let work = try? fm.url(for: .itemReplacementDirectory, in: .userDomainMask,
                                     appropriateFor: app, create: true) else { return false }
        let mount = work.appendingPathComponent("mount"), staged = work.appendingPathComponent(app.lastPathComponent)
        defer { try? fm.removeItem(at: work) }
        guard passes("/usr/bin/hdiutil", ["attach", "-nobrowse", "-readonly", "-mountpoint", mount.path, dmg]) else { return false }
        defer { _ = passes("/usr/bin/hdiutil", ["detach", mount.path, "-force"]) }
        guard let name = try? fm.contentsOfDirectory(atPath: mount.path).first(where: { $0.hasSuffix(".app") }),
              passes("/usr/bin/ditto", [mount.appendingPathComponent(name).path, staged.path]),
              passes("/usr/bin/codesign", ["--verify", "--deep", "--strict", rule, staged.path]),
              Bundle(url: staged)?.bundleIdentifier == id else { return false }
        return (try? fm.replaceItemAt(app, withItemAt: staged)) != nil
    }

    func restart() {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/sh")
        p.arguments = ["-c", "while kill -0 \(ProcessInfo.processInfo.processIdentifier) 2>/dev/null; do sleep 0.2; done; open \"$0\"", Bundle.main.bundlePath]
        guard (try? p.run()) != nil else { return }
        NSApp.terminate(nil)
    }

    nonisolated private static func passes(_ tool: String, _ args: [String]) -> Bool {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: tool)
        p.arguments = args
        do { try p.run() } catch { return false }
        p.waitUntilExit()
        return p.terminationStatus == 0
    }
}

struct UpdatesView: View {
    @ObservedObject private var updater = Updater.shared
    @AppStorage("autoUpdate") private var auto = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(t("Check once a day"), isOn: $auto).toggleStyle(.switch)
            HStack {
                Button(t("Check for Updates")) { Task { await updater.check() } }
                if updater.ready {
                    Button(t("Restart Now")) { updater.restart() }.buttonStyle(.borderedProminent)
                } else if updater.found != nil {
                    Button(t("Download")) { Task { await updater.install() } }.buttonStyle(.borderedProminent)
                }
                if updater.busy { ProgressView().controlSize(.small) }
            }
            .disabled(updater.busy)
            Text(updater.status).font(.caption).foregroundStyle(.secondary)
        }
    }
}
