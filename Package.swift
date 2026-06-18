// swift-tools-version: 5.7
import PackageDescription

let package = Package(
    name: "WallpaperApp",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "WallpaperApp")
    ]
)
