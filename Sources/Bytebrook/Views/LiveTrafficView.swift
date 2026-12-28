import Charts
import BytebrookCore
import SwiftUI

struct LiveTrafficView: View {
    let traffic: TrafficMonitor
    let units: MenuBarUnits

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                SpeedTile(title: "Download", symbol: "arrow.down", color: .download,
                          rate: traffic.current?.receivedPerSecond)
                SpeedTile(title: "Upload", symbol: "arrow.up", color: .upload,
                          rate: traffic.current?.sentPerSecond)
            }
            chart
        }
    }

    private var chart: some View {
        let samples = traffic.samples
        let newest = samples.last?.instant ?? .now
        let peak = samples.map { max($0.receivedPerSecond, $0.sentPerSecond) }.max() ?? 0

        return Chart {
            ForEach(samples) { sample in
                LineMark(
                    x: .value("Seconds", (sample.instant - newest) / .seconds(1)),
                    y: .value("Speed", sample.receivedPerSecond),
                    series: .value("Direction", "Download")
                )
                .foregroundStyle(Color.download)
            }
            ForEach(samples) { sample in
                LineMark(
                    x: .value("Seconds", (sample.instant - newest) / .seconds(1)),
                    y: .value("Speed", sample.sentPerSecond),
                    series: .value("Direction", "Upload")
                )
                .foregroundStyle(Color.upload)
            }
        }
        .chartXScale(domain: -Double(TrafficMonitor.graphSeconds)...0)
        // A floor stops idle background chatter from filling the graph.
        .chartYScale(domain: 0...max(peak, 10_000))
        .chartXAxis {
            AxisMarks(values: [-60, -30, 0]) { value in
                AxisValueLabel(anchor: value.index == 0 ? .topLeading : value.index == 2 ? .topTrailing : .top) {
                    Text(["1 min ago", "30 s", "Now"][value.index])
                }
            }
        }
        .chartYAxis {
            AxisMarks(values: .automatic(desiredCount: 3)) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let rate = value.as(Double.self) {
                        Text(SpeedFormatter.string(bytesPerSecond: rate, unit: units.speedUnits[0]))
                    }
                }
            }
        }
        .frame(height: 90)
        .accessibilityLabel("Speed over the last minute")
        .accessibilityValue("Peak \(SpeedFormatter.string(bytesPerSecond: peak, unit: .bytes))")
    }
}

private struct SpeedTile: View {
    let title: String
    let symbol: String
    let color: Color
    let rate: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label {
                Text(title).foregroundStyle(.secondary)
            } icon: {
                Image(systemName: symbol).foregroundStyle(color).fontWeight(.bold)
            }
            .font(.callout)
            Text(text(.bytes)).font(.title2.weight(.semibold))
            Text(text(.bits)).font(.callout).foregroundStyle(.secondary)
        }
        .monospacedDigit()
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func text(_ unit: SpeedUnit) -> String {
        rate.map { SpeedFormatter.string(bytesPerSecond: $0, unit: unit) } ?? "–"
    }
}
