import Foundation
import Testing
@testable import BytebrookCore

struct UsageHistoryTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Kolkata")!
        return calendar
    }()

    private func date(_ string: String) throws -> Date {
        try Date(string, strategy: .iso8601)
    }

    @Test func splitsUsageAtLocalMidnight() throws {
        var history = UsageHistory()
        // 23:59 and 00:01 in Kolkata, both on the same UTC day.
        history.add(.init(received: 10, sent: 1), on: try date("2026-03-01T18:29:00Z"), calendar: calendar)
        history.add(.init(received: 20, sent: 2), on: try date("2026-03-01T18:31:00Z"), calendar: calendar)
        let days = history.daily(last: 2, endingOn: try date("2026-03-01T18:31:00Z"), calendar: calendar)
        #expect(days.map(\.bytes) == [.init(received: 10, sent: 1), .init(received: 20, sent: 2)])
    }

    @Test func totalsOnlyTheRequestedDays() throws {
        var history = UsageHistory()
        let today = try date("2026-03-10T06:00:00Z")
        for offset in 0..<10 {
            let day = try #require(calendar.date(byAdding: .day, value: -offset, to: today))
            history.add(.init(received: 1, sent: 2), on: day, calendar: calendar)
        }
        #expect(history.total(last: 1, endingOn: today, calendar: calendar) == .init(received: 1, sent: 2))
        #expect(history.total(last: 7, endingOn: today, calendar: calendar) == .init(received: 7, sent: 14))
        #expect(history.total(last: 30, endingOn: today, calendar: calendar) == .init(received: 10, sent: 20))
    }

    @Test func fillsMissingDaysWithZero() throws {
        let days = UsageHistory().daily(last: 30, endingOn: try date("2026-03-10T06:00:00Z"), calendar: calendar)
        #expect(days.count == 30)
        #expect(Set(days.map(\.date)).count == 30)
        #expect(days.allSatisfy { $0.bytes == .zero })
    }

    @Test func dailySeriesSurvivesDaylightSaving() throws {
        var newYork = Calendar(identifier: .gregorian)
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        let days = UsageHistory().daily(last: 30, endingOn: try date("2026-03-20T04:30:00Z"), calendar: newYork)
        #expect(Set(days.map { newYork.startOfDay(for: $0.date) }).count == 30)
    }
}

struct UsageStoreTests {
    private let directory = FileManager.default.temporaryDirectory
        .appending(path: "BytebrookTests-\(UUID().uuidString)")

    @Test func missingFileIsEmptyHistory() throws {
        #expect(try UsageStore(directory: directory).load() == UsageHistory())
    }

    @Test func savesAndLoads() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = UsageStore(directory: directory)
        var history = UsageHistory()
        history.add(.init(received: 97_224_050_613, sent: 42), on: .now, calendar: .current)
        try store.save(history)
        #expect(try store.load() == history)
    }

    @Test func keepsACorruptFileAside() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = UsageStore(directory: directory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("{ not json".utf8).write(to: store.fileURL)

        #expect(try store.load() == UsageHistory())

        let files = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        let backup = try #require(files.first)
        #expect(files.count == 1)
        #expect(backup.hasPrefix("usage-corrupt-"))
        #expect(try String(contentsOf: directory.appending(path: backup), encoding: .utf8) == "{ not json")
    }

    @Test func unreadableFileThrowsInsteadOfLookingEmpty() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = UsageStore(directory: directory)
        // A directory in the file's place cannot be read as data.
        try FileManager.default.createDirectory(at: store.fileURL, withIntermediateDirectories: true)
        #expect(throws: (any Error).self) { try store.load() }
    }
}
