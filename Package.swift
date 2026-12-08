// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "IconKiln",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "IconKiln", targets: ["IconKiln"])],
    targets: [
        .target(name: "IconKilnCore"),
        .executableTarget(name: "IconKiln", dependencies: ["IconKilnCore"]),
        .testTarget(name: "IconKilnCoreTests", dependencies: ["IconKilnCore"], path: "tests/IconKilnCoreTests")
    ]
)
