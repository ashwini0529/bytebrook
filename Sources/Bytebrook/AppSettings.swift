import Foundation
import BytebrookCore
import Observation

enum MenuBarUnits: String, CaseIterable, Identifiable {
    case both, bytes, bits

    var id: Self { self }

    var title: String {
        switch self {
        case .both: "MB/s and Mbps"
        case .bytes: "MB/s only"
        case .bits: "Mbps only"
        }
    }

    var speedUnits: [SpeedUnit] {
        switch self {
        case .both: [.bytes, .bits]
        case .bytes: [.bytes]
        case .bits: [.bits]
        }
    }
}

@MainActor
@Observable
final class AppSettings {
    private static let menuBarUnitsKey = "menuBarUnits"

    var menuBarUnits: MenuBarUnits {
        didSet {
            UserDefaults.standard.set(menuBarUnits.rawValue, forKey: Self.menuBarUnitsKey)
            onChange?()
        }
    }

    @ObservationIgnored var onChange: (() -> Void)?

    init() {
        menuBarUnits = UserDefaults.standard.string(forKey: Self.menuBarUnitsKey)
            .flatMap(MenuBarUnits.init) ?? .both
    }
}
