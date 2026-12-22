// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "time-to-live",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Time To Live",
            targets: ["Time To Live"]
        ),
        .library(
            name: "Time To Live Store",
            targets: ["Time To Live Store"]
        ),
        .library(
            name: "Time To Live Dependencies",
            targets: ["Time To Live Dependencies"]
        ),
    ],
    traits: [
        .trait(
            name: "Store",
            description: "Time To Live Store: TTL.Store, an actor over cache and cardinal"
        ),
        .trait(
            name: "Dependencies",
            description: "Time To Live Dependencies: the current instant from the clock dependency, over dependencies",
            enabledTraits: ["Store"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/cache",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/time",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/clock", branch: "main", traits: ["Dependency"]),
        .package(url: "https://github.com/rule-codes/dependency", branch: "main"),
    ],
    targets: [
        .target(name: "Time To Live"),
        .target(
            name: "Time To Live Store",
            dependencies: [
                .target(name: "Time To Live"),
                .product(name: "Cache", package: "cache"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),
        .testTarget(
            name: "Time To Live Tests",
            dependencies: [
                .target(name: "Time To Live"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "Time To Live Store Tests",
            dependencies: [
                .target(name: "Time To Live"),
                .target(name: "Time To Live Store"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Time To Live Dependencies",
            dependencies: [
                .product(name: "Clock Dependency", package: "clock", condition: .when(traits: ["Dependencies"])),
                .target(name: "Time To Live"),
                .target(name: "Time To Live Store"),
                .product(name: "Clock Concurrency", package: "clock", condition: .when(traits: ["Dependencies"])),
                .product(name: "Dependency", package: "dependency", condition: .when(traits: ["Dependencies"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Dependencies"])),
            ]
        ),
        .testTarget(
            name: "Time To Live Dependencies Tests",
            dependencies: [
                .product(name: "Clock Dependency", package: "clock", condition: .when(traits: ["Dependencies"])),
                .target(name: "Time To Live Dependencies"),
                .target(name: "Time To Live"),
                .target(name: "Time To Live Store"),
                .product(name: "Clock Concurrency", package: "clock", condition: .when(traits: ["Dependencies"])),
                .product(name: "Dependency", package: "dependency", condition: .when(traits: ["Dependencies"])),
                .product(name: "Dependency Test Support", package: "dependency", condition: .when(traits: ["Dependencies"])),
                .product(name: "Time", package: "time"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
