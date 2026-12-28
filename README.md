# Bytebrook

[![CI](https://github.com/ashwini0529/bytebrook/actions/workflows/ci.yml/badge.svg)](https://github.com/ashwini0529/bytebrook/actions/workflows/ci.yml)

Live network speed in your Mac's menu bar, in both MB/s and Mbps. Click it for
Wi-Fi details and usage history.

<img src="docs/images/menu-bar.png" width="139" alt="Menu bar item: download 12.4 MB/s and 99.2 Mbps, upload 1.1 MB/s and 8.8 Mbps">

<img src="docs/images/popover.png" width="673" alt="Bytebrook popover with live speeds, a speed graph, data used per day, Wi-Fi details and network addresses">

*The connection details and history shown here are sample data.*

## Features

- **Live speed** for download and upload, updated every second. Show both units or just one.
- **Wi-Fi details:** network name, signal, noise, link rate, band, channel, standard and security.
- **Network details:** IP addresses, router, DNS servers, and your public IP on request.
- **Usage history:** data used today and over the last 7 and 30 days, with a daily chart.
- **Opens at login,** which you can turn off.
- Native Swift with no third-party dependencies.

## Install

Bytebrook needs macOS 14 or later. To build it, you need Xcode 16 or later.

```bash
git clone https://github.com/ashwini0529/bytebrook.git
cd bytebrook
scripts/install.sh
```

This builds Bytebrook, copies it to `/Applications` and opens it.

To uninstall, turn off **Open at login**, quit Bytebrook, and delete
`/Applications/Bytebrook.app` and `~/Library/Application Support/Bytebrook`. Then clear its settings:

```bash
defaults delete io.github.ashwini0529.Bytebrook
```

## MB/s or Mbps?

They measure the same thing. A byte is 8 bits, so 1 MB/s is 8 Mbps. Internet
providers advertise Mbps, while browsers and file copies usually show MB/s.

## Good to know

- **The Wi-Fi name needs Location permission.** macOS treats it as location data.
  Bytebrook never reads your location, and everything else works without the permission.
- **History starts when you install Bytebrook.** macOS keeps no daily record to import,
  and traffic is counted only while Bytebrook is running.
- **Local traffic counts too,** such as copying files to a NAS. Traffic through a VPN is counted once.

## Privacy

There is no telemetry. Usage history stays on your Mac, in
`~/Library/Application Support/Bytebrook/usage.json`.

Bytebrook makes one kind of outside request: when you click **Look Up** next to
Public IP, it asks [ipify.org](https://www.ipify.org), which sees your IP address.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
