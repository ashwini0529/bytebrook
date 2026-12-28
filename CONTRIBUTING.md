# Contributing

Bug reports and pull requests are welcome. For a large change, please open an
issue first so we can agree on the approach.

## Develop

| Task | Command |
|---|---|
| Run the tests | `swift test` |
| Run without installing | `swift run Bytebrook` |
| Build `dist/Bytebrook.app` | `scripts/build-app.sh` |
| Build and install | `scripts/install.sh` |
| Redraw the icon | `swift scripts/make-icon.swift` |

Location permission and opening at login only work in the installed app, so use
`scripts/install.sh` to test those. Quit any other copy of Bytebrook first: a copy
started with `swift run` uses the same history file.

## Layout

- `Sources/BytebrookCore`: counters, rates, formatting and history. No UI, and unit tested.
- `Sources/Bytebrook`: the menu bar item, popover, Wi-Fi details and login item.

## Guidelines

- Keep logic in `BytebrookCore` and add tests for it.
- Avoid third-party dependencies.
- Bytebrook runs all day, so check CPU use when changing anything that runs every second.
- Make no network request the user did not ask for.

## Release

1. Update `CFBundleShortVersionString` and `CFBundleVersion` in `Resources/Info.plist`.
2. Run `CODESIGN_IDENTITY="Developer ID Application: …" scripts/build-app.sh`.
3. Notarize the app with `xcrun notarytool` and staple the ticket with `xcrun stapler`.
   Without this, macOS blocks downloaded copies until the user allows them in System Settings.
