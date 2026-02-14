// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LayoutOrientation",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(name: "LayoutOrientation", targets: ["LayoutOrientation"])
    ],
    targets: [
        .target(name: "LayoutOrientation")
    ]
)
