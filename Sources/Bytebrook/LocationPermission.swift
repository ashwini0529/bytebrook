import AppKit
import CoreLocation
import Observation

/// macOS treats the Wi-Fi name as location data, so reading it needs Location permission.
/// Bytebrook never asks for the location itself.
@MainActor
@Observable
final class LocationPermission: NSObject, CLLocationManagerDelegate {
    private(set) var status: CLAuthorizationStatus = .notDetermined
    @ObservationIgnored private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        status = manager.authorizationStatus
    }

    var isGranted: Bool { status == .authorizedAlways }

    func request() {
        if status == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else if let url = URL(
            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices"
        ) {
            NSWorkspace.shared.open(url)
        }
    }

    // Core Location calls back on the thread that created the manager, which is the main thread.
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        MainActor.assumeIsolated { self.status = status }
    }
}
