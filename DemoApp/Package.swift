// swift-tools-version: 5.9
// This is a standalone SPM executable demo — run with `swift run` from DemoApp/
// For a full iOS demo, create an Xcode project and add RoughSwift as a local package.

import PackageDescription

let package = Package(
    name: "RoughSwiftDemo",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(path: ".."),
    ],
    targets: [
        .executableTarget(
            name: "RoughSwiftDemo",
            dependencies: [
                .product(name: "RoughSwift", package: "rough-swift"),
            ],
            path: "Sources"
        ),
    ]
)
