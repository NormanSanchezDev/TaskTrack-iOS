// swift-tools-version: 6.2

import PackageDescription

let mainActorByDefault: [SwiftSetting] = [
    .defaultIsolation(MainActor.self)
]

let package = Package(
    name: "TaskTrackKit",
    platforms: [
        .iOS("27.0"),
        .watchOS("27.0"),
        .macOS("27.0")
    ],
    products: [
        .library(name: "Domain", targets: ["Domain"]),
        .library(name: "Data", targets: ["Data"]),
        .library(name: "Shared", targets: ["Shared"]),
        .library(name: "TestSupport", targets: ["TestSupport"])
    ],
    targets: [
        .target(
            name: "Domain",
            swiftSettings: mainActorByDefault
        ),
        .target(
            name: "Data",
            dependencies: ["Domain"],
            swiftSettings: mainActorByDefault
        ),
        .target(
            name: "Shared",
            swiftSettings: mainActorByDefault
        ),
        .target(
            name: "TestSupport",
            dependencies: ["Domain"],
            path: "Tests/TestSupport",
            swiftSettings: mainActorByDefault
        ),
        .testTarget(
            name: "DomainTests",
            dependencies: ["Domain", "TestSupport"],
            swiftSettings: mainActorByDefault
        ),
        .testTarget(
            name: "DataTests",
            dependencies: ["Data", "Domain", "TestSupport"],
            swiftSettings: mainActorByDefault
        )
    ]
)
