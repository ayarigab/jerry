<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/hand_tap_fill.svg">
    <img src="docs/hand_tap_fill.svg" width="220" alt="Jerry's logo">
  </picture>
</p>

<h1 align="center">Jerry</h1>

<p align="center">
  Custom trackpad gestures for macOS. Slide, press, tap or draw to control your Mac.
</p>

<p align="center">
  <a href="https://jerry.naabatechs.com">Website</a> ·
  <a href="#install">Install</a> ·
  <a href="#everything-it-does">Features</a> ·
  <a href="#private-by-default">Privacy</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="mailto:jello@naabatechs.com">Contact</a>
</p>

<p align="center">
  <a href="https://github.com/ayarigab/jerry/releases"><img src="https://img.shields.io/github/v/release/ayarigab/vorssaint-utils?label=release&color=4c8dff" alt="Latest release"></a>
  <a href="https://github.com/ayarigab/vorssaint-utils/releases"><img src="https://img.shields.io/github/downloads/ayarigab/vorssaint-utils/total?color=4c8dff" alt="Downloads"></a>
  <a href="https://github.com/ayarigab/vorssaint-utils/actions/workflows/ci.yml"><img src="https://github.com/ayarigab/vorssaint-utils/actions/workflows/ci.yml/badge.svg?branch=main&event=push" alt="CI status"></a>
  <a href="#what-you-need"><img src="https://img.shields.io/badge/macOS-13%2B" alt="macOS 13 and newer"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0--or--later-blue" alt="License GPL 3.0 or later"></a>
</p>

<p align="center">
  <a href="https://buymeacoffee.com/ayarigab1">
    <img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" width="217" height="60" alt="Buy Me a Coffee">
  </a>
</p>

<p align="center">
  Use our private mailing:
  <a href="mailto:ayarigabright1@gmail.com"><strong>ayarigabright1@gmail.com</strong></a>.
</p>

<p align="center">
  <img src="docs/assets/readme/panel-mixer.png" width="196" alt="Volume mixer with per app sliders, one app boosted past 100 percent">
  <img src="docs/assets/readme/panel-system.png" width="196" alt="System tab with temperatures, usage graphs and memory pressure">
  <img src="docs/assets/readme/panel-controls.png" width="196" alt="Window controls with the app switcher and Dock features">
  <img src="docs/assets/readme/panel-utilities.png" width="196" alt="Utilities with cleaner, Homebrew, media tools and clipboard">
</p>

Custom trackpad gestures for macOS. Slide, press, tap or draw to control your Mac.
By **Naaba Technologies LLC**.

## Features

- Edge slides, force-style presses, press-and-slide, taps and drawn shapes
- Hold-key combinations (⌘ ⌥ ⌃ ⇧) and 1–5 fingers
- Per-app gestures, reverse direction, enable/disable, Test button
- Holds the pointer still during a slide, press or shape
- Ignores drags, resting hands and touches while typing
- Haptics, pause from the menu bar, launch at login, no Dock icon
- Import, export and reset to defaults
- Network use only for update checks (GitHub; daily check is off by default)

## Gesture types

| Trigger     | How to do it               | Zones                                           |
| ----------- | -------------------------- | ----------------------------------------------- |
| Slide       | Move along an edge         | Left, right (up/down), top, bottom (left/right) |
| Press       | Press firmly               | Edges, or anywhere                              |
| Press slide | Press, then slide          | Edges, or anywhere                              |
| Tap         | Quick touch and lift       | Edges, or anywhere                              |
| Shape       | Draw one continuous stroke | Whole trackpad                                  |

In the middle of the pad, 1–2 finger slides and presses need a Hold key. Shapes need a Hold key or 3+ fingers.

### Recording a shape

Add a gesture, choose **Shape**, tick a Hold key, click **Record shape**, then draw while holding the key and lift.
Letters, digits and symbols work if drawn in **one stroke**. Start point, direction and rotation matter.
Keep shapes clearly different from each other.

### Defaults

Left edge: brightness. Right edge: volume. Top edge: keyboard backlight.

## Actions

- **Media:** volume, mute, play/pause, next, previous
- **Display and keyboard:** brightness, keyboard backlight
- **System:** Mission Control, switch desktops, lock screen, screenshot, Spotlight, emoji, force quit
- **Windows and apps:** minimize, hide, quit, full screen
- **Editing and browsing:** copy, paste, cut, select all, save, find, undo/redo, zoom, tabs, back, forward, reload
- **Accessibility:** invert colors, screen zoom, VoiceOver (enable these shortcuts in macOS first)
- **Custom:** middle click, recorded key combination, open app or URL, shell command

## Use cases

- Change volume or brightness without reaching for the keys
- Draw "S" to open Safari, or a circle to take a screenshot
- Per-app tab switching and undo/redo
- One-gesture scripts for developers

## Supported hardware and macOS

- Target: **macOS 13 Ventura or later**
- Built-in Force Touch trackpads
- Magic Trackpad and Magic Mouse: detected through the same framework, not yet verified. Magic Mouse has no pressure or haptics.

## Build

1. Open the project in Xcode and set the deployment target to macOS 13.0.
2. Remove **App Sandbox**. Set Swift 5 and Default Actor Isolation to `nonisolated`.
3. Set **Application is agent (UIElement)** to YES and choose a signing Team.
4. Run, then allow Jerry under **Accessibility**.

## Release

Run `./release.sh universal 13.0` (or `arm64` / `x86_64`) from the project folder, then attach the DMG to a GitHub release.

## Troubleshooting

The General tab shows device, permission and last-gesture status.

- Accessibility not allowed: `tccutil reset Accessibility <bundle id>`, then relaunch.
- Device plugged in late: choose **Reload Devices**.

## Limitations

- Uses Apple's private `MultitouchSupport` framework, so a macOS update may break it and it cannot ship on the Mac App Store.
- Pressure is estimated from the touch signal.
- Keyboard backlight control varies by Mac.
- macOS system gestures can fire alongside multi-finger ones.

## Safety

Shell commands run with your permissions. Imported shell gestures start disabled. Review them before enabling.

## Contributing and security

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).

## License

Source-available under the [Jerry License](LICENSE): free to use and modify for yourself, not to sell or redistribute as your own.
