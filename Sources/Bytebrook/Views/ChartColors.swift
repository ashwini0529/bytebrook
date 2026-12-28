import AppKit
import SwiftUI

/// Blue and orange stay distinct with common forms of color blindness.
/// Each has a separate step for light and dark backgrounds.
extension Color {
    static let download = adaptive(light: 0x257DE0, dark: 0x338CED)
    static let upload = adaptive(light: 0xF47230, dark: 0xE76624)

    private static func adaptive(light: Int, dark: Int) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let hex = isDark ? dark : light
            return NSColor(
                srgbRed: CGFloat(hex >> 16 & 0xFF) / 255,
                green: CGFloat(hex >> 8 & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}
