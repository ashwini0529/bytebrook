import Foundation
import Testing
@testable import BytebrookCore

struct SystemCounterSourceTests {
    @Test(arguments: [
        ("en0", true), ("en12", true),
        ("en", false), ("enx", false), ("lo0", false), ("utun4", false),
        ("awdl0", false), ("bridge0", false), ("ap1", false),
    ])
    func countsOnlyPhysicalInterfaces(name: String, expected: Bool) {
        #expect(SystemCounterSource.isPhysical(name) == expected)
    }

    /// Guards against the 32-bit wrap and rounding that other counter APIs apply.
    @Test func agreesWithNetstat() throws {
        let before = try SystemCounterSource().read()
        let reference = try netstatCounters()
        let after = try SystemCounterSource().read()

        for (name, counters) in before {
            let expected = try #require(reference[name], "netstat did not list \(name)")
            let last = try #require(after[name])
            #expect(counters.received <= expected.received && expected.received <= last.received)
            #expect(counters.sent <= expected.sent && expected.sent <= last.sent)
        }
    }

    private func netstatCounters() throws -> [String: ByteCount] {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(filePath: "/usr/sbin/netstat")
        process.arguments = ["-ibn"]
        process.standardOutput = pipe
        try process.run()
        let output = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        process.waitUntilExit()

        var result: [String: ByteCount] = [:]
        for line in output.split(separator: "\n") where line.contains("<Link#") {
            let fields = line.split(separator: " ")
            // Count from the end: the address column is empty for some interfaces.
            guard fields.count >= 9,
                  let received = UInt64(fields[fields.count - 5]),
                  let sent = UInt64(fields[fields.count - 2]) else { continue }
            let name = String(fields[0]).replacingOccurrences(of: "*", with: "")
            result[name] = ByteCount(received: received, sent: sent)
        }
        return result
    }
}
