import Foundation
import BytebrookCore
import Observation
import os

/// Samples interface counters once a second and records usage.
@MainActor
@Observable
final class TrafficMonitor {
    struct Sample: Identifiable {
        let id: Int
        let instant: ContinuousClock.Instant
        let receivedPerSecond: Double
        let sentPerSecond: Double
    }

    static let graphSeconds = 60
    private static let saveInterval: Duration = .seconds(60)

    /// The latest speed, or `nil` before the second sample or if counters cannot be read.
    private(set) var current: TrafficDelta?
    private(set) var samples: [Sample] = []
    private(set) var history = UsageHistory()
    private(set) var historyError: String?

    @ObservationIgnored var onSample: (() -> Void)?

    @ObservationIgnored private let source = SystemCounterSource()
    @ObservationIgnored private let store = UsageStore.standard
    @ObservationIgnored private var calculator = RateCalculator()
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var nextSampleID = 0
    @ObservationIgnored private var lastSave = ContinuousClock.now
    @ObservationIgnored private var hasUnsavedUsage = false
    @ObservationIgnored private var canSave = false
    @ObservationIgnored private let logger = Logger(subsystem: "Bytebrook", category: "traffic")

    func start() {
        guard timer == nil else { return }
        loadHistory()
        sample()
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.sample() }
        }
        timer.tolerance = 0.1
        // Common modes keep the readout live while a menu is open.
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func saveHistory() {
        lastSave = .now
        guard canSave, hasUnsavedUsage else { return }
        do {
            try store.save(history)
            hasUnsavedUsage = false
            historyError = nil
        } catch {
            logger.error("Could not save usage history: \(error)")
            historyError = "Usage history can’t be saved."
        }
    }

    private func loadHistory() {
        do {
            history = try store.load()
            canSave = true
        } catch {
            // Saving now would replace a file that may only be temporarily unreadable.
            logger.error("Could not read usage history: \(error)")
            historyError = "Usage history can’t be read, so new usage isn’t being saved."
        }
    }

    private func sample() {
        let now = ContinuousClock.now
        do {
            current = calculator.update(counters: try source.read(), at: now)
        } catch {
            logger.error("Could not read interface counters: \(error)")
            current = nil
        }
        if let current {
            samples.append(Sample(
                id: nextSampleID,
                instant: now,
                receivedPerSecond: current.receivedPerSecond,
                sentPerSecond: current.sentPerSecond
            ))
            nextSampleID += 1

            if current.bytes != .zero {
                history.add(current.bytes, on: .now, calendar: .current)
                hasUnsavedUsage = true
            }
        }
        // By time rather than count, so samples from before a sleep are dropped.
        samples.removeAll { now - $0.instant > .seconds(Self.graphSeconds) }
        if now - lastSave >= Self.saveInterval {
            saveHistory()
        }
        onSample?()
    }
}
