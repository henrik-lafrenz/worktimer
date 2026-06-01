// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Worktimer",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "Worktimer",
            path: "Sources/Worktimer"
        )
    ]
)
