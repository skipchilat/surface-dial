# Building

Dial is an Xcode macOS app that makes a Microsoft Surface Dial work on a Mac. The HID stack is the `hidapi` git submodule. Swift packages are resolved by Xcode.

## Prerequisites

- macOS 14.4 or later
- Xcode with the macOS SDK (the project was created with Xcode 15.3; a current Xcode works)
- Git
- CMake, if you use `build_hidapi.sh`
- An Apple Development certificate, if you want a signed app

Command Line Tools alone are enough to compile `hidapi`. Building `Dial.app` needs full Xcode.

## Clone

```bash
git clone --recurse-submodules https://github.com/skipchilat/surface-dial.git
cd surface-dial
```

If the clone omitted submodules:

```bash
git submodule update --init --recursive
```

The submodule lives at `lib/hidapi` and tracks [libusb/hidapi](https://github.com/libusb/hidapi). The revision currently recorded by this repo is `d0732cd` (`hidapi` 0.14.0 plus later commits).

## Build hidapi

The Xcode target looks for:

- Headers: `lib/hidapi/hidapi`
- Library: `lib/hidapi/build/src/mac/libhidapi.a`
- Release x86_64 library: `lib/hidapi/build_x86/src/mac/libhidapi.a`

Official script:

```bash
./build_hidapi.sh
```

That script runs CMake twice: a native static build, then an x86_64 build targeting macOS 10.15. It uses `cmake` from `PATH` when present, then looks in `/opt/homebrew/bin/cmake`, `/usr/local/bin/cmake`, and `/Applications/CMake.app/Contents/bin/cmake`. If none of those exist, the script exits with an error.

If CMake is unavailable, a native static library can be produced with the compiler:

```bash
mkdir -p lib/hidapi/build/src/mac
clang -c lib/hidapi/mac/hid.c \
  -I lib/hidapi/hidapi \
  -I lib/hidapi/mac \
  -O2 \
  -o lib/hidapi/build/src/mac/hid.o
ar rcs lib/hidapi/build/src/mac/libhidapi.a \
  lib/hidapi/build/src/mac/hid.o
```

The app also links IOKit and Core Foundation through `hidapi` at the Xcode link step.

## Open in Xcode

1. Open `Dial.xcodeproj`.
2. Select the **Dial** scheme.
3. Set **Signing & Capabilities → Team** to your Apple Development team.
4. Build and run.

The project currently stores team ID `7XRF3J9RS4`. A machine without that team’s certificate fails a signed build with:

```text
No signing certificate "Mac Development" found: No "Mac Development" signing certificate matching team ID "7XRF3J9RS4" with a private key was found.
```

## Command-line build

Signed Debug build, after the team is set to one this Mac can use:

```bash
xcodebuild -project Dial.xcodeproj -scheme Dial -configuration Debug -destination 'platform=macOS' build
```

Unsigned compile, useful to check that sources and `hidapi` link:

```bash
xcodebuild -project Dial.xcodeproj -scheme Dial -configuration Debug \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  build
```

On an Intel Mac with Xcode 26.5, the unsigned Debug build succeeded after `hidapi` was compiled as above. The product was:

```text
.derivedData/Build/Products/Debug/Dial.app
```

when `-derivedDataPath .derivedData` was passed. A default `xcodebuild` writes to Derived Data instead.

## Swift packages

Xcode resolves these from GitHub:

| Package | Pin in `Package.resolved` |
|---|---|
| [Defaults](https://github.com/sindresorhus/Defaults) | `main` @ `0f73f94` |
| [LaunchAtLogin](https://github.com/sindresorhus/LaunchAtLogin) | `main` @ `d811817` |
| [MenuBarExtraAccess](https://github.com/orchetect/MenuBarExtraAccess) | 1.0.5 |
| [SettingsAccess](https://github.com/orchetect/SettingsAccess) | 1.4.0 |
| [SFSafeSymbols](https://github.com/SFSafeSymbols/SFSafeSymbols) | 5.2.0 |

The first network build needs access to GitHub.

## Run

Launch `Dial.app`. The process is a menu bar agent (`LSUIElement`). Grant Accessibility, then pair the Surface Dial.

Hardened Runtime is enabled. App Sandbox is off. Entitlements request Bluetooth, the `group.studio.nnn.Dial` app group, and read-only access to user-selected files. The Dial widget extension is sandboxed and uses the same app group.

A signed build is required for the app group, and therefore for the widget to show live status. An unsigned Debug build can still compile the app and the widget.

Battery reads also need Bluetooth permission for Dial. If macOS denies that permission, grant it in **System Settings → Privacy & Security → Bluetooth**.

## Build settings of note

| Setting | Value |
|---|---|
| Deployment target | macOS 14.4 |
| Swift language mode | 5.0 |
| Bridging header | `Dial/Dial-Bridging-Header.h` |
| Other linker flags | `-lhidapi` |
| Widget bundle identifier | `studio.nnn.Dial.DialWidget` |
| App group | `group.studio.nnn.Dial` |
| Marketing version | 1.0 |
| Current project version | 1 |

Debug links `libhidapi` from `lib/hidapi/build/src/mac`. Release also points x86_64 at `lib/hidapi/build_x86/src/mac`.
