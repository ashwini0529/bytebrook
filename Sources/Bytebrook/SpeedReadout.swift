import AppKit
import BytebrookCore

/// The two-line menu bar text: download above upload, one column per unit.
struct SpeedReadout: Equatable {
    private let download: [String]
    private let upload: [String]

    init(traffic: TrafficDelta?, units: [SpeedUnit]) {
        func columns(_ rate: Double?) -> [String] {
            units.map { unit in
                rate.map { SpeedFormatter.string(bytesPerSecond: $0, unit: unit) } ?? "–"
            }
        }
        download = columns(traffic?.receivedPerSecond)
        upload = columns(traffic?.sentPerSecond)
    }

    var accessibilityLabel: String {
        "Download \(download.joined(separator: ", ")). Upload \(upload.joined(separator: ", "))."
    }

    /// A template image, so macOS tints it to suit the menu bar. A status item's own
    /// title cannot show two compact lines.
    @MainActor
    func image() -> NSImage {
        let size = NSSize(
            width: Self.arrowWidth + CGFloat(download.count) * (Self.columnWidth + Self.gap) - Self.gap,
            height: Self.lineHeight * 2
        )
        // `@Sendable` because AppKit may draw the image on any thread.
        let image = NSImage(size: size, flipped: false) { @Sendable [self] _ in
            Self.draw("↓", values: download, atY: Self.lineHeight)
            Self.draw("↑", values: upload, atY: 0)
            return true
        }
        image.isTemplate = true
        return image
    }

    private static let lineHeight: CGFloat = 11
    private static let arrowWidth: CGFloat = 10
    private static let gap: CGFloat = 5

    /// Wide enough for any value, so neighbouring menu bar items never shift.
    private static let columnWidth: CGFloat = ["MB/s", "GB/s", "Mbps", "Gbps", "Kbps", "KB/s"]
        .flatMap { ["99.9 \($0)", "999 \($0)"] }
        .map { ceil(attributed($0).size().width) }
        .max() ?? 0

    private static func draw(_ arrow: String, values: [String], atY y: CGFloat) {
        attributed(arrow).draw(at: NSPoint(x: 0, y: y))
        var rightEdge = arrowWidth + columnWidth
        for value in values {
            let text = attributed(value)
            text.draw(at: NSPoint(x: rightEdge - text.size().width, y: y))
            rightEdge += columnWidth + gap
        }
    }

    private static func attributed(_ string: String) -> NSAttributedString {
        NSAttributedString(string: string, attributes: [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 9, weight: .medium),
            .foregroundColor: NSColor.black,
        ])
    }
}
