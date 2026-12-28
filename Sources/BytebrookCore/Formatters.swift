import Foundation

/// The two conventions for network speed. 1 byte is 8 bits, so 1 MB/s is 8 Mbps.
public enum SpeedUnit: Sendable {
    /// KB/s, MB/s, GB/s: what browsers and file copies show.
    case bytes
    /// Kbps, Mbps, Gbps: what internet providers advertise.
    case bits
}

public enum SpeedFormatter {
    public static func string(
        bytesPerSecond: Double,
        unit: SpeedUnit,
        locale: Locale = .autoupdatingCurrent
    ) -> String {
        let rate = bytesPerSecond.isFinite ? max(0, bytesPerSecond) : 0
        switch unit {
        case .bytes:
            return scaled(rate, units: ["KB/s", "MB/s", "GB/s"], locale: locale)
        case .bits:
            return scaled(rate * 8, units: ["Kbps", "Mbps", "Gbps"], locale: locale)
        }
    }
}

public enum DataSizeFormatter {
    public static func string(bytes: UInt64, locale: Locale = .autoupdatingCurrent) -> String {
        scaled(Double(bytes), units: ["KB", "MB", "GB", "TB"], locale: locale)
    }
}

/// Scales by thousands, starting at kilo, and keeps the number to four characters
/// so the menu bar item stays narrow.
private func scaled(_ value: Double, units: [String], locale: Locale) -> String {
    var value = value / 1_000
    var index = 0
    // 999.5 would round to "1000", so move to the next unit before that.
    while value >= 999.5, index < units.count - 1 {
        value /= 1_000
        index += 1
    }
    let fractionDigits = index == 0 || value >= 99.95 ? 0 : 1
    let number = value.formatted(
        .number.precision(.fractionLength(fractionDigits)).grouping(.never).locale(locale)
    )
    return "\(number) \(units[index])"
}
