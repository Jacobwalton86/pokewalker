// swift-tools-version: 5.9
// This Package.swift exists solely to enable sourcekit-lsp (Swift VSCode extension).
// The project is built and run via xcodegen — see project.yml.
import PackageDescription

let package = Package(
    name: "PokeWalker",
    platforms: [
        .watchOS(.v10)
    ],
    targets: [
        .target(
            name: "PokeWalker",
            path: "PokeWalker Watch App",
            exclude: [
                "Info.plist",
                "PokeWalker.entitlements",
                "Assets.xcassets",
                "Resources",
                "App/PokeWalkerApp.swift"
            ]
        )
    ]
)
