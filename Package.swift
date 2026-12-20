// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "JustKitten",
    platforms: [
        .iOS(.v18),
    ],
    products: [
        .library(name: "Appa", targets: ["Appa"]),
        .library(name: "JustKitten", targets: ["JustKitten"]),
        .library(name: "JustKittenDI", targets: ["JustKittenDI"]),
        .library(name: "ParaMap", targets: ["ParaMap"]),
        .library(name: "Traitor", targets: ["Traitor"]),
    ],
    dependencies: [
        .package(url: "https://github.com/Swinject/Swinject", from: "2.10.0"),
    ],
    targets: [
        .target(name: "Appa"),
        .target(name: "JustKitten"),
        .target(name: "Traitor"),
        .target(name: "ParaMap", dependencies: ["Swinject"]),
        .target(name: "JustKittenDI", dependencies: ["JustKitten", "Swinject"]),
        .testTarget(name: "JustKittenTests", dependencies: ["JustKitten"]),
        .testTarget(name: "ParaMapTests", dependencies: ["ParaMap"]),
        .testTarget(name: "JustKittenDITests", dependencies: ["JustKittenDI"]),
        .testTarget(name: "TraitorTests", dependencies: ["Traitor"]),
    ]
)
