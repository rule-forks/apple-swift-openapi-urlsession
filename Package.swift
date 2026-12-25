// swift-tools-version: 6.4

import PackageDescription

let nio: [Platform] = [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux, .android]

let package = Package(
    name: "apple-swift-openapi-urlsession",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "OpenAPIURLSession", targets: ["OpenAPIURLSession"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-client", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/lock", branch: "main"),
        .package(url: "https://github.com/rule-forks/apple-swift-http-types", branch: "main"),
        .package(url: "https://github.com/rule-forks/apple-swift-openapi-runtime", branch: "main"),
        .package(url: "https://github.com/apple/swift-nio", from: "2.62.0"),
    ],
    targets: [
        .target(
            name: "OpenAPIURLSession",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Client", package: "http-client"),
                .product(name: "HTTP Client Foundation Integration", package: "http-client"),
                .product(name: "HTTPTypes", package: "apple-swift-http-types"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
                .product(name: "Lock", package: "lock"),
                .product(name: "OpenAPIRuntime", package: "apple-swift-openapi-runtime"),
            ]
        ),
        .testTarget(
            name: "OpenAPIURLSessionTests",
            dependencies: [
                .target(name: "OpenAPIURLSession"),
                .product(name: "HTTPTypes", package: "apple-swift-http-types"),
                .product(name: "OpenAPIRuntime", package: "apple-swift-openapi-runtime"),
                .product(name: "NIO", package: "swift-nio", condition: .when(platforms: nio)),
                .product(name: "NIOCore", package: "swift-nio", condition: .when(platforms: nio)),
                .product(name: "NIOHTTP1", package: "swift-nio", condition: .when(platforms: nio)),
                .product(name: "NIOPosix", package: "swift-nio", condition: .when(platforms: nio)),
            ]
        ),
        .testTarget(
            name: "OpenAPIURLSession Fork Tests",
            dependencies: [
                .target(name: "OpenAPIURLSession"),
                .product(name: "HTTPTypes", package: "apple-swift-http-types"),
                .product(name: "OpenAPIRuntime", package: "apple-swift-openapi-runtime"),
            ]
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

for target in package.targets where target.type == .test {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("MemberImportVisibility"),
        ]
}

for target in package.targets where target.name == "OpenAPIURLSession Fork Tests" {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .enableUpcomingFeature("ImmutableWeakCaptures"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        ]
}
