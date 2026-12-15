// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "TowersSolver",
    products: [
        .executable(name: "App", targets: ["App"]),
        .library(name: "TowersSolver", targets: ["TowersSolver"]),
        .library(name: "LoopySolver", targets: ["LoopySolver"]),
        .library(name: "NetSolver", targets: ["NetSolver"]),
        .library(name: "SignpostSolver", targets: ["SignpostSolver"]),
        .library(name: "PatternSolver", targets: ["PatternSolver"]),
        .library(name: "LightUpSolver", targets: ["LightUpSolver"]),
    ],
    dependencies: [
        .package(url: "https://github.com/LuizZak/MiniLexer.git", from: "0.14.0"),
        .package(url: "https://github.com/apple/swift-argument-parser.git", exact: "1.8.2"),
    ],
    targets: [
        .executableTarget(name: "App", dependencies: [
            .product(name: "ArgumentParser", package: "swift-argument-parser"),
            "TowersSolver",
            "LoopySolver",
            "NetSolver",
            "SignpostSolver",
            "PatternSolver",
            "LightUpSolver",
        ]),
        .target(name: "Console"),
        .target(name: "Interval"),
        .target(name: "Commons", dependencies: ["MiniLexer"]),
        .target(name: "Geometry", dependencies: ["Commons"]),
        .target(name: "TowersSolver", dependencies: ["Console", "Geometry"]),
        .target(name: "LoopySolver", dependencies: ["Console", "Geometry", "Interval", "Commons"]),
        .target(name: "NetSolver", dependencies: ["Console", "Geometry", "Interval", "Commons"]),
        .target(name: "SignpostSolver", dependencies: ["Console", "Geometry", "Interval", "Commons"]),
        .target(name: "PatternSolver", dependencies: ["Console", "Geometry", "Interval", "Commons"]),
        .target(name: "LightUpSolver", dependencies: ["Console", "Geometry", "Interval", "Commons"]),
        .target(name: "TestCommons"),
        // Tests
        .testTarget(
            name: "GeometryTests",
            dependencies: ["Geometry", "TestCommons"],
            path: "Tests/GeometryTests"
        ),
        .testTarget(
            name: "IntervalTests",
            dependencies: ["Interval", "TestCommons"],
            path: "Tests/IntervalTests"
        ),
        .testTarget(
            name: "CommonsTests",
            dependencies: ["Commons", "TestCommons"],
            path: "Tests/CommonsTests"
        ),
        .testTarget(
            name: "TowersSolverTests",
            dependencies: ["TowersSolver", "TestCommons"],
            path: "Tests/TowersSolverTests"
        ),
        .testTarget(
            name: "LoopySolverTests",
            dependencies: ["LoopySolver", "TestCommons"],
            path: "Tests/LoopySolverTests"
        ),
        .testTarget(
            name: "NetSolverTests",
            dependencies: ["NetSolver", "TestCommons"],
            path: "Tests/NetSolverTests"
        ),
        .testTarget(
            name: "SignpostSolverTests",
            dependencies: ["SignpostSolver", "TestCommons"],
            path: "Tests/SignpostSolverTests"
        ),
        .testTarget(
            name: "PatternSolverTests",
            dependencies: ["PatternSolver", "TestCommons"],
            path: "Tests/PatternSolverTests"
        ),
        .testTarget(
            name: "LightUpSolverTests",
            dependencies: ["LightUpSolver", "TestCommons"],
            path: "Tests/LightUpSolverTests"
        ),
        .testTarget(
            name: "AppTests",
            dependencies: ["App", "MiniLexer", "TestCommons"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
