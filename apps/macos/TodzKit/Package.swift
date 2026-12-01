// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TodzKit",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "TodzKit", targets: ["TodzKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-cmark", revision: "924936d0427cb25a61169739a7660230bffa6ea6"),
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
