# Dial

Your Surface Dial on Mac.

Dial is a macOS menu bar app for a Microsoft Surface Dial. It reads the dial over HID and maps rotation, click, double-click, and press-and-hold onto system actions and custom shortcuts.

This project is a work in progress. It is based on [MacDial](https://github.com/andreasjhkarlsson/mac-dial).

Documentation:

- [User guide](docs/user-guide.md)
- [Controllers](docs/controllers.md)
- [Building](docs/building.md)
- [Architecture](docs/architecture.md)
- [Current status](docs/status.md)

## Requirements

- macOS 14.4 or later
- Xcode
- A paired Surface Dial
- Accessibility permission

## Quick start

```bash
git clone --recurse-submodules https://github.com/skipchilat/surface-dial.git
cd surface-dial
./build_hidapi.sh
open Dial.xcodeproj
```

`build_hidapi.sh` needs CMake. The script looks on `PATH`, then in common install locations. Full build, signing, and fallback compile steps are in [docs/building.md](docs/building.md).

The Xcode project currently signs with team `7XRF3J9RS4`. Set the team to your Apple Development identity before a signed run.

## Current goals

### Base logic

- [x] Dial connection
- [x] Device events
  - [x] Configurable dialing direction
  - [x] Configurable dialing sensitivity
- [x] Controller interfaces

### UI

- [x] Status bar button with menu
- [x] Circular dialing plane
  - [x] Edge / corner auto absorb
  - [x] Custom controller icons
- [x] Settings window
  - [x] Dial Menu settings page

### Functions

- [x] Default controllers
  - [x] Scroll
  - [x] Playback
  - [x] Mission
  - [x] Brightness
  - [x] Keyboard Backlight
  - [x] Volume
  - [x] Zoom
  - [x] Tabs
  - [x] Desktops
- [x] Custom shortcut controllers
  - [x] Data storage
  - [x] Preference UI
    - [x] Named label
    - [x] SF icon chooser
- [x] Import and export of configurations
- [x] In-app update checks

See [docs/status.md](docs/status.md) for unfinished work and known issues.

## License

MIT. See [LICENSE](LICENSE). The copyright line in that file is the MacDial notice from Andreas Karlsson, 2021.
