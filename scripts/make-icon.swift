// Draws the app icon. Run: swift scripts/make-icon.swift
import AppKit

func drawIcon(pixels: Int) -> Data {
    let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0
    )!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    NSGraphicsContext.current!.cgContext.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)

    // Apple's icon grid: an 824 pt tile centred on a 1024 pt canvas.
    let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
    NSGradient(
        starting: NSColor(srgbRed: 0.09, green: 0.13, blue: 0.22, alpha: 1),
        ending: NSColor(srgbRed: 0.17, green: 0.24, blue: 0.38, alpha: 1)
    )!.draw(in: tile, angle: 90)

    func arrow(centerX x: CGFloat, tip: CGFloat, tail: CGFloat, color: NSColor) {
        let head: CGFloat = tip > tail ? -130 : 130
        let path = NSBezierPath()
        path.move(to: NSPoint(x: x, y: tail))
        path.line(to: NSPoint(x: x, y: tip))
        path.move(to: NSPoint(x: x - 130, y: tip + head))
        path.line(to: NSPoint(x: x, y: tip))
        path.line(to: NSPoint(x: x + 130, y: tip + head))
        path.lineWidth = 76
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        color.setStroke()
        path.stroke()
    }
    arrow(centerX: 352, tip: 310, tail: 714, color: NSColor(srgbRed: 0.20, green: 0.55, blue: 0.93, alpha: 1))
    arrow(centerX: 672, tip: 714, tail: 310, color: NSColor(srgbRed: 0.96, green: 0.45, blue: 0.19, alpha: 1))

    NSGraphicsContext.current!.flushGraphics()
    return bitmap.representation(using: .png, properties: [:])!
}

let iconset = FileManager.default.temporaryDirectory.appending(path: "Bytebrook-\(UUID().uuidString).iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: iconset) }
for size in [16, 32, 128, 256, 512] {
    try drawIcon(pixels: size).write(to: iconset.appending(path: "icon_\(size)x\(size).png"))
    try drawIcon(pixels: size * 2).write(to: iconset.appending(path: "icon_\(size)x\(size)@2x.png"))
}
let iconutil = Process()
iconutil.executableURL = URL(filePath: "/usr/bin/iconutil")
iconutil.arguments = ["-c", "icns", iconset.path, "-o", "Resources/AppIcon.icns"]
try iconutil.run()
iconutil.waitUntilExit()
precondition(iconutil.terminationStatus == 0, "iconutil failed")
