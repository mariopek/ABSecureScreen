// swift-tools-version: 5.9
//
//  Package.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//

import PackageDescription

let package = Package(
    name: "ABSecureScreen",
    platforms: [
        .iOS(.v13),
        .macOS(.v10_15)
    ],
    products: [
        .library(
            name: "ABSecureScreen",
            targets: ["ABSecureScreen"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "ABSecureScreen",
            dependencies: [],
            path: "Sources/ABSecureScreen"
        ),
        .testTarget(
            name: "ABSecureScreenTests",
            dependencies: ["ABSecureScreen"],
            path: "Tests/ABSecureScreenTests"
        ),
    ]
)
