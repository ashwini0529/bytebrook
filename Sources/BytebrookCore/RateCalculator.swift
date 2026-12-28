/// Traffic between two samples.
public struct TrafficDelta: Equatable, Sendable {
    public let bytes: ByteCount
    public let seconds: Double

    public var receivedPerSecond: Double { Double(bytes.received) / seconds }
    public var sentPerSecond: Double { Double(bytes.sent) / seconds }
}

/// Turns ever-increasing interface counters into traffic per interval.
///
/// Uses `ContinuousClock`, which keeps running during sleep, so traffic that
/// arrives around a sleep is averaged over the real gap instead of showing up as a spike.
public struct RateCalculator: Sendable {
    private var previous: (counters: [String: ByteCount], instant: ContinuousClock.Instant)?

    public init() {}

    /// Records a sample. Returns `nil` for the first one, or if no time has passed.
    public mutating func update(
        counters: [String: ByteCount],
        at instant: ContinuousClock.Instant
    ) -> TrafficDelta? {
        guard let previous else {
            self.previous = (counters, instant)
            return nil
        }
        let seconds = (instant - previous.instant) / .seconds(1)
        guard seconds > 0 else { return nil }

        var bytes = ByteCount.zero
        for (name, current) in counters {
            // An interface that just appeared has a counter from before we were watching.
            guard let last = previous.counters[name] else { continue }
            bytes += ByteCount(
                received: Self.increase(from: last.received, to: current.received),
                sent: Self.increase(from: last.sent, to: current.sent)
            )
        }
        self.previous = (counters, instant)
        return TrafficDelta(bytes: bytes, seconds: seconds)
    }

    /// A counter that went backwards was reset, so the change is unknown.
    private static func increase(from last: UInt64, to current: UInt64) -> UInt64 {
        current >= last ? current - last : 0
    }
}
