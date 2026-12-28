import AppKit
import BytebrookCore
import SwiftUI

/// Owns the menu bar item and the popover it opens.
@MainActor
final class StatusItemController: NSObject, NSPopoverDelegate {
    private let model: AppModel
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let popover = NSPopover()
    private var shownReadout: SpeedReadout?

    init(model: AppModel) {
        self.model = model
        super.init()

        statusItem.autosaveName = "Bytebrook"
        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePopover)
        popover.behavior = .transient
        popover.delegate = self

        model.traffic.onSample = { [weak self] in self?.updateReadout() }
        model.settings.onChange = { [weak self] in self?.updateReadout() }
        updateReadout()
    }

    private func updateReadout() {
        let readout = SpeedReadout(
            traffic: model.traffic.current,
            units: model.settings.menuBarUnits.speedUnits
        )
        guard readout != shownReadout, let button = statusItem.button else { return }
        shownReadout = readout
        button.image = readout.image()
        button.setAccessibilityLabel(readout.accessibilityLabel)
    }

    @objc private func togglePopover() {
        if popover.isShown {
            popover.performClose(nil)
            return
        }
        guard let button = statusItem.button else { return }
        let controller = NSHostingController(rootView: PopoverView(model: model))
        controller.sizingOptions = .preferredContentSize
        popover.contentViewController = controller
        // Without activation, a menu bar app's popover has no keyboard focus.
        NSApp.activate()
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }

    func popoverDidClose(_ notification: Notification) {
        // Drop the view so nothing is laid out once a second while hidden.
        popover.contentViewController = nil
    }
}
