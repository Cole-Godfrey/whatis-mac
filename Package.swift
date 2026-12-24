// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "Whatis",
  platforms: [.macOS(.v13)],
  targets: [
    // lua 5.1.5 without the parts that read files or load other code
    .target(name: "CLua", exclude: ["LICENSE"], cSettings: [.define("LUA_USE_MKSTEMP")]),
    .executableTarget(name: "Whatis", dependencies: ["CLua"]),
    .testTarget(name: "WhatisTests", dependencies: ["Whatis"]),
  ]
)
