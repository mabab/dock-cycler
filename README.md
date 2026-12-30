<img src="docs/images/origin.svg" width="100%" alt="This project was created by a developer from Ukraine.">

<p align="center"><img src="docs/images/icon.svg" width="160" alt="DockCycler icon"></p>

# DockCycler

[Українською](README.uk.md) | [Website with a live demo](https://mabab.github.io/dock-cycler/)

A small macOS menu bar app that lets you switch windows by clicking a Dock icon,
like `cycle-windows` in Ubuntu's Dock, and minimize a single window like the Windows taskbar. Free, open source and written in Swift.

<img src="docs/images/demo.svg" width="100%" alt="A click on the Dock icon brings the next window forward">

| App | What a click on its Dock icon does |
|---|---|
| Not running or inactive | What macOS always does |
| Active, several windows | Brings the next window forward |
| Active, some windows minimized | Restores them when their turn comes |
| Active, one window | Minimizes it. The next click restores it |

Clicks with Cmd, Ctrl, Option or Shift, and right clicks, work as before.

## Install

There is no ready-made download yet, so you build it yourself. You need macOS 13 or later and Xcode 15 or later.

```bash
git clone https://github.com/mabab/dock-cycler.git
cd dock-cycler
./build.sh
cp -R build/DockCycler.app /Applications/
open /Applications/DockCycler.app
```

Then turn on DockCycler in System Settings > Privacy & Security > Accessibility.
To start it automatically, choose **Open at Login** in its menu.

If you have an Apple Development certificate, `build.sh` signs with it. Without one the app gets an
ad-hoc signature, and macOS asks for the permission again after every rebuild.

## Privacy

macOS requires the Accessibility permission to see clicks on the Dock and to switch windows of other apps.
DockCycler looks at the position of left clicks and at the window list of the active app.
It has no network code, writes no logs and uses no third-party libraries.

## Known limits

- macOS usually does not report windows on other Spaces or in full screen, so they are skipped.
  An app with one window on the current Space is treated as a single-window app.
- While an app is active and has open windows, its icon cannot be dragged or long-pressed.

## How it is built

| Part | Job |
|---|---|
| `DockCyclerCore` | Decides what a click does. No system calls apart from the `Desktop` protocol, covered by tests |
| `MacDesktop`, `AccessibilityElement` | Read the Dock and windows through the Accessibility API |
| `LeftClickTap` | Receives left clicks and can swallow them |
| `DockCycler` | Connects the three parts above |
| `StatusMenu`, `LoginItem`, `AppDelegate` | Menu, start at login, permission |

```bash
swift test
```

The interface is in English and Ukrainian. To add a language, copy `Resources/en.lproj` and translate the strings.

## License

[MIT](LICENSE)
