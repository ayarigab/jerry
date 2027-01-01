<p align="center">
  <img src="docs/hand_tap_fill.svg" width="160" alt="Jerry's logo">
</p>

<h1 align="center">Jerry</h1>

<p align="center"><b>Custom trackpad gestures for macOS.</b><br>Slide, press, tap, swipe or draw to control your Mac.</p>

<p align="center">
  <a href="https://jerry.naabatechs.com">Website</a> ·
  <a href="#install">Install</a> ·
  <a href="#everything-it-does">Features</a> ·
  <a href="#build-from-source">Build</a> ·
  <a href="#private-by-default">Privacy</a> ·
  <a href="https://github.com/ayarigab/jerry/wiki">Wiki</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="mailto:jello@naabatechs.com">Contact</a>
</p>

<p align="center">
  <a href="https://github.com/ayarigab/jerry/releases"><img src="https://img.shields.io/github/v/release/ayarigab/jerry?label=release&color=4c8dff" alt="Latest release"></a>
  <a href="https://github.com/ayarigab/jerry/releases"><img src="https://img.shields.io/github/downloads/ayarigab/jerry/total?color=4c8dff" alt="Downloads"></a>
  <a href="https://github.com/ayarigab/jerry/actions/workflows/ci.yml"><img src="https://github.com/ayarigab/jerry/actions/workflows/ci.yml/badge.svg?branch=main&event=push" alt="CI status"></a>
  <a href="#what-you-need"><img src="https://img.shields.io/badge/macOS-13%2B-green" alt="macOS 13 and newer"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPLv3%20License-blue" alt="GPLv3 License"></a>
</p>

<p align="center">
  <a href="https://buymeacoffee.com/ayarigab1"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" width="180" alt="Buy Me a Coffee"></a>
</p>

<p align="center">
  <img src="docs/app.png" width="196" alt="Jerry's main window">
  <img src="docs/dark_mode.png" width="196" alt="Jerry in dark mode">
  <img src="docs/light_mode.png" width="196" alt="Jerry in light mode">
  <img src="docs/settings_page.png" width="196" alt="Jerry's settings page">
</p>

---

## What you need

- **macOS 13 Ventura or later**, Apple silicon or Intel
- A built-in Force Touch trackpad. Magic Trackpad and Magic Mouse use the same framework but are not yet verified, and Magic Mouse has no pressure or haptics.
- **Accessibility** permission

## Install

1. Download the DMG from [Releases](https://github.com/ayarigab/jerry/releases): `universal` works on every Mac, `arm64` is for Apple silicon, `x86_64` for Intel.
2. Open it and drag **Jerry** to **Applications**.
3. Launch Jerry and allow it under **System Settings → Privacy & Security → Accessibility**.

Jerry has no Dock icon. Look for the hand icon in the menu bar.

## Quick start

| Try this | Result |
| --- | --- |
| Slide up or down the **left** edge | Brightness |
| Slide up or down the **right** edge | Volume |
| Slide along the **top** edge | Keyboard backlight |
| Hold **⌘**, draw a **J** with **two fingers** | Opens Jerry |
| Press **⌃⌥⌘J** | Opens Jerry |

## Everything it does

### Gestures

| Trigger | How | Where |
| --- | --- | --- |
| Slide | Move along an edge | Left, right, top, bottom |
| Press | Press firmly | Edges or anywhere |
| Press slide | Press, then slide | Edges or anywhere |
| Tap | Quick touch and lift | Edges or anywhere |
| Swipe (up, down, left, right) | Quick straight flick | Needs a Hold key; **Anywhere** also needs 2+ fingers |
| Shape | One continuous stroke | Whole pad; needs a Hold key or 3+ fingers |

- 1 to 5 fingers, with any mix of **⌘ ⌥ ⌃ ⇧**
- In the middle of the pad, 1–2 finger slides and presses need a Hold key
- Per-app gestures, per-gesture exclusions and a global exclusion list
- Reverse direction for slides and press slides

### Actions

| Group | Actions |
| --- | --- |
| Media | Volume, mute, play/pause, next, previous |
| Hardware | Brightness, keyboard backlight, middle click |
| System | Mission Control, switch desktops, lock screen, screenshot, Spotlight (apps, clipboard), emoji, force quit |
| Windows | Halves, quarters, thirds, two thirds, maximize, center, restore, next display |
| Apps | Minimize, hide, quit, full screen, open app or URL |
| Editing | Copy, paste, cut, select all, save, find, undo/redo, zoom |
| Browsing | Tabs, new, close, reopen, back, forward, reload |
| Accessibility | Invert colors, screen zoom, VoiceOver (enable these shortcuts in macOS first) |
| Automation | Recorded key combo, type text, paste text or file, Apple Shortcut, shell command |
| Jerry | Open Jerry |

### Comfort and polish

- On-screen **HUD** and haptic feedback, each optional
- Holds the pointer still during a gesture, and ignores touches while you type
- Runs in the background with the interface closed
- Launch at login, pause from the menu bar
- 9 languages, light and dark themes, 16 accent colors
- Import, export and reset
- Verified in-app updates

## Running in the background

| To | Do this |
| --- | --- |
| Close the window and menu bar icon, keep gestures | **⌘Q** |
| Bring Jerry back | **⌃⌥⌘J**, the J gesture, or open the app again |
| Quit completely | **⌥⌘Q** in the menu, or **Settings → Behavior** |

## Private by default

No accounts and no analytics. Gestures and settings stay on your Mac. Jerry itself goes online only to check for and download updates from GitHub, and the daily check is off by default. Actions you create (URLs, shell commands, Shortcuts) do whatever you tell them to.

## Build from source

You need **Xcode 26 or later**.

```bash
git clone https://github.com/ayarigab/jerry.git
cd jerry
open jerry.xcodeproj
```

Check these project settings, then press **⌘R**:

- Deployment target **macOS 13.0**
- **App Sandbox** removed
- Swift 5, **Default Actor Isolation** = `nonisolated`
- **Application is agent (UIElement)** = YES
- Your signing **Team**

Compile-only check from Terminal:

```bash
xcodebuild -project jerry.xcodeproj -scheme jerry -configuration Debug CODE_SIGNING_ALLOWED=NO build
```

**Debug builds** add a Developer panel (devices, live pressure, last touch and action) and a **Test 2s** button on each gesture.

## Release

You need a **Developer ID Application** certificate. Save your notarization credentials once:

```bash
xcrun notarytool store-credentials jerry --apple-id YOU@example.com --team-id TEAMID
```

Then:

```bash
./release.sh            # universal, arm64 and x86_64
./release.sh universal  # one build only
```

Signed, notarized DMGs and `SHA256SUMS.txt` land in `build/dist`. Attach them to a published (not draft or pre-release) GitHub release. Raise the version or build number each time, and keep the file names unchanged, because the updater reads them.

Forking? Set `TEAM` for the script, and change `repo` and `team` in `Updater.swift`.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| Nothing fires | Check the Accessibility permission and that Jerry isn't paused |
| Permission stuck | `tccutil reset Accessibility <bundle id>`, then relaunch |
| Trackpad not found | **Reload Devices** in the menu |
| Swipe ignored | Add a Hold key; for Anywhere use 2+ fingers |
| Shape not recognised | Re-record it, with the same fingers and keys |

## Limitations

- Uses Apple's private `MultitouchSupport` framework: a macOS update may break it, and it can't ship on the Mac App Store
- Pressure is estimated from the touch signal
- Keyboard backlight control varies by Mac
- macOS system gestures can fire alongside multi-finger ones

## Safety

Shell commands run with your permissions and are stopped after 60 seconds. Imported gestures that type, open, run or press keys start **disabled**. Review them before enabling.

## Contributing and security

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md). Private mail: [ayarigabright1@gmail.com](mailto:ayarigabright1@gmail.com).

## License

Source-available under the [GPLv3](LICENSE): free to use and modify for yourself, not to sell or redistribute as your own.
