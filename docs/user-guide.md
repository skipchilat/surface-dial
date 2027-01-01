# User guide

Dial is a menu bar utility. It has no Dock icon while it is running, except when the About window is open.

## Requirements

- macOS 14.4 or later
- A Microsoft Surface Dial
- Bluetooth, so the Mac can see the dial
- Accessibility permission, so Dial can post keyboard, mouse, and media events

The Xcode project targets macOS 14.4. Bundle identifier: `studio.nnn.Dial`.

## First launch

1. Pair the Surface Dial in **System Settings → Bluetooth**.
2. Build and launch `Dial.app` (see [Building](building.md)).
3. Grant Accessibility when Dial asks. You can also request it later from **Settings → More… → Permissions**.
4. Confirm the menu bar icon is fully opaque and shows the current controller symbol. A dimmed icon with a cellular-bars animation means the dial is disconnected.

If the dial is already paired and Dial still shows disconnected, use the reconnect button in **Settings → General**, or the reconnect item in the menu bar menu.

After a failed connection or a disconnect, Dial waits 60 seconds before trying again.

## Menu bar

Click the menu bar icon to open the menu.

- Connection status and the dial serial number, when connected
- The list of activated controllers
- Quick settings for haptics, sensitivity, and direction
- **Starts with macOS**
- **Settings…** (`⌘,`)
- **About Dial…** (`⌘I`)
- **Quit** (`⌘Q`)

Option-number shortcuts in the menu select a controller by list position when that shortcut can be formed from the index.

The menu bar icon shows a puck symbol. When connected, it also shows the current controller’s SF Symbol.

## Dial gestures

Dial recognizes four hardware events: press, release, rotate clockwise, and rotate counterclockwise.

| Gesture | Typical result |
|---|---|
| Click | Current controller’s press action |
| Double-click | Current controller’s double-press action |
| Rotate | Current controller’s rotation action |
| Press and rotate | Current controller’s pressed-rotation action |
| Press and hold, then rotate | Cycle the activated controller list |

Press-and-hold uses the system double-click interval. After that delay, the Main controller becomes the agent, the dial buzzes, and rotation moves through activated controllers. A click or rotation before the delay cancels the hold.

Controller cycling uses the physical rotation direction after the global direction setting is applied, then reverses that value. Wrapping happens only when the activated list has reached 10 controllers.

## Settings

Open **Settings…** from the menu bar menu.

### General

- Dial artwork, connection label, and reconnect button
- Menu bar item toggles (see [Current status](status.md); these values are stored, and the menu bar extra currently stays visible)
- Global haptic feedback
- Sensitivity: Low, Medium, Natural, High, Extreme
- Direction: Clockwise or Counterclockwise
- Starts with macOS

Default sensitivity is Natural. Default direction is Clockwise. Global haptics default to on.

Sensitivity changes how many steps make one full turn:

| Sensitivity | Steps per turn | Continuous density |
|---|---|---|
| Low | 5 | 60 |
| Medium | 7 | 90 |
| Natural | 10 | 120 |
| High | 30 | 240 |
| Extreme | 45 | 360 |

### Controllers

The Controllers tab lists activated and inactivated controllers.

- Check or uncheck a row to activate or deactivate it
- Reorder rows by dragging
- Use **+** to add a built-in controller or a new shortcut controller
- Use **−** to remove the selected controller
- Open a row to inspect a built-in controller or edit a shortcut controller

Built-in controllers keep their names and icons. Shortcut controllers can be renamed, given an SF Symbol, and assigned key combinations.

New controllers are added to the inactivated list. Activate them before the dial can use them.

Default activated controllers: Scroll, Playback, Brightness, Mission.

### Dial Menu

This tab currently shows placeholder text. The on-screen circular menu is unfinished. See [Current status](status.md).

### More…

- Version string, with a copy button
- Update check UI (the check currently prints to the console)
- Accessibility status and **Request Access…**
- Feedback button (opens a placeholder URL)
- About window
- Reset global configurations
- Reset controller data

Import and export controls are present and unfinished.

## Permissions and privacy

Dial runs unsandboxed. It needs:

- Bluetooth, declared in entitlements
- Accessibility, requested at launch
- HID access to the Surface Dial through `hidapi`

If Accessibility was granted to an older build, macOS may require removing Dial from the Accessibility list and granting it again.

## Localization

The string catalog includes English and Simplified Chinese.
