// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WalkieTalkie",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "WalkieTalkie",
            targets: ["WalkieTalkie"]),
    ],
    dependencies: [
        .package(url: "https://github.com/firebase/firebase-ios-sdk", from: "10.0.0")
    ],
    targets: [
        .target(
            name: "WalkieTalkie",
            dependencies: [
                .product(name: "FirebaseDatabase", package: "firebase-ios-sdk"),
                .product(name: "FirebaseStorage", package: "firebase-ios-sdk")
            ]),
        .testTarget(
            name: "WalkieTalkieTests",
            dependencies: ["WalkieTalkie"]),
    ]
)
