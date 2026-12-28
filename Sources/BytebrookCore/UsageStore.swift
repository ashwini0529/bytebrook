import Foundation

/// Saves usage history as a JSON file.
public struct UsageStore: Sendable {
    public let fileURL: URL
    private let directory: URL

    public init(directory: URL) {
        self.directory = directory
        fileURL = directory.appending(path: "usage.json", directoryHint: .notDirectory)
    }

    /// `~/Library/Application Support/Bytebrook`
    public static var standard: UsageStore {
        UsageStore(directory: .applicationSupportDirectory.appending(path: "Bytebrook"))
    }

    /// Returns empty history if there is no file yet. A file that is not valid history
    /// is renamed rather than overwritten. Throws if the file exists but cannot be read,
    /// in which case the caller must not save over it.
    public func load() throws -> UsageHistory {
        let data: Data
        do {
            data = try Data(contentsOf: fileURL)
        } catch CocoaError.fileReadNoSuchFile {
            return UsageHistory()
        }
        do {
            return try JSONDecoder().decode(UsageHistory.self, from: data)
        } catch {
            let backup = directory.appending(path: "usage-corrupt-\(UUID().uuidString).json")
            try FileManager.default.moveItem(at: fileURL, to: backup)
            return UsageHistory()
        }
    }

    public func save(_ history: UsageHistory) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(history).write(to: fileURL, options: .atomic)
    }
}
