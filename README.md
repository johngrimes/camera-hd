# camera-hd

Keeps a USB webcam at 1080p on macOS.

macOS shares a single camera format between all of the apps that are using a camera. If Teams is using the camera at 1080p and Zoom then opens it at 640x480, the video in Teams also drops to 640x480.

`camera-hd` runs in the background and watches the format of one camera. When an app changes it, `camera-hd` sets it back to 1080p. It does not capture any video, so it does not need permission to use the camera.

## Requirements

- macOS 14 or later
- The Xcode Command Line Tools (`xcode-select --install`)
- A USB camera that supports 1080p

It has been tested with a Logitech C925e on macOS 27.2.1, using Teams, Zoom and Firefox.

## Installation

Edit these values in `local.camera-hd.plist`:

- The path to your home directory, which appears in `ProgramArguments` and `StandardErrorPath`
- The name of your camera, which is the last item in `ProgramArguments`

This command lists the names of the connected cameras:

```sh
system_profiler SPCameraDataType
```

Then run the install script:

```sh
./install.sh
```

This runs the tests, installs the program to `~/.local/bin/camera-hd` and adds a launch agent that starts it at login. Run it again after making any changes.

## Checking that it works

Each change is logged to `~/Library/Logs/camera-hd.log`, with the time in UTC:

```
2026-12-23T03:02:50Z Ready
2026-12-23T03:02:53Z Restored 1080p from 1280x720
```

## Limitations

- The video may be briefly interrupted when the format is restored.
- This only controls the video that the camera sends to the Mac. Each app still decides the resolution that it sends to other people. For example, [Google Meet does not support 1080p in Firefox or Safari](https://support.google.com/meet/answer/9302964).
- Apps cannot use the camera at any other resolution while this is running, including higher ones.

## Removal

```sh
launchctl bootout gui/$(id -u)/local.camera-hd
rm ~/Library/LaunchAgents/local.camera-hd.plist ~/.local/bin/camera-hd
```
