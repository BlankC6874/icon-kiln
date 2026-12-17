// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "IconKiln",
    defaultLocalization: "en",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "IconKiln", targets: ["IconKiln"])],
    targets: [
        .target(name: "IconKilnCore", resources: [.process("Resources")]),
        .executableTarget(name: "IconKiln", dependencies: ["IconKilnCore"]),
        .executableTarget(name: "CheckIconComposer", dependencies: ["IconKilnCore"], path: "Scripts/CheckIconComposer"),
        .testTarget(name: "IconKilnCoreTests", dependencies: ["IconKilnCore"]),
        .testTarget(name: "IconKilnTests", dependencies: ["IconKiln", "IconKilnCore"])
    ]
)
