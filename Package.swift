// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ScreenshotOCRTranslator",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "ScreenshotOCRTranslator",
            targets: ["ScreenshotOCRTranslator"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "ScreenshotOCRTranslator",
            dependencies: [],
            path: "Sources"
        )
    ]
)
