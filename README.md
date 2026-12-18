# QuitGuard

> Hold Command-Q for about one second to quit instead of quitting apps by accident.

**Status:** Experimental. Built and self-tested; GUI behavior checked by launch smoke test only. Bug reports welcome.

## About

QuitGuard is a small macOS menu-bar app that intercepts Command-Q and requires a deliberate hold. It was designed for people who close apps accidentally through keyboard slips or repeated Command-Q presses.

## Features

- Holds Command-Q for approximately one second before allowing an app quit.
- Swallows quick Command-Q taps.
- Displays a centered progress ring while the hold is in progress.
- Runs as a menu-bar-only app with no Dock icon.
- Includes an enable/disable menu toggle.
- Opens Accessibility settings and explains missing permission.
- Runs completely offline with no dependencies.

## Install

Build and install locally:

```sh
make install
```

After first release: `brew install --cask alaapjoshi/tap/quitguard`

The app requires macOS 13 or later.

## Usage

1. Run QuitGuard from Applications.
2. Grant Accessibility permission when prompted or choose "Open Accessibility Settings" in the menu.
3. Press and hold Command-Q for about one second.
4. Use the status-item menu to disable or quit QuitGuard.

The permission prompt is required because macOS uses global event taps to observe Command-Q.

## How It Works

QuitGuard uses a `CGEventTap` to intercept Command-Q key-down and key-up events. A pure timer state tracks elapsed time and only invokes app termination after the threshold is reached. Every intercepted quick tap is consumed so it cannot trigger a normal quit.

The Swift sources are compiled directly with `swiftc`. The app is ad-hoc signed and packaged without Xcode.

## Limitations

- Accessibility permission is mandatory.
- Input Monitoring permission may also be requested by macOS depending on system settings.
- The app is menu-bar-only and is not a system-wide replacement for macOS app quit policy.
- Accessibility or input policy changes from macOS updates may affect event taps.
- Quick-tap behavior is intercepted only while the guard is enabled and its event tap is active.
- The paid alternative is CommandQ ($).

## Contributing

Run `make test` and `make lint` before submitting changes. Keep the app dependency-free and the Sources folder small.

## Author

Alaap Joshi - Computer Science + Data Science, Rutgers University-New Brunswick

## License

MIT
