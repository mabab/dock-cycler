// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "DockCycler",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "DockCyclerCore"),
        .executableTarget(name: "DockCycler", dependencies: ["DockCyclerCore"]),
        .testTarget(name: "DockCyclerCoreTests", dependencies: ["DockCyclerCore"]),
    ]
)
