# Current status

The root README still describes Dial as a work in progress. This page records the source as it stands.

## Working

- HID connection to a Surface Dial, including serial number and reconnect loop
- Rotation, press, release, click, and double-click staging
- Global sensitivity, direction, and haptics
- Built-in Scroll, Playback, Brightness, and Mission controllers
- Custom shortcut controllers with name, icon, rotation type, direction flags, and recorded keys
- Menu bar extra, controller list, and quick settings
- Menu bar status with the dial image and battery percentage
- Surface Dial widget with connection state and battery percentage
- Settings window for General, Controllers, Dial Menu, and More
- Press-and-hold circular dial menu, including edge and corner absorb
- Menu bar visibility toggles, including auto-hide while disconnected
- JSON import and export of global configurations and controller data
- GitHub Releases update checks and GitHub Issues feedback
- Launch at login
- Accessibility prompt and status
- English and Simplified Chinese string catalog
- Unsigned Debug compile of `Dial.app` after `hidapi` is built

## Known issues

- Signed builds fail on a Mac that lacks team `7XRF3J9RS4`.
- System Settings Bluetooth and the system Batteries widget still use the generic Bluetooth icon for the Surface Dial. Dial shows the dial image in its own menu and widget instead.
- Battery percentage needs Bluetooth permission for Dial. An unsigned Debug build can be denied that permission when launched as `Dial.app`.
- The Dial widget needs a signed build and the `group.studio.nnn.Dial` app group before it can show live status. An unsigned build may not appear in the widget gallery.
- `build_hidapi.sh` requires a system CMake install.
- Brightness controller description text disagrees with the rotation and click handlers. See [Controllers](controllers.md).
- In Controllers settings, swipe-to-delete on the **Inactivated** list calls `activated.remove(atOffsets:)`.
- `ControllerID` string conversion base64-encodes JSON, then tries to decode the original description bytes.
- Acknowledgements omit ISSoundAdditions; that entry is commented out.
- Playback imports ISSoundAdditions and leaves that module unused.
- Menu bar and settings connection labels wait 100 ms after an observation change before reading status, which the code comments describe as a delay workaround.
- Hardware logs every report to stdout.
- Update checks report the latest GitHub release. They do not download or install a new build. If the repository has no published release, a manual check says so.

## README checklist vs source

The source now supports the base logic, status bar, settings window, built-in controllers, shortcut preference UI, circular dialing plane, edge/corner absorb, Dial Menu settings, import/export, and update checks.
