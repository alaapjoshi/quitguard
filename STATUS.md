# QuitGuard Status

## Built

- Native macOS menu-bar app with a `CGEventTap`.
- Command-Q hold timer with a one-second threshold.
- Progress-ring HUD and enable/disable menu control.
- Accessibility permission detection and settings shortcut.
- Swift unit-style tests and `--selftest` mode.
- Ad-hoc-signed application bundle and versioned release zip.

## Passed

- `make test`
- `make lint`
- `make release`

Release zip: `dist/QuitGuard-1.0.0.zip`

SHA-256: `f96c0629fe40dd7e9753af799bf097b00b5b40c7922d043bb69dac51102f67e4`

## Unverified

- Visual menu-bar and HUD presentation.
- Interactive Accessibility and Input Monitoring permission flows.
- Actual hold-and-quit behavior with another macOS app.
- Application launch and persistence across a macOS login session.
