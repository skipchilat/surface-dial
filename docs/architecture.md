# Architecture

Dial is a SwiftUI macOS app with a small HID device layer. One process owns the menu bar extra, the settings window, and the Surface Dial connection.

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
        ├── MainController     press-and-hold agent, controller cycling
        └── current Controller Scroll, Playback, Brightness, Mission, or Shortcuts
                │
                ▼
           Input / CGEvent     keys, media keys, mouse, scroll
```

`DialApp` creates a global `dial` instance. `AppDelegate` forces that instance to load, switches the process to accessory activation policy, and requests Accessibility.

HID reads run on a background thread. Button and rotation callbacks are dispatched to the main thread before controllers post `CGEvent`s.

## Device layer

`Hardware` talks to vendor `0x045E`, product `0x091B`.

Connection loop:

1. `hid_open` the dial
2. Read the serial string and mark the device connected
3. Buzz three times
4. Write a feature report that sets 360 steps per turn and the haptic mode
5. Block on `hid_read`
6. On a failed read, drop the device and wait 1 second

Input report `0x01` carries button state in byte 1 and rotation in bytes 2–3. Byte 3 `0x00` is clockwise; `0xFF` is counterclockwise. Parsed direction is then multiplied by the global direction setting.

Haptics:

- Feature report `0x01` configures sensitivity and auto-trigger style (`0x03` buzz, `0x02` none)
- Output report writes a buzz with a repeat count

`hid_close` is commented out because it previously raised `EXC_BAD_ACCESS`. Disconnect currently drops the pointer and leaves the handle unclosed.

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

Default activated IDs: Scroll, Playback, Brightness, Mission. Maximum list size used for wrap-around cycling: 10.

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
| Settings | SwiftUI `Settings` scene with General, Controllers, Dial Menu, More |
| Controllers editor | `NavigationSplitView` swapped in when the Controllers tab is selected |
| About | Separate `NSWindow` hosting `AboutView` |

`DialMenuView` still contains a commented radial menu. `SurfaceDial` also has a commented `DialWindow`. The live app shows the menu bar extra and settings window only.

Settings persistence uses the Defaults package. Keys include haptics, sensitivity, direction, menu bar flags, dial-menu appearance values, and controller lists.

## Code layout

```text
Dial/
  DialApp.swift, AppDelegate.swift
  Device/            Hardware, SurfaceDial
  Controllers/       protocol, Main, builtins, Shortcuts
  Utilities/         Input, permissions, event monitor, shortcuts
  Settings/          settings window and controller editors
  Menu Bar/          extra icon and menu
  Dial Menu/         Segment shape; DialMenuView is commented out
  View Auxiliaries/  About, shared views
  Extensions/        Defaults, symbols, strings
  Tips/              Bluetooth connection tip
  Localizable.xcstrings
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
- ISSoundAdditions is linked and imported by Playback; volume changes currently go through `Input.postAuxKeys`

## Concurrency notes

HID reads run on a dedicated `Thread`. Button and rotation callbacks are dispatched to the main queue before controllers post events. Button-state UI updates are dispatched to the main queue with a 10 ms delay. Menu and settings views observe `Hardware.connectionStatus` through `observationTrackingStream`, then apply another 100 ms main-queue delay before reading the published status.
