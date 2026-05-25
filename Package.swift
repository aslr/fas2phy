// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "fas2phy",
    dependencies: [
            .package(url: "https://github.com/apple/swift-argument-parser", from: "1.5.0"),
        ],
    targets: [
        .executableTarget(
            name: "fas2phy",
            dependencies: [
                // 2. Add the specific product to your target dependencies:
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ]
        ),
        .testTarget(
            name: "fas2phyTests",
            dependencies: ["fas2phy"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
