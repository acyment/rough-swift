// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "RoughSwift",
    platforms: [
        .iOS(.v14)
    ],
    products: [
        .library(
            name: "RoughSwift",
            targets: ["RoughSwift"]
        ),
    ],
    targets: [
        .target(
            name: "RoughSwift",
            path: "Sources/RoughSwift"
        ),
        .testTarget(
            name: "RoughSwiftTests",
            dependencies: ["RoughSwift"],
            path: "Tests/RoughSwiftTests"
        ),
    ]
)
