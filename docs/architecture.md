# Architecture

Dial is a SwiftUI macOS app that makes a Microsoft Surface Dial work on a Mac. It has a small HID device layer. One process owns the menu bar extra, the settings window, and the Surface Dial connection.

## Runtime overview

```text
Surface Dial (Bluetooth HID)
        │
        ▼
   hidapi  (lib/hidapi)
        │
        ▼
   Hardware          background thread, report parse, haptics
        │
        ▼
   SurfaceDial       click / double-click / hold / rotation staging
        │
        ├── MainController     press-and-hold agent, controller cycling, dial menu
        └── current Controller Scroll, Playback, Brightness, Mission, Keyboard Backlight, Volume, Zoom, Tabs, Desktops, or Shortcuts
                │
                ▼
           Input / CGEvent     keys, media keys, mouse, scroll
```

`DialApp` creates a global `dial` instance. `AppDelegate` forces that instance to load, switches the process to accessory activation policy, and requests Accessibility.

HID reads run on a background thread. Button and rotation callbacks are dispatched to the main thread before controllers post `CGEvent`s. `connectionStatus` is published on the main queue.

## Device layer

`Hardware` talks to vendor `0x045E`, product `0x091B`.

Battery is not part of the HID reports. After HID connects, `DialBatteryMonitor` reads the Bluetooth Battery Service (`0x180F` / `0x2A19`) from the already paired peripheral, then closes that GATT session. The latest connection and battery values are written to the `group.studio.nnn.Dial` app group for the widget.

Connection loop:

1. `hid_open` the dial
2. Read the serial string and mark the device connected
3. Buzz three times
4. Write a feature report that sets 360 steps per turn and the haptic mode
5. Read with `hid_read_timeout` so the loop can stop cleanly
6. On a failed read, close the handle on the read thread, drop the device, and wait 1 second

Input report `0x01` carries button state in byte 1 and rotation in bytes 2–3. Byte 3 `0x00` is clockwise; `0xFF` is counterclockwise. Parsed direction is then multiplied by the global direction setting.

Haptics:

- Feature report `0x01` configures sensitivity and auto-trigger style (`0x03` buzz, `0x02` none)
- Output report writes a buzz with a repeat count

Disconnect closes the HID handle on the read thread after the current read returns. `stop()` asks that thread to exit and waits for it, so `hid_close` is not called from the main thread while a read is in progress.

The bridging header imports `hidapi.h` and declares private CoreGraphics connection APIs. Those CoreGraphics symbols are unused by the current Swift sources.

## Event staging

`SurfaceDial` implements `InputHandler`.

- Press records a timestamp and asks Main to become agent after `NSEvent.doubleClickInterval`
- Release cancels a pending agent switch, then classifies click vs double-click with the same interval
- Rotation accumulates degrees
- A rotation session starts after more than 10 degrees
- After `NSEvent.keyRepeatDelay` with no rotation, the session ends
- Continuous events fire when accumulated degrees cross `sensitivity.flow`
- Stepping events fire when accumulated degrees cross `sensitivity.gap`

The current controller is Main while Main is agent; otherwise it is `Defaults.currentController`.

## Controllers

`Controller` is a class-bound protocol: identity, name, symbol, haptics, rotation type, and the click / rotation / release callbacks.

`ControllerID` is either `.builtin(...)` or `.shortcuts(settings)`. Shortcut settings are stored by value inside the ID, and `Defaults.saveController` writes edits back into the activated and inactivated arrays.

Built-in controllers are singletons. Shortcut controllers are constructed from stored settings when an ID is resolved.

Default activated IDs: Scroll, Playback, Brightness, Mission. Keyboard Backlight, Volume, Zoom, Tabs, and Desktops are also built in and start inactivated. Maximum list size used for wrap-around cycling: 10.

## Input posting

`Input` posts:

- Keyboard events through `CGEvent` on `.cghidEventTap`
- Media and brightness keys as `NSEvent` system-defined events
- Mouse buttons at the current pointer location
- Pixel scroll wheel events

Accessibility trust is required for those events to reach other apps.

## UI

| Surface | Implementation |
|---|---|
| Menu bar extra | `MenuBarExtra` plus `MenuBarExtraAccess` for a custom icon view |
| Menu status | Dial image, serial number, and battery percentage |
| Widget | `DialWidget` shows the dial image, connection state, and battery |
| Settings | SwiftUI `Settings` scene with General, Controllers, Dial Menu, More |
| Controllers editor | Two-pane list and detail inside the Settings `TabView` |
| Dial menu | Borderless `DialWindow` hosting SwiftUI `DialMenuView` |
| About | Separate `NSWindow` hosting `AboutView` |

Press-and-hold shows `DialWindow`. The window ignores mouse events, joins all Spaces, and sits above normal windows. Placement uses `dialMenuAppearsAtCursor`. Edge and corner absorb shifts the window inward and rotates the icon ring. Thickness, animation, and cursor placement are edited on the Dial Menu settings tab.

The menu bar extra is inserted only when `menuBarItemEnabled` is on. If `menuBarItemAutoHidden` is on, the extra is removed while the dial is disconnected. Re-opening Dial while the extra is hidden opens Settings.

Settings persistence uses the Defaults package. Keys include haptics, sensitivity, direction, menu bar flags, dial-menu appearance values, automatic update checks, and controller lists.

## Code layout

```text
Dial/
  DialApp.swift, AppDelegate.swift
  Device/            Hardware, SurfaceDial, DialBatteryMonitor
  Controllers/       protocol, Main, builtins, Shortcuts
  Utilities/         Input, permissions, event monitor, shortcuts, DialStatusStore
  Settings/          settings window and controller editors
  Menu Bar/          extra icon and menu
  Dial Menu/         DialWindow, DialMenuView, Segment shape
  View Auxiliaries/  About, shared views
  Extensions/        Defaults, symbols, strings
  Tips/              Bluetooth connection tip
  Localizable.xcstrings
DialWidget/          WidgetKit extension
lib/hidapi/          submodule
build_hidapi.sh
Dial.xcodeproj
```

## Dependencies

- `hidapi` for HID open/read/write/feature reports
- Defaults for preferences
- SFSafeSymbols for controller icons
- MenuBarExtraAccess for the custom status item
- SettingsAccess for the Settings menu item
- LaunchAtLogin for the login-item toggle

## Concurrency notes

HID reads run on a dedicated `Thread`. Button and rotation callbacks are dispatched to the main queue before controllers post events. `connectionStatus` is published on the main queue. Menu and settings views observe `Hardware.connectionStatus` through `observationTrackingStream` and apply the published status immediately.
