# Mic Muter

<p align="center">
  <img src="Resources/readme-icon.png" width="128" alt="Mic Muter icon">
</p>

A menu bar app for muting and unmuting your selected microphone with a click or keyboard shortcut.

Website: https://goerwin.github.io/mic-muter/

## Features

- Choose an input device or follow System Default.
- Use the device's mute control, or save and restore its input level when no mute control is available.
- See six status states, an optional toggle HUD, and VoiceOver labels.
- Optionally launch at login.

## Installation

Requires macOS 14 or later. Download `MicMuter-<version>.dmg` from the [latest release](https://github.com/goerwin/mic-muter/releases/latest), open it, and drag `Mic Muter.app` to `/Applications`.

Use **Check for Updates…** in the popover to install new releases. Releases are signed with an Apple Development certificate but are not notarized. If macOS blocks the first launch, choose **Open Anyway** in **System Settings > Privacy & Security**. Sparkle verifies updates with EdDSA signatures.

## Privacy and permissions

Mic Muter does not capture, record, or send audio. It reads input device names and mute or volume controls, and changes those controls when you toggle mute. Your selected device, app settings, and saved input levels stay in local macOS preferences.

Microphone, Accessibility, and Input Monitoring permissions are not required. macOS manages **Launch at Login** under **System Settings > General > Login Items**.

## Development

Requires Xcode and `swift-format`.

```sh
make build                         # Build the app
make test                          # Run core tests and the icon smoke test
make lint                          # Check Swift formatting
make ci                            # Run all of the above, as CI does
make install                       # Build and install the app
make icons                         # Render the app icon from Resources/MicMuterIcon.svg
make release VERSION=1.2.3         # Build a universal DMG
```

## Releases

From a clean `main` that's pushed, run `make release-patch`, `make release-minor` or `make release-major`. It previews the release notes and, after you confirm, pushes the version tag. GitHub Actions then publishes `MicMuter-<version>.dmg`, its `SHA256SUMS` and the signed `appcast.xml` that Sparkle checks for updates.

The release runs the shared [Mac release workflow](https://github.com/goerwin/dotfiles#mac-releases), which lists the repository secrets it needs.

## License

Mic Muter's source code is licensed under the [MIT License](LICENSE). The Mic Muter name, app icon, and original brand artwork are not covered by that license and are all rights reserved. Unofficial forks and redistributions must use their own branding and must not imply endorsement or affiliation.
