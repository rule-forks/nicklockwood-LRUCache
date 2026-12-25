// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "nicklockwood-LRUCache",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "LRUCache", targets: ["LRUCache"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cache", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/lock", branch: "main"),
    ],
    targets: [
        .target(
            name: "LRUCache",
            dependencies: [
                .product(name: "Cache", package: "cache"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Lock", package: "lock"),
            ],
            path: "Sources"
        ),
        .testTarget(
            name: "LRUCacheTests",
            dependencies: [
                .target(name: "LRUCache")
            ],
            path: "Tests",
            exclude: ["Adapter", "Same Input"]
        ),
        .testTarget(
            name: "LRUCache Adapter Tests",
            dependencies: [
                .target(name: "LRUCache")
            ],
            path: "Tests/Adapter"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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
