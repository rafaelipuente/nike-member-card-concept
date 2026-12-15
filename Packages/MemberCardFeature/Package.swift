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
    targets: [
        .target(
            name: "MemberCardFeature"
        )
    ]
)
