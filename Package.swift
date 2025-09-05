// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SwiftUIEssentials",
    platforms: [
        .iOS(.v16),
    ],
    products: [
        .library(
            name: "SwiftUIEssentials",
            targets: ["SwiftUIEssentials"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/onevcat/Kingfisher.git", from: "7.0.0")
    ],
    targets: [
        .target(
            name: "SwiftUIEssentials",
            dependencies: [
                .product(name: "Kingfisher", package: "Kingfisher")
            ]
        ),
        .testTarget(
            name: "SwiftUIEssentialsTests",
            dependencies: ["SwiftUIEssentials"]
        ),
    ]
)
