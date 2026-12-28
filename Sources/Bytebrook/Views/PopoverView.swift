import BytebrookCore
import SwiftUI

struct PopoverView: View {
    let model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Side by side, because one column is taller than a small MacBook's screen.
            HStack(alignment: .top, spacing: 20) {
                VStack(alignment: .leading, spacing: 16) {
                    LiveTrafficView(traffic: model.traffic, units: model.settings.menuBarUnits)
                    UsageSection(traffic: model.traffic)
                }
                .frame(width: 320)
                Divider()
                VStack(alignment: .leading, spacing: 16) {
                    WiFiSection(wifi: model.connection.wifi, location: model.location)
                    NetworkSection(connection: model.connection)
                }
                .frame(width: 280)
            }
            .fixedSize(horizontal: false, vertical: true)
            Divider()
            FooterView(settings: model.settings, loginItem: model.loginItem)
        }
        .padding(16)
        .task { await model.connection.keepRefreshing() }
        .onAppear { model.loginItem.refresh() }
    }
}

struct SectionTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.headline)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A label on the left and its content on the right. `LabeledContent` only
/// aligns this way inside a `Form`.
struct LabeledRow<Content: View>: View {
    let label: String
    @ViewBuilder let content: Content

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).foregroundStyle(.secondary)
            Spacer(minLength: 12)
            content
        }
        .font(.callout)
        .accessibilityElement(children: .contain)
    }
}

/// A row with a value the user can select and copy. Hidden when there is no value.
struct DetailRow: View {
    let label: String
    let value: String?

    var body: some View {
        if let value {
            LabeledRow(label: label) {
                Text(value)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .textSelection(.enabled)
            }
        }
    }
}
