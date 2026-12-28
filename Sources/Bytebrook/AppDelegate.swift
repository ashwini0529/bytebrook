import AppKit
import BytebrookCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var model: AppModel?
    private var statusItem: StatusItemController?
    private var terminationSignal: (any DispatchSourceSignal)?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Two copies would overwrite each other's usage history.
        guard !isAnotherCopyRunning else {
            NSApp.terminate(nil)
            return
        }
        let model = AppModel()
        self.model = model
        statusItem = StatusItemController(model: model)
        model.traffic.start()
        model.loginItem.enableOnFirstLaunch()

        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(willSleep),
            name: NSWorkspace.willSleepNotification,
            object: nil
        )
        quitCleanlyOnTerminationSignal()
    }

    func applicationWillTerminate(_ notification: Notification) {
        model?.traffic.saveHistory()
    }

    @objc private func willSleep() {
        model?.traffic.saveHistory()
    }

    /// By default SIGTERM, as sent by `pkill`, ends the process without saving.
    private func quitCleanlyOnTerminationSignal() {
        signal(SIGTERM, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
        source.setEventHandler { MainActor.assumeIsolated { NSApp.terminate(nil) } }
        source.resume()
        terminationSignal = source
    }

    private var isAnotherCopyRunning: Bool {
        guard let identifier = Bundle.main.bundleIdentifier else { return false }
        return NSRunningApplication.runningApplications(withBundleIdentifier: identifier)
            .contains { $0 != .current && !$0.isTerminated }
    }
}

/// The app's long-lived state, shared by the menu bar item and the popover.
@MainActor
final class AppModel {
    let settings = AppSettings()
    let traffic = TrafficMonitor()
    let connection = ConnectionModel()
    let location = LocationPermission()
    let loginItem = LoginItem()
}
