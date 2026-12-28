import Charts
import BytebrookCore
import SwiftUI

struct UsageSection: View {
    let traffic: TrafficMonitor
    @State private var hoveredDay: Date?

    var body: some View {
        let days = traffic.history.daily(last: 30, endingOn: .now, calendar: .current)

        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: "Data used")
            Grid(alignment: .trailing, horizontalSpacing: 16, verticalSpacing: 4) {
                GridRow {
                    Text("Period").gridColumnAlignment(.leading).hidden()
                    legend("Download", color: .download)
                    legend("Upload", color: .upload)
                    Text("Total").foregroundStyle(.secondary)
                }
                row("Today", days.suffix(1))
                row("Last 7 days", days.suffix(7))
                row("Last 30 days", days[...])
            }
            .font(.callout)
            .monospacedDigit()

            chart(days)
            Text(caption(days))
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(.secondary)
            if let error = traffic.historyError {
                Label(error, systemImage: "exclamationmark.triangle")
                    .font(.caption)
            }
        }
    }

    private func legend(_ title: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(title).foregroundStyle(.secondary)
        }
    }

    private func row(_ title: String, _ days: ArraySlice<DailyUsage>) -> some View {
        let total = days.reduce(ByteCount.zero) { $0 + $1.bytes }
        return GridRow {
            Text(title).frame(maxWidth: .infinity, alignment: .leading)
            Text(DataSizeFormatter.string(bytes: total.received))
            Text(DataSizeFormatter.string(bytes: total.sent))
            Text(DataSizeFormatter.string(bytes: total.total)).fontWeight(.semibold)
        }
    }

    private func chart(_ days: [DailyUsage]) -> some View {
        Chart(days) { day in
            BarMark(x: .value("Day", day.date, unit: .day), y: .value("Bytes", day.bytes.received))
                .foregroundStyle(Color.download)
                .opacity(opacity(of: day))
            BarMark(x: .value("Day", day.date, unit: .day), y: .value("Bytes", day.bytes.sent))
                .foregroundStyle(Color.upload)
                .opacity(opacity(of: day))
        }
        .chartXAxis {
            // Weekly labels, leaving out the last days, where a label would not fit.
            AxisMarks(values: stride(from: 0, to: days.count - 4, by: 7).map { days[$0].date }) { _ in
                AxisValueLabel(format: .dateTime.day().month(.abbreviated))
            }
        }
        .chartYAxis {
            AxisMarks(values: .automatic(desiredCount: 3)) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let bytes = value.as(Double.self) {
                        Text(DataSizeFormatter.string(bytes: UInt64(max(0, bytes))))
                    }
                }
            }
        }
        // Keeps the axis sensible before there is any data.
        .chartYScale(domain: 0...max(days.map { Double($0.bytes.total) }.max() ?? 0, 1_000_000))
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Rectangle().fill(.clear).contentShape(Rectangle())
                    .onContinuousHover { phase in
                        guard case .active(let point) = phase, let frame = proxy.plotFrame else {
                            hoveredDay = nil
                            return
                        }
                        let date = proxy.value(atX: point.x - geometry[frame].minX, as: Date.self)
                        hoveredDay = date.map(Calendar.current.startOfDay)
                    }
            }
        }
        .frame(height: 80)
        .accessibilityLabel("Data used per day over the last 30 days")
    }

    private func opacity(of day: DailyUsage) -> Double {
        hoveredDay == nil || hoveredDay == day.date ? 1 : 0.4
    }

    private func caption(_ days: [DailyUsage]) -> String {
        guard let day = days.first(where: { $0.date == hoveredDay }) else {
            return "Point at a day for details. Includes local network traffic."
        }
        let date = day.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        let received = DataSizeFormatter.string(bytes: day.bytes.received)
        let sent = DataSizeFormatter.string(bytes: day.bytes.sent)
        return "\(date): \(received) down, \(sent) up"
    }
}
