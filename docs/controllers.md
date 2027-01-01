# Controllers

A controller receives dial events and performs an action. Dial ships four built-in controllers and supports custom shortcut controllers.

Built-in controllers cannot be renamed or reconfigured. Their detail pane shows a description of the intended actions. For Brightness, that description and the runtime handlers currently differ; this page follows the runtime handlers.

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

Runtime behavior:

| Gesture | Action |
|---|---|
| Rotate clockwise | Keyboard backlight up |
| Rotate counterclockwise | Keyboard backlight down |
| Click | Toggle keyboard backlight |
| Double-click | Toggle keyboard backlight (same handler as click) |
| Press and rotate clockwise | Screen brightness up (`⇧⌥` + brightness key) |
| Press and rotate counterclockwise | Screen brightness down (`⇧⌥` + brightness key) |

The in-app description currently says rotation changes screen brightness, press raises keyboard backlight, double-press lowers it, and press-and-rotate toggles keyboard backlight. The handlers above are what the dial actually posts.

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

Main is an internal agent. The default activated list contains Scroll, Playback, Brightness, and Mission.

- Press starts a delayed switch into agent mode
- While agent mode is active, rotation cycles activated controllers
- Click leaves agent mode
- Release after a hold that never rotated also leaves agent mode

While Main is the agent, Dial shows the circular dial menu. Clicking, or releasing after a rotate, hides it.
