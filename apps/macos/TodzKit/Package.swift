// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TodzKit",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "TodzKit", targets: ["TodzKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-cmark", exact: "0.8.0"),
    ],
    targets: [
        .target(
            name: "TodzKit",
            dependencies: [
                .product(name: "cmark-gfm", package: "swift-cmark"),
                .product(name: "cmark-gfm-extensions", package: "swift-cmark"),
            ]
        ),
        .testTarget(name: "TodzKitTests", dependencies: ["TodzKit"]),
    ]
)
