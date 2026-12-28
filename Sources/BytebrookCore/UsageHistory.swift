import Foundation

public struct DailyUsage: Equatable, Identifiable, Sendable {
    public let date: Date
    public let bytes: ByteCount
    public var id: Date { date }
}

/// Bytes used per local calendar day.
public struct UsageHistory: Codable, Equatable, Sendable {
    /// Keyed by local date, such as `2026-03-01`. Storing the date rather than a
    /// timestamp keeps past days fixed when the user changes time zone.
    public private(set) var days: [String: ByteCount] = [:]

    public init() {}

    public mutating func add(_ bytes: ByteCount, on date: Date, calendar: Calendar) {
        days[Self.key(for: date, calendar: calendar), default: .zero] += bytes
    }

    /// The last `count` days, oldest first, with zero for days without data.
    public func daily(last count: Int, endingOn date: Date, calendar: Calendar) -> [DailyUsage] {
        let today = calendar.startOfDay(for: date)
        return (0..<count).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return DailyUsage(date: day, bytes: days[Self.key(for: day, calendar: calendar)] ?? .zero)
        }
    }

    public func total(last count: Int, endingOn date: Date, calendar: Calendar) -> ByteCount {
        daily(last: count, endingOn: date, calendar: calendar).reduce(.zero) { $0 + $1.bytes }
    }

    /// Always Gregorian, so the file does not depend on the user's calendar setting.
    private static func key(for date: Date, calendar: Calendar) -> String {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let parts = gregorian.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}
