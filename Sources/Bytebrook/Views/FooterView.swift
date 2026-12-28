import SwiftUI

struct FooterView: View {
    @Bindable var settings: AppSettings
    let loginItem: LoginItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Picker("Menu bar shows", selection: $settings.menuBarUnits) {
                    ForEach(MenuBarUnits.allCases) { Text($0.title).tag($0) }
                }
                .fixedSize()
                Toggle("Open at login", isOn: Binding(
                    get: { loginItem.isEnabled },
                    set: { loginItem.setEnabled($0) }
                ))
                Spacer()
                Button("About") {
                    NSApp.activate()
                    NSApp.orderFrontStandardAboutPanel(nil)
                }
                Button("Quit") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
            }
            if loginItem.needsApproval {
                Text("Turn Bytebrook on in System Settings > General > Login Items.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .font(.callout)
        .controlSize(.small)
    }
}
