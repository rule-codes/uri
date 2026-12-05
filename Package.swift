// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "uri",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "URI",
            targets: ["URI"]
        ),
        .library(
            name: "URI Foundation Integration",
            targets: ["URI Foundation Integration"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main", traits: ["Coder"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3987", branch: "main"),
    ],
    targets: [
        .target(
            name: "URI",
            dependencies: [
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 3987", package: "ietf-rfc-3987"),
            ]
        ),
        .testTarget(
            name: "URI Tests",
            dependencies: [
                .target(name: "URI")
            ]
        ),
        .target(
            name: "URI Foundation Integration",
            dependencies: [
                .target(name: "URI")
            ]
        ),
        .testTarget(
            name: "URI Foundation Integration Tests",
            dependencies: [
                .target(name: "URI"),
                .target(name: "URI Foundation Integration"),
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
