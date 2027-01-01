# Current status

The root README still describes Dial as a work in progress. This page records the source as it stands.

## Working

- HID connection to a Surface Dial, including serial number and reconnect loop
- Rotation, press, release, click, and double-click staging
- Global sensitivity, direction, and haptics
- Built-in Scroll, Playback, Brightness, and Mission controllers
- Custom shortcut controllers with name, icon, rotation type, direction flags, and recorded keys
- Menu bar extra, controller list, and quick settings
- Settings window for General, Controllers, and More
- Launch at login
- Accessibility prompt and status
- English and Simplified Chinese string catalog
- Unsigned Debug compile of `Dial.app` after `hidapi` is built

## Unfinished

| Area | Current state |
|---|---|
| Circular dial menu | `DialMenuView` is fully commented out. `SurfaceDial` window code is commented out. |
| Edge / corner absorb | No live dial window exists to absorb. |
| Dial Menu settings tab | Placeholder `Hello, World!` text. Thickness, animation, and cursor-placement defaults exist and are unused by live UI. |
| Menu bar visibility toggles | General settings stores `menuBarItemEnabled` and `menuBarItemAutoHidden`. `DialApp` always installs the menu bar extra. |
| Update checks | Toggle and button are present. The updater call is commented out. |
| Feedback | Button opens URL `placeholder`. |
| Import / export | Buttons and share links exist. Import actions are empty. Export shares the string `Test`. |
| Controller cycling haptics | `Defaults.cycleControllers` has a `TODO: Buzz` comment. |
| Device close | `hid_close` is commented out. |

## Known issues

- Signed builds fail on a Mac that lacks team `7XRF3J9RS4`.
- `build_hidapi.sh` requires a system CMake install.
- Brightness controller description text disagrees with the rotation and click handlers. See [Controllers](controllers.md).
- In Controllers settings, swipe-to-delete on the **Inactivated** list calls `activated.remove(atOffsets:)`.
- `ControllerID` string conversion base64-encodes JSON, then tries to decode the original description bytes.
- About window GitHub links point at `https://github.com/NNN-Studio/Dial`. This checkout’s remote is `https://github.com/skipchilat/surface-dial.git`.
- Acknowledgements omit ISSoundAdditions; that entry is commented out.
- Playback imports ISSoundAdditions and leaves that module unused.
- Menu bar and settings connection labels wait 100 ms after an observation change before reading status, which the code comments describe as a delay workaround.
- Hardware logs every report to stdout.

## README checklist vs source

The previous README marked every listed goal complete. The source supports the base logic, status bar, settings window, built-in controllers, and shortcut preference UI. A live circular dialing plane and edge/corner absorb remain unfinished.
