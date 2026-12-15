// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MemberCardFeature",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "MemberCardFeature",
            targets: ["MemberCardFeature"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.7")
    ],
    targets: [
        .target(
            name: "MemberCardFeature",
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "MemberCardFeatureTests",
            dependencies: [
                "MemberCardFeature",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing")
            ]
        )
    ]
)
