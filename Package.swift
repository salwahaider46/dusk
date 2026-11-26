// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Dusk",
    platforms: [.iOS(.v17)],
    targets: [
        .executableTarget(
            name: "Dusk",
            path: "Dusk"
        )
    ]
)
