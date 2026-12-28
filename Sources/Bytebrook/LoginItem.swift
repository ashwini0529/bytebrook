import Foundation
import Observation
import os
import ServiceManagement

/// Controls whether Bytebrook opens at login.
@MainActor
@Observable
final class LoginItem {
    private static let didSetUpKey = "didSetUpLoginItem"

    private(set) var status = SMAppService.mainApp.status
    @ObservationIgnored private let logger = Logger(subsystem: "Bytebrook", category: "login")

    var isEnabled: Bool { status == .enabled }
    /// The user switched Bytebrook off in System Settings, and only they can switch it back on.
    var needsApproval: Bool { status == .requiresApproval }

    /// Turns the login item on once, and respects the user's choice from then on.
    /// Waits until the app is installed, so a copy in a build folder is never registered.
    func enableOnFirstLaunch() {
        guard isInstalled, !UserDefaults.standard.bool(forKey: Self.didSetUpKey) else { return }
        setEnabled(true)
        // If this failed, try again at the next launch.
        UserDefaults.standard.set(isEnabled || needsApproval, forKey: Self.didSetUpKey)
    }

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            logger.error("Could not change the login item: \(error)")
        }
        refresh()
        if enabled, needsApproval {
            SMAppService.openSystemSettingsLoginItems()
        }
    }

    /// The user can also change this in System Settings.
    func refresh() {
        status = SMAppService.mainApp.status
    }

    private var isInstalled: Bool {
        let folder = Bundle.main.bundleURL.deletingLastPathComponent().standardizedFileURL.path
        return FileManager.default.urls(for: .applicationDirectory, in: [.localDomainMask, .userDomainMask])
            .contains { $0.standardizedFileURL.path == folder }
    }
}
