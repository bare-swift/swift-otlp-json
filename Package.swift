// swift-tools-version: 6.4
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import PackageDescription

let package = Package(
    name: "swift-otlp-json",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "OTLPJSON", targets: ["OTLPJSON"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-docc-plugin.git", from: "1.4.0"),
        .package(url: "https://github.com/bare-swift/swift-base64.git", from: "1.0.0"),
        .package(url: "https://github.com/bare-swift/swift-otlp-exporter.git", from: "1.0.0"),
        .package(url: "https://github.com/bare-swift/swift-tracing-otlp.git", from: "0.5.0"),
        .package(url: "https://github.com/bare-swift/swift-log-otlp.git", from: "0.5.0")
    ],
    targets: [
        .target(
            name: "OTLPJSON",
            dependencies: [
                .product(name: "Base64", package: "swift-base64"),
                .product(name: "OTLPExporter", package: "swift-otlp-exporter"),
                .product(name: "TracingOTLP", package: "swift-tracing-otlp"),
                .product(name: "LogOTLP", package: "swift-log-otlp")
            ]
        ),
        .testTarget(
            name: "OTLPJSONTests",
            dependencies: ["OTLPJSON"]
        )
    ]
)
