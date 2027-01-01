# Current status

Dial is the macOS app that makes a Microsoft Surface Dial work on a Mac. The root README still describes Dial as a work in progress. This page records the source as it stands.

## Working

- HID connection to a Surface Dial, including serial number and reconnect loop
- Rotation, press, release, click, and double-click staging
- Global sensitivity, direction, and haptics
- Built-in Scroll, Playback, Brightness, Mission, Keyboard Backlight, Volume, Zoom, Tabs, and Desktops controllers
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
- `build_hidapi.sh` requires CMake. The script looks on `PATH`, then in `/opt/homebrew/bin`, `/usr/local/bin`, and `/Applications/CMake.app`.
- Update checks report the latest GitHub release and can open that release page. They do not download or install a new build. If the repository has no published release, a manual check says so.

## README vs source

The root README summarizes Mac setup, first launch, and the current feature set. This page remains the detailed record of working behavior and known issues.
