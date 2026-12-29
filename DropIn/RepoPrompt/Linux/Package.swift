// swift-tools-version: 6.2
import Foundation
import PackageDescription

let packageRoot = URL(fileURLWithPath: #filePath).deletingLastPathComponent().path
let environment = ProcessInfo.processInfo.environment
let sentryEnabled = environment["REPOPROMPT_ENABLE_SENTRY"] == "1"
let benchmarkTestsEnabled = environment["RPCE_ENABLE_BENCHMARK_TESTS"] == "1"

#if os(Linux)
let platformDependencies: [Package.Dependency] = [
    .package(path: "../swift-omnikit"),
    .package(path: "Vendor/SwiftOpenAI"),
    .package(url: "https://github.com/apple/swift-crypto.git", exact: "4.5.0")
]
let linuxPlatformSwiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("InferIsolatedConformances"),
    .unsafeFlags(["-module-alias", "SwiftUI=OmniUIAdwaita"]),
    .unsafeFlags(["-module-alias", "Darwin=OmniDarwin"]),
    .unsafeFlags(["-module-alias", "CryptoKit=Crypto"]),
    .unsafeFlags(["-Xfrontend", "-import-module", "-Xfrontend", "FoundationNetworking"]),
    .unsafeFlags(["-Xfrontend", "-import-module", "-Xfrontend", "CoreFoundation"]),
    .unsafeFlags(["-Xfrontend", "-import-module", "-Xfrontend", "FoundationXML"]),
    .unsafeFlags(["-Xfrontend", "-solver-expression-time-threshold=120000"])
]
let linuxAppModuleImports: [SwiftSetting] = [
    .unsafeFlags(["-Xfrontend", "-import-module", "-Xfrontend", "Combine"]),
    .unsafeFlags(["-Xfrontend", "-import-module", "-Xfrontend", "OmniFoundationExtras"]),
    .unsafeFlags(["-Xfrontend", "-import-module", "-Xfrontend", "RepoPromptC"]),
    .unsafeFlags(["-Xfrontend", "-import-module", "-Xfrontend", "CSwiftPCRE2"])
]
let platformTargets: [Target] = [
    .target(name: "KeyboardShortcuts", dependencies: [.product(name: "OmniUIAdwaita", package: "swift-omnikit")], path: "Compatibility/KeyboardShortcuts", swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-module-alias", "SwiftUI=OmniUIAdwaita"])]),
    .target(name: "MarkdownUI", dependencies: [.product(name: "OmniUIAdwaita", package: "swift-omnikit")], path: "Compatibility/MarkdownUI", swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-module-alias", "SwiftUI=OmniUIAdwaita"])]),
    .target(name: "Ontology", path: "Compatibility/Ontology", swiftSettings: [.swiftLanguageMode(.v5)]),
    .target(name: "Cocoa", dependencies: [.product(name: "AppKit", package: "swift-omnikit")], path: "Compatibility/Cocoa", swiftSettings: [.swiftLanguageMode(.v5)]),
    .target(name: "MachO", path: "Compatibility/MachO", swiftSettings: [.swiftLanguageMode(.v5)]),
    .target(name: "UserNotifications", path: "Compatibility/UserNotifications", swiftSettings: [.swiftLanguageMode(.v5)]),
    .target(name: "os", path: "Compatibility/os", publicHeadersPath: "include"),
    .target(name: "CoreServices", dependencies: [.product(name: "CoreFoundation", package: "swift-omnikit")], path: "Compatibility/CoreServices", swiftSettings: [.swiftLanguageMode(.v5)])
]
let platformAppDependencies: [Target.Dependency] = [
    "KeyboardShortcuts", "MarkdownUI", "Ontology", "Cocoa", "CoreServices", "MachO", "UserNotifications", "os",
    .product(name: "OmniUICore", package: "swift-omnikit"), .product(name: "OmniUIAdwaita", package: "swift-omnikit"),
    .product(name: "AppKit", package: "swift-omnikit"), .product(name: "Combine", package: "swift-omnikit"),
    .product(name: "CoreGraphics", package: "swift-omnikit"), .product(name: "QuartzCore", package: "swift-omnikit"),
    .product(name: "CoreFoundation", package: "swift-omnikit"), .product(name: "ImageIO", package: "swift-omnikit"),
    .product(name: "Security", package: "swift-omnikit"), .product(name: "UniformTypeIdentifiers", package: "swift-omnikit"),
    .product(name: "OmniDarwin", package: "swift-omnikit"), .product(name: "OmniFoundationExtras", package: "swift-omnikit"),
    .product(name: "Sparkle", package: "swift-omnikit"), .product(name: "OSLog", package: "swift-omnikit"),
    .product(name: "Crypto", package: "swift-crypto")
]
let platformCoreDependencies: [Target.Dependency] = [
    .product(name: "CoreFoundation", package: "swift-omnikit"),
    .product(name: "OmniFoundationExtras", package: "swift-omnikit"),
    .product(name: "Crypto", package: "swift-crypto"),
    .product(name: "OmniDarwin", package: "swift-omnikit"),
    .product(name: "OSLog", package: "swift-omnikit"),
    .product(name: "Security", package: "swift-omnikit")
]
#else
let platformDependencies: [Package.Dependency] = [
    .package(url: "https://github.com/sindresorhus/KeyboardShortcuts.git", exact: "2.3.0"),
    .package(url: "https://github.com/gonzalezreal/swift-markdown-ui", exact: "2.4.1"),
    .package(url: "https://github.com/loopwork-ai/ontology.git", exact: "0.6.0"),
    .package(url: "https://github.com/getsentry/sentry-cocoa", exact: "9.17.1"),
    .package(url: "https://github.com/repoprompt/SwiftOpenAI", revision: "1211782eb337e7968124448a20d9260df1952012")
]
let platformTargets: [Target] = [.binaryTarget(name: "Sparkle", path: "Vendor/Sparkle/Sparkle.xcframework")]
let platformAppDependencies: [Target.Dependency] = [
    "Sparkle",
    .product(name: "KeyboardShortcuts", package: "KeyboardShortcuts"),
    .product(name: "MarkdownUI", package: "swift-markdown-ui"),
    .product(name: "Ontology", package: "ontology")
]
let linuxPlatformSwiftSettings: [SwiftSetting] = []
let linuxAppModuleImports: [SwiftSetting] = []
let platformCoreDependencies: [Target.Dependency] = []
#endif

var packageDependencies: [Package.Dependency] = [
    .package(url: "https://github.com/apple/swift-log.git", exact: "1.6.3"),
    .package(url: "https://github.com/swiftlang/swift-markdown", exact: "0.6.0"),
    .package(url: "https://github.com/swift-server/swift-service-lifecycle.git", exact: "2.8.0"),
    .package(url: "https://github.com/apple/swift-system.git", exact: "1.6.4"),
    .package(url: "https://github.com/repoprompt/swift-sdk.git", revision: "85dec2fc7a27252bc33dc7728be6af6b3bd398c0"),
    .package(url: "https://github.com/repoprompt/swift-tree-sitter.git", revision: "a778ef4fb7f0d3ad00185f42ce83c688373c4361"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-c", exact: "0.24.2"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-go", exact: "0.25.0"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-java", exact: "0.23.5"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-javascript", exact: "0.25.0"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-python", exact: "0.25.0"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-rust", exact: "0.24.2"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-typescript", exact: "0.23.2"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-ruby", exact: "0.23.1"),
    .package(url: "https://github.com/alex-pinkus/tree-sitter-swift", exact: "0.7.3-with-generated-files"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-c-sharp.git", exact: "0.23.5"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-cpp", exact: "0.23.4"),
    .package(url: "https://github.com/tree-sitter/tree-sitter-php.git", exact: "0.24.2"),
    .package(url: "https://github.com/jamesrochabrun/SwiftAnthropic", revision: "b7d030cd7453f314c780f5492385f73d704cbd5d"),
    .package(path: "Vendor/UniversalCharsetDetection"),
    .package(url: "https://github.com/loopwork-ai/JSONSchema.git", exact: "1.3.0"),
    .package(path: "Packages/RepoPromptAgentProviders")
] + platformDependencies

var repoPromptAppDependencies: [Target.Dependency] = ["RepoPromptDomainRuntime", "RepoPromptCodeMapCore", "RepoPromptRegexCore", "RepoPromptWorkspaceCore", "RepoPromptShared", "RepoPromptC", "CSwiftPCRE2"] + platformAppDependencies + [
    .product(name: "Logging", package: "swift-log"), .product(name: "Markdown", package: "swift-markdown"), .product(name: "MCP", package: "swift-sdk"),
    .product(name: "SwiftAnthropic", package: "SwiftAnthropic"), .product(name: "SwiftOpenAI", package: "SwiftOpenAI"),
    .product(name: "UniversalCharsetDetection", package: "UniversalCharsetDetection"), .product(name: "Cuchardet", package: "UniversalCharsetDetection"),
    .product(name: "JSONSchema", package: "JSONSchema"), .product(name: "RepoPromptClaudeCompatibleProvider", package: "RepoPromptAgentProviders")
]
#if os(Linux)
var repoPromptAppSwiftSettings: [SwiftSetting] = [.swiftLanguageMode(.v5), .define("DEBUG", .when(configuration: .debug)), .enableUpcomingFeature("BareSlashRegexLiterals")] + linuxPlatformSwiftSettings + linuxAppModuleImports
#else
var repoPromptAppSwiftSettings: [SwiftSetting] = [.define("DEBUG", .when(configuration: .debug)), .enableUpcomingFeature("BareSlashRegexLiterals"), .unsafeFlags(["-import-objc-header", "\(packageRoot)/Sources/RepoPrompt/Support/RepoPrompt-Bridging-Header.h", "-disable-bridging-pch"])]
#endif
var repoPromptTestDependencies: [Target.Dependency] = ["RepoPromptApp", "RepoPromptDomainRuntime", "RepoPromptCodeMapCore", "RepoPromptMCP", "RepoPromptShared", .product(name: "Markdown", package: "swift-markdown")]
var repoPromptTestSwiftSettings: [SwiftSetting] = [.define("DEBUG", .when(configuration: .debug))]
var repoPromptCodeMapTestSwiftSettings: [SwiftSetting] = [.define("DEBUG", .when(configuration: .debug))]
#if !os(Linux)
if sentryEnabled {
    let sentryDependency = Target.Dependency.product(name: "Sentry", package: "sentry-cocoa")
    repoPromptAppDependencies.append(sentryDependency); repoPromptAppSwiftSettings.append(.define("REPOPROMPT_SENTRY_ENABLED")); repoPromptTestDependencies.append(sentryDependency); repoPromptTestSwiftSettings.append(.define("REPOPROMPT_SENTRY_ENABLED"))
}
#endif
if benchmarkTestsEnabled { repoPromptTestSwiftSettings.append(.define("RPCE_BENCHMARK_TESTS")); repoPromptCodeMapTestSwiftSettings.append(.define("RPCE_BENCHMARK_TESTS")) }

let swift6LanguageMode: [SwiftSetting] = [.swiftLanguageMode(.v6)]
let coreSwiftSettings = swift6LanguageMode + linuxPlatformSwiftSettings
let sharedSwiftSettings = swift6LanguageMode + linuxPlatformSwiftSettings + [.define("DEBUG", .when(configuration: .debug))]
#if os(Linux)
let workspaceCoreSwiftSettings: [SwiftSetting] = []
let mcpSwiftSettings = [.swiftLanguageMode(.v5)] + linuxPlatformSwiftSettings + [.define("DEBUG", .when(configuration: .debug))]
#else
let workspaceCoreSwiftSettings: [SwiftSetting] = []
let mcpSwiftSettings: [SwiftSetting] = [.define("DEBUG", .when(configuration: .debug))]
#endif
let package = Package(
    name: "RepoPromptCE",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "RepoPrompt", targets: ["RepoPrompt"]), .executable(name: "repoprompt-mcp", targets: ["RepoPromptMCP"])],
    dependencies: packageDependencies,
    targets: [
        .executableTarget(name: "RepoPrompt", dependencies: ["RepoPromptApp"], path: "Sources/RepoPromptExecutable"),
        .target(name: "RepoPromptDomainRuntime", dependencies: ["RepoPromptShared", "RepoPromptC", "RepoPromptCodeMapCore", .product(name: "Logging", package: "swift-log"), .product(name: "MCP", package: "swift-sdk")] + platformCoreDependencies, path: "Sources/RepoPromptDomainRuntime", swiftSettings: sharedSwiftSettings),
        .target(name: "RepoPromptWorkspaceCore", path: "Sources/RepoPromptWorkspaceCore", swiftSettings: workspaceCoreSwiftSettings),
        .target(name: "RepoPromptRegexCore", dependencies: ["CSwiftPCRE2"] + platformCoreDependencies, path: "Sources/RepoPromptRegexCore", swiftSettings: coreSwiftSettings),
        .target(name: "RepoPromptCodeMapCore", dependencies: ["RepoPromptRegexCore", "TreeSitterScannerSupport", .product(name: "SwiftTreeSitter", package: "swift-tree-sitter"), .product(name: "TreeSitterC", package: "tree-sitter-c"), .product(name: "TreeSitterGo", package: "tree-sitter-go"), .product(name: "TreeSitterJava", package: "tree-sitter-java"), .product(name: "TreeSitterJavaScript", package: "tree-sitter-javascript"), .product(name: "TreeSitterPython", package: "tree-sitter-python"), .product(name: "TreeSitterRust", package: "tree-sitter-rust"), .product(name: "TreeSitterTypeScript", package: "tree-sitter-typescript"), .product(name: "TreeSitterRuby", package: "tree-sitter-ruby"), .product(name: "TreeSitterSwift", package: "tree-sitter-swift"), .product(name: "TreeSitterCSharp", package: "tree-sitter-c-sharp"), .product(name: "TreeSitterCPP", package: "tree-sitter-cpp"), .product(name: "TreeSitterPHP", package: "tree-sitter-php")] + platformCoreDependencies, path: "Sources/RepoPromptCodeMapCore", swiftSettings: coreSwiftSettings + [.define("DEBUG", .when(configuration: .debug))]),
        .target(name: "RepoPromptApp", dependencies: repoPromptAppDependencies, path: "Sources/RepoPrompt", swiftSettings: repoPromptAppSwiftSettings),
        .executableTarget(name: "RepoPromptMCP", dependencies: ["RepoPromptShared", "RepoPromptDomainRuntime", "RepoPromptCodeMapCore", "RepoPromptC", .product(name: "Logging", package: "swift-log"), .product(name: "MCP", package: "swift-sdk"), .product(name: "ServiceLifecycle", package: "swift-service-lifecycle"), .product(name: "SystemPackage", package: "swift-system")] + platformCoreDependencies, path: "Sources/RepoPromptMCP", swiftSettings: mcpSwiftSettings),
        .target(name: "RepoPromptShared", dependencies: platformCoreDependencies, path: "Sources/RepoPromptShared", swiftSettings: [.swiftLanguageMode(.v5), .unsafeFlags(["-Xfrontend", "-import-module", "-Xfrontend", "Glibc"])] + linuxPlatformSwiftSettings),
        .target(name: "CSwiftPCRE2", path: "Sources/CSwiftPCRE2", exclude: ["deps/sljit/sljit_src/sljitNativeARM_64.c", "deps/sljit/sljit_src/sljitSerialize.c", "deps/sljit/sljit_src/sljitUtils.c", "deps/sljit/sljit_src/sljitNativeX86_common.c", "deps/sljit/sljit_src/sljitNativeX86_64.c", "deps/sljit/sljit_src/sljitNativeX86_32.c", "deps/sljit/sljit_src/allocator_src/sljitWXExecAllocatorPosix.c", "deps/sljit/sljit_src/allocator_src/sljitProtExecAllocatorPosix.c", "deps/sljit/sljit_src/allocator_src/sljitExecAllocatorPosix.c", "deps/sljit/sljit_src/allocator_src/sljitExecAllocatorCore.c", "deps/sljit/sljit_src/allocator_src/sljitExecAllocatorApple.c"], publicHeadersPath: "include", cSettings: [.headerSearchPath("include"), .headerSearchPath("src"), .define("PCRE2_CODE_UNIT_WIDTH", to: "8"), .define("HAVE_CONFIG_H")]),
        .target(name: "RepoPromptC", path: "Sources/RepoPromptC", publicHeadersPath: "include", cSettings: [.headerSearchPath("include")]),
        .target(name: "TreeSitterScannerSupport", path: "Sources/TreeSitterScannerSupport", sources: ["src/javascript/scanner.c", "src/python/scanner.c"], publicHeadersPath: "include"),
        .testTarget(name: "RepoPromptDomainRuntimeTests", dependencies: ["RepoPromptDomainRuntime", .product(name: "MCP", package: "swift-sdk")], path: "Tests/RepoPromptDomainRuntimeTests", swiftSettings: swift6LanguageMode),
        .testTarget(name: "RepoPromptWorkspaceCoreTests", dependencies: ["RepoPromptWorkspaceCore"], path: "Tests/RepoPromptWorkspaceCoreTests"),
        .testTarget(name: "RepoPromptRegexCoreTests", dependencies: ["RepoPromptRegexCore"], path: "Tests/RepoPromptRegexCoreTests", swiftSettings: swift6LanguageMode),
        .testTarget(name: "RepoPromptCodeMapCoreTests", dependencies: ["RepoPromptCodeMapCore"], path: "Tests/RepoPromptCodeMapCoreTests", resources: [.copy("Fixtures"), .copy("Goldens")], swiftSettings: swift6LanguageMode + repoPromptCodeMapTestSwiftSettings),
        .testTarget(name: "RepoPromptTests", dependencies: repoPromptTestDependencies, path: "Tests/RepoPromptTests", swiftSettings: repoPromptTestSwiftSettings)
    ] + platformTargets,
    swiftLanguageModes: [.v5]
)
