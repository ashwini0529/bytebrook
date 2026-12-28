import CoreWLAN

/// A snapshot of the current Wi-Fi connection.
struct WiFiInfo: Equatable, Sendable {
    enum State: Equatable, Sendable {
        case unavailable, off, disconnected, connected
    }

    var state = State.unavailable
    /// `nil` without Location permission.
    var name: String?
    var signal = 0
    var noise = 0
    var channel: String?
    var band: String?
    var standard: String?
    var security: String?
    var linkRate = 0.0

    var signalQuality: String {
        switch signal {
        case (-55)...: "Excellent"
        case (-67)...: "Good"
        case (-75)...: "Fair"
        default: "Weak"
        }
    }

    /// Talks to the Wi-Fi service, so call it off the main thread.
    static func read() -> WiFiInfo {
        var info = WiFiInfo()
        guard let interface = CWWiFiClient.shared().interface() else { return info }
        guard interface.powerOn() else {
            info.state = .off
            return info
        }
        info.signal = interface.rssiValue()
        // The name can be hidden, but a connected interface always has a signal and channel.
        guard info.signal != 0, let channel = interface.wlanChannel() else {
            info.state = .disconnected
            return info
        }
        info.state = .connected
        info.name = interface.ssid()
        info.noise = interface.noiseMeasurement()
        info.channel = describe(channel)
        info.band = describe(channel.channelBand)
        info.standard = describe(interface.activePHYMode())
        info.security = describe(interface.security())
        info.linkRate = interface.transmitRate()
        return info
    }

    private static func describe(_ channel: CWChannel) -> String {
        let width: String? = switch channel.channelWidth {
        case .width20MHz: "20 MHz"
        case .width40MHz: "40 MHz"
        case .width80MHz: "80 MHz"
        case .width160MHz: "160 MHz"
        default: nil
        }
        return [String(channel.channelNumber), width].compactMap(\.self).joined(separator: ", ")
    }

    private static func describe(_ band: CWChannelBand) -> String? {
        switch band {
        case .band2GHz: "2.4 GHz"
        case .band5GHz: "5 GHz"
        case .band6GHz: "6 GHz"
        default: nil
        }
    }

    private static func describe(_ mode: CWPHYMode) -> String? {
        // Raw values, because the Wi-Fi 7 case is missing from older SDKs.
        switch mode.rawValue {
        case 1: "802.11a"
        case 2: "802.11b"
        case 3: "802.11g"
        case 4: "Wi-Fi 4 (802.11n)"
        case 5: "Wi-Fi 5 (802.11ac)"
        case 6: "Wi-Fi 6 (802.11ax)"
        case 7: "Wi-Fi 7 (802.11be)"
        default: nil
        }
    }

    private static func describe(_ security: CWSecurity) -> String? {
        switch security {
        case .none: "None (open network)"
        case .WEP, .dynamicWEP: "WEP (insecure)"
        case .wpaPersonal: "WPA Personal"
        case .wpaPersonalMixed: "WPA/WPA2 Personal"
        case .wpa2Personal, .personal: "WPA2 Personal"
        case .wpaEnterprise: "WPA Enterprise"
        case .wpaEnterpriseMixed: "WPA/WPA2 Enterprise"
        case .wpa2Enterprise, .enterprise: "WPA2 Enterprise"
        case .wpa3Personal: "WPA3 Personal"
        case .wpa3Enterprise: "WPA3 Enterprise"
        case .wpa3Transition: "WPA2/WPA3 Personal"
        case .OWE, .oweTransition: "Enhanced Open"
        default: nil
        }
    }
}
