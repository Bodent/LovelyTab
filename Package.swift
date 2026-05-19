// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "LovelyBar",
  platforms: [
    .macOS(.v15),
  ],
  products: [
    .executable(
      name: "LovelyBar",
      targets: ["LovelyBar"]
    ),
  ],
  targets: [
    .executableTarget(
      name: "LovelyBar",
      path: "Sources/LovelyBar"
    ),
  ]
)
