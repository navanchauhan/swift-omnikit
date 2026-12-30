// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription
import CompilerPluginSupport

let commonSwiftSettings: [SwiftSetting] = [
    .unsafeFlags(["-warn-concurrency", "-strict-concurrency=complete"]),
    .unsafeFlags(["-enable-actor-data-race-checks"], .when(configuration: .debug)),
]

let swift6CommonSwiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
] + commonSwiftSettings

let uiCompatibilitySwiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v5),
]

let imessageTargetDependencies: [Target.Dependency] = [
    "TheAgentIngress",
    "OmniAgentMesh",
    .product(name: "PhotonImessage", package: "swift-photon"),
]

#if os(macOS)
let appKitTargetName = "OmniAppKit"
let combineTargetName = "OmniCombine"
let securityTargetName = "OmniSecurity"
let omniUIAdwaitaProductTargets = ["OmniUIAdwaita", "OmniWebKit", "OmniFoundationExtras"]
let appleCompatibilityProducts: [Product] = []
let appleCompatibilityTargets: [Target] = []
let zlibPkgConfig: String? = nil
let zlibProviders: [SystemPackageProvider]? = nil
let sqlitePkgConfig: String? = nil
let sqliteProviders: [SystemPackageProvider]? = nil
let adwaitaPkgConfig: String? = nil
let adwaitaProviders: [SystemPackageProvider]? = nil
let webKitGTKPkgConfig: String? = nil
let webKitGTKProviders: [SystemPackageProvider]? = nil
#else
let appKitTargetName = "AppKit"
let combineTargetName = "Combine"
let securityTargetName = "Security"
let omniUIAdwaitaProductTargets = ["OmniUIAdwaita", "OmniWebKit", "Security", "AppKit", "Combine", "OmniFoundationExtras"]
let appleCompatibilityProducts: [Product] = [
    .library(
        name: "CoreGraphics",
        targets: ["CoreGraphics"]
    ),
    .library(
        name: "QuartzCore",
        targets: ["QuartzCore"]
    ),
    .library(
        name: "OSLog",
        targets: ["OSLog"]
    ),
    .library(
        name: "CoreFoundation",
        targets: ["CoreFoundation"]
    ),
    .library(
        name: "ImageIO",
        targets: ["ImageIO"]
    ),
]
let appleCompatibilityTargets: [Target] = [
    .target(
        name: "CoreGraphics",
        dependencies: ["OmniUICore"],
        swiftSettings: commonSwiftSettings
    ),
    .target(
        name: "QuartzCore",
        dependencies: ["AppKit", "CoreGraphics"],
        swiftSettings: commonSwiftSettings
    ),
    .target(
        name: "OSLog",
        swiftSettings: commonSwiftSettings
    ),
    .target(
        name: "CoreFoundation",
        swiftSettings: commonSwiftSettings
    ),
    .target(
        name: "ImageIO",
        dependencies: ["CoreGraphics", "CoreFoundation"],
        swiftSettings: commonSwiftSettings
    ),
]
let zlibPkgConfig: String? = "zlib"
let zlibProviders: [SystemPackageProvider]? = [
    .apt(["zlib1g-dev"]),
    .brew(["zlib"]),
]
let sqlitePkgConfig: String? = "sqlite3"
let sqliteProviders: [SystemPackageProvider]? = [
    .apt(["libsqlite3-dev"]),
    .brew(["sqlite"]),
]
let adwaitaPkgConfig: String? = "libadwaita-1"
let adwaitaProviders: [SystemPackageProvider]? = [
    .apt(["libadwaita-1-dev", "libgtk-4-dev"]),
    .brew(["libadwaita", "gtk4"]),
]
let webKitGTKPkgConfig: String? = "webkitgtk-6.0"
let webKitGTKProviders: [SystemPackageProvider]? = [
    .apt(["libwebkitgtk-6.0-dev"]),
    .brew(["webkitgtk"]),
]
#endif

@MainActor
func _omniPackageProducts(_ products: [Product]) -> [Product] {
    products + appleCompatibilityProducts
}

@MainActor
func _omniPackageTargets(_ targets: [Target]) -> [Target] {
    targets + appleCompatibilityTargets
}

let package = Package(
    name: "OmniKit",
    platforms: [
        .macOS(.v14),
        .iOS(.v17),
        .tvOS(.v17),
        .watchOS(.v10),
        .visionOS(.v1),
    ],
    products: _omniPackageProducts([
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "SwiftUI",
            targets: ["OmniSwiftUI"]
        ),
        .library(
            name: "SwiftData",
            targets: ["OmniSwiftData"]
        ),
        .library(
            name: "OmniKit",
            targets: ["OmniKit"]
        ),
        .library(
            name: "OmniHTTP",
            targets: ["OmniHTTP"]
        ),
        .library(
            name: "OmniHTTPNIO",
            targets: ["OmniHTTPNIO"]
        ),
        .library(
            name: "OmniAICore",
            targets: ["OmniAICore"]
        ),
        .library(
            name: "OmniAIAgent",
            targets: ["OmniAIAgent"]
        ),
        .library(
            name: "OmniAIAttractor",
            targets: ["OmniAIAttractor"]
        ),
        .library(
            name: "OmniACPModel",
            targets: ["OmniACPModel"]
        ),
        .library(
            name: "OmniACP",
            targets: ["OmniACP"]
        ),
        .library(
            name: "OmniMCP",
            targets: ["OmniMCP"]
        ),
        .library(
            name: "OmniAgentsSDK",
            targets: ["OmniAgentsSDK"]
        ),
        .library(
            name: "OmniAgentMesh",
            targets: ["OmniAgentMesh"]
        ),
        .library(
            name: "OmniSkills",
            targets: ["OmniSkills"]
        ),
        .library(
            name: "OmniUICore",
            targets: ["OmniUICore"]
        ),
        .library(
            name: "OmniSwiftUISymbolExtras",
            targets: ["OmniSwiftUISymbolExtras"]
        ),
        .library(
            name: "OmniUI",
            targets: ["OmniUI"]
        ),
        .library(
            name: "OmniUIAdwaita",
            targets: omniUIAdwaitaProductTargets
        ),
        .library(
            name: "WebKit",
            targets: ["OmniWebKit"]
        ),
        .library(
            name: "OmniWebKit",
            targets: ["OmniWebKit"]
        ),
        .library(
            name: "Security",
            targets: [securityTargetName]
        ),
        .library(
            name: "AppKit",
            targets: [appKitTargetName]
        ),
        .library(
            name: "Combine",
            targets: [combineTargetName]
        ),
        .library(
            name: "OmniFoundationExtras",
            targets: ["OmniFoundationExtras"]
        ),
        .library(
            name: "UniformTypeIdentifiers",
            targets: ["UniformTypeIdentifiers"]
        ),
        .library(
            name: "OmniDarwin",
            targets: ["OmniDarwin"]
        ),
        .library(
            name: "Sparkle",
            targets: ["Sparkle"]
        ),
        .library(
            name: "OmniUINotcursesRenderer",
            targets: ["OmniUINotcursesRenderer"]
        ),
        .library(
            name: "OmniUIAdwaitaRenderer",
            targets: ["OmniUIAdwaitaRenderer"]
        ),
        .library(
            name: "OmniExecution",
            targets: ["OmniExecution"]
        ),
        .library(
            name: "OmniVFS",
            targets: ["OmniVFS"]
        ),
        .executable(
            name: "KitchenSink",
            targets: ["KitchenSink"]
        ),
        .executable(
            name: "KitchenSinkAdwaita",
            targets: ["KitchenSinkAdwaita"]
        ),
        .executable(
            name: "OmniUIAdwaitaSmoke",
            targets: ["OmniUIAdwaitaSmoke"]
        ),
        .executable(
            name: "OmniUIAdwaitaSwiftUISmoke",
            targets: ["OmniUIAdwaitaSwiftUISmoke"]
        ),
        .executable(
            name: "OmniWebKitAdwaitaSmoke",
            targets: ["OmniWebKitAdwaitaSmoke"]
        ),
        .executable(
            name: "AttractorCLI",
            targets: ["AttractorCLI"]
        ),
        .executable(
            name: "KitchenSinkAttractorRunner",
            targets: ["KitchenSinkAttractorRunner"]
        ),
        .executable(
            name: "OmniAICode",
            targets: ["OmniAICode"]
        ),
        .executable(
            name: "TheAgentWorker",
            targets: ["TheAgentWorkerCLI"]
        ),
        .executable(
            name: "TheAgentControlPlane",
            targets: ["TheAgentControlPlaneCLI"]
        ),
        .executable(
            name: "TheAgentSupervisor",
            targets: ["TheAgentSupervisor"]
        ),
        .library(
            name: "TheAgentWorkerKit",
            targets: ["TheAgentWorkerKit"]
        ),
        .library(
            name: "TheAgentControlPlaneKit",
            targets: ["TheAgentControlPlaneKit"]
        ),
        .library(
            name: "TheAgentIngress",
            targets: ["TheAgentIngress"]
        ),
        .library(
            name: "TheAgentTelegram",
            targets: ["TheAgentTelegram"]
        ),
        .library(
            name: "TheAgentImessage",
            targets: ["TheAgentImessage"]
        ),
        .library(
            name: "OmniAgentDeploy",
            targets: ["OmniAgentDeployKit"]
        ),
        .library(
            name: "OmniAgentDeliveryCore",
            targets: ["OmniAgentDeliveryCore"]
        ),
        .executable(
            name: "OmniAgentDeployCLI",
            targets: ["OmniAgentDeployCLI"]
        ),
    ]),
    dependencies: [
        // Cross-platform networking + streaming.
        .package(url: "https://github.com/swift-server/async-http-client.git", from: "1.0.0"),
        .package(url: "https://github.com/apple/swift-nio.git", from: "2.0.0"),
        .package(url: "https://github.com/apple/swift-nio-transport-services.git", from: "1.0.0"),
        .package(url: "https://github.com/vapor/websocket-kit.git", from: "2.15.0"),
        .package(path: "External/swift-photon"),
        // For Swift macro stubs (SwiftData compatibility).
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "601.0.0"..<"602.0.0"),
        // Swift-native testing DSL (`import Testing`, `@Test`, `#expect`).
        .package(url: "https://github.com/swiftlang/swift-testing.git", "6.1.0"..<"6.2.0"),
        // Agent-only optional dependencies are stubbed locally so UI consumers can resolve on Swift 6.1.
        .package(path: "External/SwiftBashStub"),
        .package(path: "External/SwiftMailStub"),
    ],
    targets: _omniPackageTargets([
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .systemLibrary(
            name: "OmniCZlib",
            path: "Sources/CZlib",
            pkgConfig: zlibPkgConfig,
            providers: zlibProviders
        ),
        .systemLibrary(
            name: "CSQLite",
            pkgConfig: sqlitePkgConfig,
            providers: sqliteProviders
        ),
        .systemLibrary(
            name: "CAdwaitaSystem",
            path: "Sources/CAdwaitaSystem",
            pkgConfig: adwaitaPkgConfig,
            providers: adwaitaProviders
        ),
        .systemLibrary(
            name: "CWebKitGTK",
            path: "Sources/CWebKitGTK",
            pkgConfig: webKitGTKPkgConfig,
            providers: webKitGTKProviders
        ),
        .target(
            name: "CAdwaita",
            dependencies: ["CAdwaitaSystem", "CWebKitGTK"],
            path: "Sources/CAdwaita",
            publicHeadersPath: "include",
            cSettings: [
                .unsafeFlags(["-I/opt/homebrew/include/gtk-4.0", "-I/opt/homebrew/include/libadwaita-1", "-I/opt/homebrew/include/glib-2.0", "-I/opt/homebrew/lib/glib-2.0/include", "-I/opt/homebrew/include/pango-1.0", "-I/opt/homebrew/include/harfbuzz", "-I/opt/homebrew/include/cairo", "-I/opt/homebrew/include/gdk-pixbuf-2.0", "-I/opt/homebrew/include/graphene-1.0", "-I/opt/homebrew/lib/graphene-1.0/include"], .when(platforms: [.macOS])),
                .unsafeFlags(["-I/usr/include/webkitgtk-6.0", "-I/usr/include/libsoup-3.0", "-I/usr/include/gtk-4.0", "-I/usr/include/libadwaita-1", "-I/usr/include/glib-2.0", "-I/usr/lib/x86_64-linux-gnu/glib-2.0/include", "-I/usr/lib/aarch64-linux-gnu/glib-2.0/include", "-I/usr/include/pango-1.0", "-I/usr/include/harfbuzz", "-I/usr/include/cairo", "-I/usr/include/gdk-pixbuf-2.0", "-I/usr/include/graphene-1.0", "-I/usr/lib/x86_64-linux-gnu/graphene-1.0/include", "-I/usr/lib/aarch64-linux-gnu/graphene-1.0/include"], .when(platforms: [.linux])),
            ],
            linkerSettings: [
                .linkedLibrary("adwaita-1", .when(platforms: [.linux, .macOS])),
                .linkedLibrary("gtk-4", .when(platforms: [.linux, .macOS])),
                .linkedLibrary("glib-2.0", .when(platforms: [.linux, .macOS])),
                .linkedLibrary("gobject-2.0", .when(platforms: [.linux, .macOS])),
                .linkedLibrary("gio-2.0", .when(platforms: [.linux, .macOS])),
                .linkedLibrary("pango-1.0", .when(platforms: [.linux, .macOS])),
                .unsafeFlags(["-lcairo"], .when(platforms: [.linux, .macOS])),
                .linkedLibrary("webkitgtk-6.0", .when(platforms: [.linux])),
                .linkedLibrary("javascriptcoregtk-6.0", .when(platforms: [.linux])),
                .linkedLibrary("soup-3.0", .when(platforms: [.linux])),
                .linkedLibrary("dl", .when(platforms: [.linux])),
                .linkedFramework("AppKit", .when(platforms: [.macOS])),
                .linkedFramework("WebKit", .when(platforms: [.macOS])),
                .unsafeFlags(["-L/opt/homebrew/lib"], .when(platforms: [.macOS])),
            ]
        ),
        .target(
            name: "OmniSwiftUI",
            dependencies: ["OmniUICore", "OmniUINotcursesRenderer", "SwiftUIMacros"],
            path: "Sources/SwiftUI",
            swiftSettings: commonSwiftSettings + [
                // Some larger SwiftUI view trees can trip the default solver timeout.
                .unsafeFlags(["-Xfrontend", "-solver-expression-time-threshold=300"]),
            ]
        ),
        .macro(
            name: "SwiftUIMacros",
            dependencies: [
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
        .macro(
            name: "SwiftDataMacros",
            dependencies: [
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
        .target(
            name: "OmniSwiftData",
            dependencies: ["OmniUICore", "SwiftDataMacros"],
            path: "Sources/SwiftData",
            swiftSettings: commonSwiftSettings
        ),
        .executableTarget(
            name: "SwiftUICompatibilityHarness",
            dependencies: ["OmniSwiftUI", "OmniSwiftData", "OmniSwiftUISymbolExtras", "OmniUICore"],
            swiftSettings: commonSwiftSettings + [
                // Keep source compatibility with `import SwiftUI` / `import SwiftData`.
                .unsafeFlags(["-module-alias", "SwiftUI=OmniSwiftUI"]),
                .unsafeFlags(["-module-alias", "SwiftData=OmniSwiftData"]),
            ]
        ),
        .target(
            name: "OmniExecution",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "OmniVFS",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "OmniKit",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "OmniHTTP",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "OmniHTTPNIO",
            dependencies: [
                "OmniHTTP",
                .product(name: "AsyncHTTPClient", package: "async-http-client"),
                .product(name: "NIOCore", package: "swift-nio"),
                .product(name: "NIOHTTP1", package: "swift-nio"),
                .product(
                    name: "NIOTransportServices",
                    package: "swift-nio-transport-services",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS])
                ),
            ],
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "OmniAICore",
            dependencies: [
                "OmniHTTP",
                "OmniHTTPNIO",
                .product(name: "NIOPosix", package: "swift-nio"),
                .product(name: "WebSocketKit", package: "websocket-kit"),
            ],
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "OmniAIAgent",
            dependencies: [
                "OmniAICore",
                "OmniMCP",
                "OmniExecution",
                "OmniSkills",
                "CSQLite",
                .product(name: "BashInterpreter", package: "SwiftBashStub"),
                .product(name: "BashCommandKit", package: "SwiftBashStub"),
            ],
            path: "Sources/OmniAIAgent",
            resources: [
                .process("Resources"),
            ],
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "OmniACPModel",
            path: "Sources/OmniACPModel",
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "OmniACP",
            dependencies: ["OmniACPModel", "OmniHTTP", "OmniHTTPNIO", "OmniAICore"],
            path: "Sources/OmniACP",
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "OmniMCP",
            dependencies: ["OmniAICore", "OmniHTTP"],
            path: "Sources/OmniMCP",
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "OmniAIAttractor",
            dependencies: ["OmniAICore", "OmniAIAgent", "OmniACP"],
            path: "Sources/OmniAIAttractor",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "OmniAgentsSDK",
            dependencies: ["OmniAICore", "OmniAgentMesh", "OmniMCP", "OmniSkills"],
            path: "Sources/OmniAgentsSDK",
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "OmniAgentMesh",
            dependencies: [
                "CSQLite",
                .product(name: "NIOCore", package: "swift-nio"),
                .product(name: "NIOHTTP1", package: "swift-nio"),
                .product(name: "NIOPosix", package: "swift-nio"),
            ],
            path: "Sources/OmniAgentMesh",
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "OmniSkills",
            dependencies: [
                "OmniAgentMesh",
            ],
            path: "Sources/OmniSkills",
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "OmniUICore",
            dependencies: ["UniformTypeIdentifiers", "SwiftUIMacros"],
            swiftSettings: uiCompatibilitySwiftSettings
        ),
        .target(
            name: "OmniWebKit",
            dependencies: ["OmniUICore", "CAdwaita"],
            swiftSettings: uiCompatibilitySwiftSettings
        ),
        .target(
            name: securityTargetName,
            path: "Sources/Security",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: appKitTargetName,
            dependencies: ["OmniUICore"],
            path: "Sources/AppKit",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: combineTargetName,
            dependencies: ["OmniUICore"],
            path: "Sources/Combine",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "OmniFoundationExtras",
            path: "Sources/OmniFoundationExtras",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "UniformTypeIdentifiers",
            path: "Sources/UniformTypeIdentifiers",
            swiftSettings: commonSwiftSettings
        ),
        .target(name: "CDarwinPOSIX"),
        .target(
            name: "OmniDarwin",
            dependencies: [.target(name: "CDarwinPOSIX", condition: .when(platforms: [.linux]))],
            path: "Sources/OmniDarwin",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "OmniUI",
            dependencies: [
                "OmniUICore",
                .target(name: "OmniUINotcursesRenderer", condition: .when(platforms: [.linux])),
            ],
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "OmniSwiftUISymbolExtras",
            dependencies: [],
            path: "Sources/OmniSwiftUISymbolExtras",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "CNotcurses",
            path: "Sources/CNotcurses",
            publicHeadersPath: "include",
            cSettings: [
                // SwiftPM only accepts relative `headerSearchPath`, so use explicit `-I` flags.
                // Homebrew (Apple Silicon default prefix).
                .unsafeFlags(["-I/opt/homebrew/opt/notcurses/include"], .when(platforms: [.macOS])),
                // Homebrew (Intel default prefix).
                .unsafeFlags(["-I/usr/local/include"], .when(platforms: [.macOS])),
                // Common Linux include prefix for distro packages.
                .unsafeFlags(["-I/usr/include"], .when(platforms: [.linux])),
            ]
        ),
        .target(
            name: "OmniUINotcursesRenderer",
            dependencies: [
                "OmniUICore",
                .target(name: "CNotcurses", condition: .when(platforms: [.linux, .macOS])),
            ],
            swiftSettings: commonSwiftSettings + [
                // Make notcurses headers visible to the Swift compiler when importing the Clang module.
                .unsafeFlags(["-Xcc", "-I/opt/homebrew/opt/notcurses/include"], .when(platforms: [.macOS])),
                .unsafeFlags(["-Xcc", "-I/usr/local/include"], .when(platforms: [.macOS])),
                .unsafeFlags(["-Xcc", "-I/usr/include"], .when(platforms: [.linux])),
            ],
            linkerSettings: [
                .linkedLibrary("notcurses", .when(platforms: [.linux, .macOS])),
                .linkedLibrary("notcurses-core", .when(platforms: [.linux, .macOS])),
                .unsafeFlags(["-L/opt/homebrew/opt/notcurses/lib"], .when(platforms: [.macOS])),
                .unsafeFlags(["-L/usr/local/lib"], .when(platforms: [.macOS])),
            ]
        ),
        .target(
            name: "OmniUIAdwaitaRenderer",
            dependencies: ["OmniUICore", "CAdwaita"],
            swiftSettings: uiCompatibilitySwiftSettings
        ),
        .target(
            name: "OmniUIAdwaita",
            dependencies: [
                "OmniUICore",
                "OmniUIAdwaitaRenderer",
                "OmniWebKit",
                .target(name: securityTargetName, condition: .when(platforms: [.linux])),
                .target(name: appKitTargetName, condition: .when(platforms: [.linux])),
                .target(name: combineTargetName, condition: .when(platforms: [.linux])),
                "OmniFoundationExtras",
                "SwiftUIMacros",
            ],
            swiftSettings: uiCompatibilitySwiftSettings
        ),
        .target(
            name: "Sparkle",
            path: "Sources/Sparkle",
            swiftSettings: commonSwiftSettings
        ),
        .executableTarget(
            name: "KitchenSink",
            dependencies: ["OmniSwiftUI", "OmniUI", "OmniUINotcursesRenderer"],
            swiftSettings: [
                .unsafeFlags(["-warn-concurrency", "-strict-concurrency=complete"]),
                .unsafeFlags(["-enable-actor-data-race-checks"], .when(configuration: .debug)),
                .unsafeFlags(["-Xfrontend", "-solver-expression-time-threshold=300"]),
            ]
        ),
        .executableTarget(
            name: "KitchenSinkAdwaita",
            dependencies: ["OmniSwiftUI", "OmniSwiftData", "OmniUICore", "OmniUIAdwaita"],
            swiftSettings: [
                .unsafeFlags(["-warn-concurrency", "-strict-concurrency=complete"]),
                .unsafeFlags(["-enable-actor-data-race-checks"], .when(configuration: .debug)),
                .unsafeFlags(["-Xfrontend", "-solver-expression-time-threshold=300"]),
                .unsafeFlags(["-module-alias", "SwiftUI=OmniSwiftUI"]),
                .unsafeFlags(["-module-alias", "SwiftData=OmniSwiftData"]),
            ]
        ),
        .executableTarget(
            name: "OmniUIAdwaitaSmoke",
            dependencies: ["OmniUIAdwaita"],
            swiftSettings: [
                .unsafeFlags(["-warn-concurrency", "-strict-concurrency=complete"]),
                .unsafeFlags(["-enable-actor-data-race-checks"], .when(configuration: .debug)),
            ]
        ),
        .executableTarget(
            name: "OmniUIAdwaitaSwiftUISmoke",
            dependencies: ["OmniUIAdwaita", "OmniSwiftData"],
            swiftSettings: [
                .unsafeFlags(["-warn-concurrency", "-strict-concurrency=complete"]),
                .unsafeFlags(["-enable-actor-data-race-checks"], .when(configuration: .debug)),
                .unsafeFlags(["-module-alias", "SwiftUI=OmniUIAdwaita"]),
                .unsafeFlags(["-module-alias", "SwiftData=OmniSwiftData"]),
            ]
        ),
        .executableTarget(
            name: "OmniWebKitAdwaitaSmoke",
            dependencies: ["OmniUIAdwaita", "OmniWebKit"],
            swiftSettings: [
                .unsafeFlags(["-warn-concurrency", "-strict-concurrency=complete"]),
                .unsafeFlags(["-enable-actor-data-race-checks"], .when(configuration: .debug)),
            ]
        ),
        .executableTarget(
            name: "KitchenSinkAttractorRunner",
            dependencies: ["TheAgentWorkerKit"],
            path: "Sources/KitchenSinkAttractorRunner",
            swiftSettings: commonSwiftSettings
        ),
        .executableTarget(
            name: "AttractorCLI",
            dependencies: ["OmniAIAttractor"],
            path: "Sources/AttractorCLI",
            swiftSettings: commonSwiftSettings
        ),
        .executableTarget(
            name: "OmniAICode",
            dependencies: [
                "OmniAIAgent", "OmniAICore", "OmniMCP",
            ],
            path: "Sources/OmniAICode",
            swiftSettings: commonSwiftSettings
        ),
        .target(
            name: "TheAgentWorkerKit",
            dependencies: [
                "OmniAICore",
                "OmniACP",
                "OmniACPModel",
                "OmniAIAttractor",
                "OmniAgentMesh",
                "OmniMCP",
                "OmniSkills",
            ],
            path: "Sources/TheAgentWorker",
            exclude: ["main.swift"],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .executableTarget(
            name: "TheAgentWorkerCLI",
            dependencies: ["TheAgentWorkerKit"],
            path: "Sources/TheAgentWorker",
            exclude: [
                "ACP",
                "Attractor",
                "LocalTaskExecutor.swift",
                "MCP",
                "Review",
                "Scenarios",
                "Subagents",
                "TaskStreams",
                "WorkerCapabilities.swift",
                "WorkerDaemon.swift",
                "WorkerExecutorFactory.swift",
            ],
            sources: ["main.swift"],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "OmniAgentDeliveryCore",
            dependencies: [
                "OmniAgentMesh",
            ],
            path: "Sources/OmniAgentDeliveryCore",
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "TheAgentControlPlaneKit",
            dependencies: [
                "OmniAIAgent",
                "OmniAICore",
                "OmniAgentMesh",
                "OmniAgentDeliveryCore",
                "OmniSkills",
                "TheAgentWorkerKit",
                .product(name: "SwiftMail", package: "SwiftMailStub"),
            ],
            path: "Sources/TheAgentControlPlane",
            exclude: ["main.swift"],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "TheAgentIngress",
            dependencies: [
                "OmniAgentMesh",
                "TheAgentControlPlaneKit",
                .product(name: "NIOCore", package: "swift-nio"),
                .product(name: "NIOHTTP1", package: "swift-nio"),
                .product(name: "NIOPosix", package: "swift-nio"),
            ],
            path: "Sources/TheAgentIngress",
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "TheAgentTelegram",
            dependencies: [
                "TheAgentIngress",
                "OmniAgentMesh",
            ],
            path: "Sources/TheAgentTelegram",
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "TheAgentImessage",
            dependencies: imessageTargetDependencies,
            path: "Sources/TheAgentImessage",
            swiftSettings: swift6CommonSwiftSettings
        ),
        .executableTarget(
            name: "TheAgentControlPlaneCLI",
            dependencies: ["TheAgentControlPlaneKit", "TheAgentIngress", "TheAgentTelegram", "TheAgentImessage"],
            path: "Sources/TheAgentControlPlane",
            exclude: [
                "Changes",
                "DAV",
                "Diagnostics",
                "Email",
                "Experiments",
                "Interaction",
                "Memory",
                "Missions",
                "NotificationInbox.swift",
                "Onboarding",
                "Policy",
                "Registry",
                "Routing",
                "Runtime",
                "RootAgentRuntime.swift",
                "RootAgentToolbox.swift",
                "RootOrchestratorProfile.swift",
                "ChannelActionRegistry.swift",
                "RootAgentServer.swift",
                "RootConversation.swift",
                "Scheduler",
                "Skills",
                "Supervision",
            ],
            sources: ["main.swift"],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .executableTarget(
            name: "TheAgentSupervisor",
            dependencies: ["TheAgentControlPlaneKit", "TheAgentWorkerKit", "OmniAgentMesh"],
            path: "Sources/TheAgentSupervisor",
            swiftSettings: swift6CommonSwiftSettings
        ),
        .target(
            name: "OmniAgentDeployKit",
            dependencies: [
                "OmniAgentDeliveryCore",
                "OmniAgentMesh",
                "TheAgentControlPlaneKit",
                "TheAgentWorkerKit",
            ],
            path: "Sources/OmniAgentDeploy",
            exclude: ["main.swift"],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .executableTarget(
            name: "OmniAgentDeployCLI",
            dependencies: ["OmniAgentDeployKit"],
            path: "Sources/OmniAgentDeploy",
            exclude: ["ChangePipeline.swift"],
            sources: ["main.swift"],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .testTarget(
            name: "OmniVFSTests",
            dependencies: [
                "OmniVFS",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: commonSwiftSettings
        ),
        .testTarget(
            name: "OmniKitTests",
            dependencies: [
                "OmniKit",
                .product(name: "Testing", package: "swift-testing"),
            ]
        ),
        .testTarget(
            name: "OmniHTTPTests",
            dependencies: [
                "OmniHTTP",
                .product(name: "Testing", package: "swift-testing"),
            ]
        ),
        .testTarget(
            name: "OmniAICoreTests",
            dependencies: [
                "OmniAICore",
                .product(name: "Testing", package: "swift-testing"),
            ]
        ),
        .testTarget(
            name: "OmniMCPTests",
            dependencies: [
                "OmniMCP",
                "OmniHTTP",
                "OmniAICore",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: commonSwiftSettings
        ),
        .testTarget(
            name: "OmniAgentsSDKTests",
            dependencies: [
                "OmniAgentsSDK",
                "OmniSkills",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: commonSwiftSettings
        ),
        .testTarget(
            name: "OmniAgentMeshTests",
            dependencies: [
                "OmniAgentMesh",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .testTarget(
            name: "OmniSkillsTests",
            dependencies: [
                "OmniSkills",
                "OmniAgentMesh",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .testTarget(
            name: "OmniAIAgentTests",
            dependencies: [
                "OmniAIAgent",
                "OmniSkills",
                "OmniAICore",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: commonSwiftSettings
        ),
        .testTarget(
            name: "TheAgentWorkerTests",
            dependencies: [
                "TheAgentWorkerKit",
                "TheAgentControlPlaneKit",
                "OmniAgentMesh",
                "OmniSkills",
                "OmniACP",
                "OmniACPModel",
                "OmniAIAttractor",
                "OmniMCP",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .testTarget(
            name: "TheAgentControlPlaneTests",
            dependencies: [
                "OmniAgentDeliveryCore",
                "TheAgentControlPlaneKit",
                "TheAgentWorkerKit",
                "OmniAICore",
                "OmniAgentMesh",
                "OmniSkills",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .testTarget(
            name: "TheAgentIngressTests",
            dependencies: [
                "TheAgentIngress",
                "TheAgentTelegram",
                "TheAgentControlPlaneKit",
                "TheAgentWorkerKit",
                "OmniAICore",
                "OmniAgentMesh",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .testTarget(
            name: "OmniAgentDeployTests",
            dependencies: [
                "OmniAgentDeliveryCore",
                "OmniAgentDeployKit",
                "TheAgentControlPlaneKit",
                "TheAgentWorkerKit",
                "OmniAgentMesh",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .testTarget(
            name: "OmniAgentScenarioTests",
            dependencies: [
                "OmniAgentDeliveryCore",
                "OmniAgentDeployKit",
                "TheAgentControlPlaneKit",
                "TheAgentWorkerKit",
                "OmniAgentMesh",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .testTarget(
            name: "OmniACPModelTests",
            dependencies: [
                "OmniACPModel",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .testTarget(
            name: "OmniACPTests",
            dependencies: [
                "OmniACP",
                "OmniACPModel",
                "OmniHTTP",
                "OmniAICore",
                .product(name: "Testing", package: "swift-testing"),
            ],
            resources: [
                .process("GoldenTests"),
                .copy("Fixtures"),
            ],
            swiftSettings: swift6CommonSwiftSettings
        ),
        .testTarget(
            name: "OmniAIAttractorTests",
            dependencies: [
                "OmniAIAttractor",
                "OmniAICore",
                "OmniAIAgent",
                "OmniACP",
                "OmniACPModel",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: commonSwiftSettings
        ),
        .testTarget(
            name: "OmniUICoreTests",
            dependencies: [
                "OmniUICore",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: uiCompatibilitySwiftSettings
        ),
        .testTarget(
            name: "OmniWebKitTests",
            dependencies: [
                "OmniWebKit",
                "OmniUICore",
            ],
            swiftSettings: commonSwiftSettings
        ),
        .testTarget(
            name: "OmniDarwinTests",
            dependencies: [
                "OmniDarwin",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: commonSwiftSettings
        ),
        .testTarget(
            name: "OmniSwiftDataTests",
            dependencies: [
                "OmniSwiftData",
                "OmniUICore",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: commonSwiftSettings
        ),
        .testTarget(
            name: "OmniUIAdwaitaRendererTests",
            dependencies: [
                "OmniUIAdwaitaRenderer",
                .product(name: "Testing", package: "swift-testing"),
            ],
            swiftSettings: commonSwiftSettings
        ),
    ]),
    swiftLanguageModes: [.v6]
)
