# Dial

Microsoft Surface Dial support for Mac.

Dial is a macOS menu bar app that makes a Microsoft Surface Dial work on a Mac. Pair the dial over Bluetooth, launch Dial, and use rotation, click, double-click, and press-and-hold to control Mac apps, media, scrolling, brightness, and custom shortcuts.

This project is a work in progress. It is based on [MacDial](https://github.com/andreasjhkarlsson/mac-dial).

Documentation:

- [User guide](docs/user-guide.md)
- [Controllers](docs/controllers.md)
- [Building](docs/building.md)
- [Architecture](docs/architecture.md)
- [Current status](docs/status.md)

## Requirements

- A Mac running macOS 14.4 or later
- Xcode
- A Microsoft Surface Dial, paired to that Mac over Bluetooth
- Accessibility permission, so Dial can send keyboard, mouse, and media events to other Mac apps
- Bluetooth permission, so Dial can read the Surface Dial battery percentage

## Quick start

```bash
git clone --recurse-submodules https://github.com/skipchilat/surface-dial.git
cd surface-dial
./build_hidapi.sh
open Dial.xcodeproj
```

`build_hidapi.sh` needs CMake. The script looks on `PATH`, then in common install locations. Full build, signing, and fallback compile steps are in [docs/building.md](docs/building.md).

The Xcode project currently signs with an internal team. Set the team to your Apple Development identity before a signed run.

## First launch on a Mac

1. Pair the Surface Dial in **System Settings → Bluetooth**.
2. Build and launch `Dial.app`. Dial lives in the menu bar and has no Dock icon while it is running, except when the About window is open.
3. Grant Accessibility when Dial asks. You can also request it later from **Settings → More… → Permissions**.
4. If macOS asks for Bluetooth access, allow Dial in **System Settings → Privacy & Security → Bluetooth**.
5. Confirm the menu bar icon is fully opaque. A dimmed icon means the dial is disconnected.

If the dial is already paired and Dial still shows disconnected, use the reconnect button in **Settings → General**, or the reconnect item in the menu bar menu.

Gesture details, controller actions, and settings are in the [user guide](docs/user-guide.md).

## What Dial does

- Connects to a paired Surface Dial and reconnects after a drop
- Maps rotation, click, double-click, and press-and-hold onto Mac actions
- Ships Scroll, Playback, Brightness, Mission, Keyboard Backlight, Volume, Zoom, Tabs, and Desktops controllers
- Supports custom shortcut controllers
- Shows a menu bar extra, settings window, circular dial menu, and Surface Dial widget
- Imports and exports configurations, and checks GitHub Releases for updates

See [docs/status.md](docs/status.md) for unfinished work and known issues.

## Known issues

- Signed builds fail on a Mac that lacks team. Set **Signing & Capabilities → Team** to your Apple Development identity.
- If Accessibility was granted to an older build, macOS may require removing Dial from the Accessibility list and granting it again.
- Battery percentage needs Bluetooth permission for Dial. An unsigned Debug build can be denied that permission when launched as `Dial.app`.
- The Dial widget needs a signed build and the `group.studio.nnn.Dial` app group before it can show live status.

## License

MIT. See [LICENSE](LICENSE). The copyright line in that file is the MacDial notice from Andreas Karlsson, 2021.
