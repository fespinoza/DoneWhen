// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "DoneWhenData",
    platforms: [.macOS(.v27), .iOS(.v27)],
    products: [
        .library(
            name: "DoneWhenData",
            targets: ["DoneWhenData"],
        ),
    ],
    targets: [
        .target(
            name: "DoneWhenData",
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .testTarget(
            name: "DoneWhenDataTests",
            dependencies: ["DoneWhenData"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ],
)
