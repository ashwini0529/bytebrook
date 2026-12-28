/// A number of bytes in each direction: an interface counter, a change, or a total.
public struct ByteCount: Codable, Equatable, Sendable {
    public var received: UInt64
    public var sent: UInt64

    public static let zero = ByteCount(received: 0, sent: 0)

    public init(received: UInt64, sent: UInt64) {
        self.received = received
        self.sent = sent
    }

    public var total: UInt64 { received + sent }

    public static func + (lhs: ByteCount, rhs: ByteCount) -> ByteCount {
        ByteCount(received: lhs.received + rhs.received, sent: lhs.sent + rhs.sent)
    }

    public static func += (lhs: inout ByteCount, rhs: ByteCount) {
        lhs = lhs + rhs
    }
}
