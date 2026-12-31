// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "iso-9075",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ISO 9075", targets: ["ISO 9075"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/iso-publications", branch: "main")
    ],
    targets: [
        .target(
            name: "ISO 9075",
            dependencies: [
                .product(name: "ISO", package: "iso-publications")
            ]
        ),
        .testTarget(
            name: "ISO 9075 Tests",
            dependencies: [.target(name: "ISO 9075")]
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
