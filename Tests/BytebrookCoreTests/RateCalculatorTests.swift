import Testing
@testable import BytebrookCore

struct RateCalculatorTests {
    private let start = ContinuousClock.now

    @Test func firstSampleOnlySetsTheBaseline() {
        var calculator = RateCalculator()
        let sample = calculator.update(counters: ["en0": .init(received: 5_000, sent: 500)], at: start)
        #expect(sample == nil)
    }

    @Test func dividesTheChangeByElapsedTime() throws {
        var calculator = RateCalculator()
        _ = calculator.update(counters: ["en0": .init(received: 1_000, sent: 100)], at: start)
        let deltaSample = calculator.update(
            counters: ["en0": .init(received: 5_000, sent: 300)],
            at: start.advanced(by: .seconds(2))
        )
        let delta = try #require(deltaSample)
        #expect(delta.bytes == ByteCount(received: 4_000, sent: 200))
        #expect(delta.receivedPerSecond == 2_000)
        #expect(delta.sentPerSecond == 100)
    }

    @Test func addsInterfacesTogether() throws {
        var calculator = RateCalculator()
        _ = calculator.update(counters: ["en0": .zero, "en1": .zero], at: start)
        let deltaSample = calculator.update(
            counters: ["en0": .init(received: 10, sent: 1), "en1": .init(received: 20, sent: 2)],
            at: start.advanced(by: .seconds(1))
        )
        let delta = try #require(deltaSample)
        #expect(delta.bytes == ByteCount(received: 30, sent: 3))
    }

    @Test func counterResetIsNotTraffic() throws {
        var calculator = RateCalculator()
        _ = calculator.update(counters: ["en0": .init(received: 9_000, sent: 9_000)], at: start)
        let resetSample = calculator.update(
            counters: ["en0": .init(received: 100, sent: 100)],
            at: start.advanced(by: .seconds(1))
        )
        let reset = try #require(resetSample)
        #expect(reset.bytes == .zero)
        let nextSample = calculator.update(
            counters: ["en0": .init(received: 150, sent: 110)],
            at: start.advanced(by: .seconds(2))
        )
        let next = try #require(nextSample)
        #expect(next.bytes == ByteCount(received: 50, sent: 10))
    }

    @Test func newInterfaceStartsFromItsCurrentCounter() throws {
        var calculator = RateCalculator()
        _ = calculator.update(counters: ["en0": .zero], at: start)
        let deltaSample = calculator.update(
            counters: ["en0": .zero, "en7": .init(received: 8_000_000_000, sent: 1)],
            at: start.advanced(by: .seconds(1))
        )
        let delta = try #require(deltaSample)
        #expect(delta.bytes == .zero)
    }

    @Test func averagesOverALongGap() throws {
        var calculator = RateCalculator()
        _ = calculator.update(counters: ["en0": .zero], at: start)
        let deltaSample = calculator.update(
            counters: ["en0": .init(received: 3_600_000, sent: 0)],
            at: start.advanced(by: .seconds(3_600))
        )
        let delta = try #require(deltaSample)
        #expect(delta.receivedPerSecond == 1_000)
    }

    @Test func ignoresSamplesWithoutElapsedTime() {
        var calculator = RateCalculator()
        _ = calculator.update(counters: ["en0": .zero], at: start)
        let sample = calculator.update(counters: ["en0": .init(received: 10, sent: 0)], at: start)
        #expect(sample == nil)
    }
}
