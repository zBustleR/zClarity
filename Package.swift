// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "zClarity",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "zClarity",
            targets: ["zClarity"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "zClarity",
            dependencies: [],
            path: "zClarity/Sources"
        )
    ]
)
