import Foundation
import Testing
@testable import BytebrookCore

struct FormattersTests {
    private let us = Locale(identifier: "en_US")

    @Test(arguments: [
        (0.0, "0 KB/s", "0 Kbps"),
        (499, "0 KB/s", "4 Kbps"),
        (56_000, "56 KB/s", "448 Kbps"),
        (125_000, "125 KB/s", "1.0 Mbps"),
        (12_400_000, "12.4 MB/s", "99.2 Mbps"),
        (125_000_000, "125 MB/s", "1.0 Gbps"),
    ])
    func formatsBothUnits(rate: Double, bytes: String, bits: String) {
        #expect(SpeedFormatter.string(bytesPerSecond: rate, unit: .bytes, locale: us) == bytes)
        #expect(SpeedFormatter.string(bytesPerSecond: rate, unit: .bits, locale: us) == bits)
    }

    @Test(arguments: [
        (999_400.0, "999 KB/s"),
        (999_600, "1.0 MB/s"),
        (99_940_000, "99.9 MB/s"),
        (99_960_000, "100 MB/s"),
        (999_600_000, "1.0 GB/s"),
    ])
    func rollsOverWithoutShowingAThousand(rate: Double, expected: String) {
        #expect(SpeedFormatter.string(bytesPerSecond: rate, unit: .bytes, locale: us) == expected)
    }

    @Test func toleratesInvalidRates() {
        #expect(SpeedFormatter.string(bytesPerSecond: -5, unit: .bytes, locale: us) == "0 KB/s")
        #expect(SpeedFormatter.string(bytesPerSecond: .nan, unit: .bytes, locale: us) == "0 KB/s")
        #expect(SpeedFormatter.string(bytesPerSecond: .infinity, unit: .bits, locale: us) == "0 Kbps")
    }

    @Test func usesTheLocalesDecimalSeparator() {
        let german = Locale(identifier: "de_DE")
        #expect(SpeedFormatter.string(bytesPerSecond: 1_500_000, unit: .bytes, locale: german) == "1,5 MB/s")
    }

    @Test func formatsDataSizes() {
        #expect(DataSizeFormatter.string(bytes: 0, locale: us) == "0 KB")
        #expect(DataSizeFormatter.string(bytes: 1_530_000_000, locale: us) == "1.5 GB")
        #expect(DataSizeFormatter.string(bytes: 2_000_000_000_000, locale: us) == "2.0 TB")
    }
}
