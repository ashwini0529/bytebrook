// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Bytebrook",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Bytebrook", targets: ["Bytebrook"]),
    ],
    targets: [
        .target(name: "BytebrookCore"),
        .executableTarget(name: "Bytebrook", dependencies: ["BytebrookCore"]),
        .testTarget(name: "BytebrookCoreTests", dependencies: ["BytebrookCore"]),
    ]
)
