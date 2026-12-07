// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "mac-hotspot",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "mac-hotspot", targets: ["MacHotspotCommandLine"]),
        .library(name: "HotspotKit", targets: ["HotspotKit"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.3.0")
    ],
    targets: [
        .target(
            name: "HotspotKit"
        ),
        .executableTarget(
            name: "MacHotspotCommandLine",
            dependencies: [
                "HotspotKit",
                .product(name: "ArgumentParser", package: "swift-argument-parser")
            ]
        ),
        .testTarget(
            name: "HotspotKitTests",
            dependencies: ["HotspotKit"]
        )
    ]
)
