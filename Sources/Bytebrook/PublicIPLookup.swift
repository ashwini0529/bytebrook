import Foundation
import Network

/// Asks ipify.org for this Mac's public address. This is Bytebrook's only outside
/// request, and it is made only when the user asks for it.
enum PublicIPLookup {
    struct InvalidResponse: Error {}

    private static let endpoint = URL(string: "https://api.ipify.org")!

    static func fetch() async throws -> String {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 10
        let session = URLSession(configuration: configuration)
        defer { session.finishTasksAndInvalidate() }

        let (data, response) = try await session.data(from: endpoint)
        let address = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
        guard (response as? HTTPURLResponse)?.statusCode == 200,
              IPv4Address(address) != nil || IPv6Address(address) != nil else {
            throw InvalidResponse()
        }
        return address
    }
}
