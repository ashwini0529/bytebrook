import SwiftUI

struct WiFiSection: View {
    let wifi: WiFiInfo
    let location: LocationPermission

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            SectionTitle(title: "Wi-Fi")
            switch wifi.state {
            case .unavailable: message("No Wi-Fi hardware found.")
            case .off: message("Wi-Fi is off.")
            case .disconnected: message("Not connected to a Wi-Fi network.")
            case .connected: details
            }
        }
    }

    private func message(_ text: String) -> some View {
        Text(text).font(.callout).foregroundStyle(.secondary)
    }

    @ViewBuilder private var details: some View {
        if let name = wifi.name {
            DetailRow(label: "Network", value: name)
        } else if location.isGranted {
            DetailRow(label: "Network", value: "Name unavailable")
        } else {
            LabeledRow(label: "Network") {
                Button(location.status == .notDetermined ? "Show Name…" : "Allow in Settings…") {
                    location.request()
                }
                .controlSize(.small)
                .help("macOS needs Location permission to reveal the Wi-Fi name. Bytebrook never reads your location.")
            }
        }
        DetailRow(label: "Signal", value: "\(wifi.signalQuality) (\(wifi.signal) dBm)")
        DetailRow(label: "Noise", value: wifi.noise == 0 ? nil : "\(wifi.noise) dBm")
        DetailRow(label: "Link rate", value: wifi.linkRate > 0 ? "\(Int(wifi.linkRate)) Mbps" : nil)
        DetailRow(label: "Band", value: wifi.band)
        DetailRow(label: "Channel", value: wifi.channel)
        DetailRow(label: "Standard", value: wifi.standard)
        DetailRow(label: "Security", value: wifi.security)
    }
}

struct NetworkSection: View {
    let connection: ConnectionModel

    var body: some View {
        let network = connection.network
        VStack(alignment: .leading, spacing: 5) {
            SectionTitle(title: "Network")
            if let interface = network.interface {
                DetailRow(
                    label: "Connected via",
                    value: network.interfaceName.map { "\($0) (\(interface))" } ?? interface
                )
                DetailRow(label: "IP address", value: network.ipv4)
                DetailRow(label: "IPv6 address", value: network.ipv6)
                DetailRow(label: "Router", value: network.router)
                DetailRow(
                    label: "DNS",
                    value: network.dnsServers.isEmpty ? nil : network.dnsServers.joined(separator: "\n")
                )
                publicIP
            } else {
                Text("No network connection.").font(.callout).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private var publicIP: some View {
        switch connection.publicIP {
        case .address(let address):
            DetailRow(label: "Public IP", value: address)
        case .loading:
            LabeledRow(label: "Public IP") { ProgressView().controlSize(.small) }
        case .hidden, .failed:
            LabeledRow(label: "Public IP") {
                Button(connection.publicIP == .failed ? "Lookup Failed. Try Again" : "Look Up") {
                    Task { await connection.lookUpPublicIP() }
                }
                .controlSize(.small)
                .help("Asks api.ipify.org, which will see your IP address.")
            }
        }
    }
}
