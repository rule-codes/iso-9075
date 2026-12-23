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
        .library(name: "ISO 9075", targets: ["ISO 9075"]),
        .library(name: "ISO 9075 Call-Level Interface", targets: ["ISO 9075 Call-Level Interface"]),
        .library(name: "ISO 9075 Information Schema", targets: ["ISO 9075 Information Schema"]),
        .library(name: "ISO 9075 Test Support", targets: ["ISO 9075 Test Support"]),
    ],
    traits: [
        .trait(name: "Interface", description: "The call-level interface of ISO 9075 Part 3: connection, row and reader")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/iso", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4122", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
    ],
    targets: [
        .target(
            name: "ISO 9075",
            dependencies: [
                .product(name: "ISO", package: "iso"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Time", package: "time"),
                .product(name: "IETF RFC 4122", package: "ietf-rfc-4122"),
                .product(name: "ISO 8601-1", package: "iso-8601-1"),
                .product(name: "Ordinal", package: "ordinal"),
            ]
        ),
        .target(
            name: "ISO 9075 Call-Level Interface",
            dependencies: [
                .target(name: "ISO 9075"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Interface"])),
            ]
        ),
        .target(
            name: "ISO 9075 Information Schema",
            dependencies: [.target(name: "ISO 9075")]
        ),
        .target(
            name: "ISO 9075 Test Support",
            dependencies: [.target(name: "ISO 9075 Information Schema")],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "ISO 9075 Information Schema Tests",
            dependencies: [.target(name: "ISO 9075 Information Schema")]
        ),
        .testTarget(
            name: "ISO 9075 Tests",
            dependencies: [
                .target(name: "ISO 9075"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "ISO 9075 Call-Level Interface Tests",
            dependencies: [.target(name: "ISO 9075 Call-Level Interface")]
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
