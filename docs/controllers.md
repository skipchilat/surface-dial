# Controllers

A controller receives Surface Dial events and performs a Mac action. Dial ships built-in controllers and supports custom shortcut controllers.

Built-in controllers cannot be renamed or reconfigured. Their detail pane shows a description of the intended actions.

## Shared behavior

- Global direction can reverse rotation for built-in controllers.
- Global haptics can be turned off. A controller still decides whether it wants haptic feedback.
- Continuous controllers can ask the dial firmware for automatic haptic ticks. Stepping controllers buzz from software when haptics are enabled.
- Press-and-hold is handled by the Main controller before the current controller sees rotation.

## Scroll

Rotation type: continuous. Haptics: off.

| Gesture | Action |
|---|---|
| Rotate | Scroll vertically at the pointer, 30 pixels per event |
| Fast rotate, after a short acceleration ramp | Scroll 60 pixels per event |
| Press | Middle mouse button down |
| Release | Middle mouse button up |
| Press and rotate | Scroll in the opposite direction |

Scroll events are posted at the current pointer location.

## Playback

Rotation type: continuous. Haptics: off.

| Gesture | Action |
|---|---|
| Rotate clockwise | Right arrow |
| Rotate counterclockwise | Left arrow |
| Click | Play / pause media key |
| Double-click | Send play / pause again, then mute |
| Press and rotate clockwise | Volume up (`⇧⌥` + volume key) |
| Press and rotate counterclockwise | Volume down (`⇧⌥` + volume key) |

The double-click path sends play / pause a second time so the first click’s pause is undone, then sends mute.

## Brightness

Rotation type: continuous. Haptics: off.

| Gesture | Action |
|---|---|
| Rotate clockwise | Screen brightness up |
| Rotate counterclockwise | Screen brightness down |
| Press and rotate clockwise | Screen brightness up in smaller steps (`⇧⌥` + brightness key) |
| Press and rotate counterclockwise | Screen brightness down in smaller steps (`⇧⌥` + brightness key) |

## Keyboard Backlight

Rotation type: continuous. Haptics: off.

| Gesture | Action |
|---|---|
| Rotate clockwise | Keyboard backlight up |
| Rotate counterclockwise | Keyboard backlight down |
| Click | Toggle keyboard backlight |
| Double-click | Toggle keyboard backlight (same handler as click) |
| Press and rotate | Same as rotate |

## Volume

Rotation type: continuous. Haptics: off.

| Gesture | Action |
|---|---|
| Rotate clockwise | Volume up |
| Rotate counterclockwise | Volume down |
| Click | Mute |
| Press and rotate clockwise | Volume up in smaller steps (`⇧⌥` + volume key) |
| Press and rotate counterclockwise | Volume down in smaller steps (`⇧⌥` + volume key) |

## Zoom

Rotation type: continuous. Haptics: off.

| Gesture | Action |
|---|---|
| Rotate clockwise | Zoom in (`⌘=`) |
| Rotate counterclockwise | Zoom out (`⌘-`) |
| Click | Reset zoom (`⌘0`) |
| Press and rotate | Same as rotate |

Zoom uses the frontmost app’s standard shortcuts.

## Tabs

Rotation type: stepping. Haptics: on.

| Gesture | Action |
|---|---|
| Rotate clockwise | Next tab (`⌃⇥`) |
| Rotate counterclockwise | Previous tab (`⌃⇧⇥`) |
| Press and rotate | Same as rotate |

## Desktops

Rotation type: stepping. Haptics: on.

| Gesture | Action |
|---|---|
| Rotate clockwise | Move right a space (`⌃→`) |
| Rotate counterclockwise | Move left a space (`⌃←`) |
| Click | Mission Control (`⌃↑`) |
| Press and rotate | Same as rotate |

Spaces switching needs the Mission Control keyboard shortcuts for Move left a space and Move right a space.

## Mission

Rotation type: stepping. Haptics: on.

| Gesture | Action |
|---|---|
| Rotate clockwise | `⌘⇥` (App Switcher forward) |
| Rotate counterclockwise | `⇧⌘⇥` (App Switcher backward) |
| Release, after rotation | Return |
| Click | Same as release, if Mission is already in a switcher session |

Each rotation step cancels a pending Escape. If rotation stops, Escape is posted after three double-click intervals. A haptic buzz is requested on each step.

## Custom shortcut controllers

A shortcut controller stores:

- Name and SF Symbol
- Haptic feedback flag
- Follows physical direction
- Alternates direction (applied after physical direction)
- Rotation type: continuous or stepping
- Six shortcut slots:
  - Rotate clockwise / counterclockwise
  - Press
  - Double press
  - Press and rotate clockwise / counterclockwise

Record a shortcut by clicking the recorder, then pressing the keys. Escape cancels recording. The context menu resets a slot to empty.

A shortcut is a set of keys plus modifier flags. Dial posts those keys with the recorded modifiers.

If the controller’s rotation type is stepping and haptics are on, Dial buzzes after posting the shortcut.

## Main controller

Main is an internal agent. The default activated list contains Scroll, Playback, Brightness, and Mission. Keyboard Backlight, Volume, Zoom, Tabs, and Desktops are available from the Controllers add menu and start inactivated.

- Press starts a delayed switch into agent mode
- While agent mode is active, rotation cycles activated controllers
- Click leaves agent mode
- Release after a hold that never rotated also leaves agent mode

While Main is the agent, Dial shows the circular dial menu. Clicking, or releasing after a rotate, hides it.
