// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WorkBoundShared",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "WorkBoundShared", targets: ["WorkBoundShared"]),
    ],
    targets: [
        .target(
            name: "WorkBoundShared",
            dependencies: []
        ),
    ]
)
