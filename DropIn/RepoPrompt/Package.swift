// swift-tools-version: 6.2
import PackageDescription

let foundation: [SwiftSetting] = [
    .swiftLanguageMode(.v5),
    .unsafeFlags(["-Xfrontend", "-import-module", "-Xfrontend", "CoreFoundation"])
]
let provider = "Upstream/Packages/RepoPromptAgentProviders"
let package = Package(
    name: "RepoPromptLinuxComponents",
    dependencies: [
        .package(url: "https://github.com/apple/swift-crypto.git", exact: "4.5.1")
    ],
    targets: [
        .target(name: "CDarwinPOSIX", path: "CDarwinPOSIX"),
        .target(name: "OmniDarwin", dependencies: ["CDarwinPOSIX"], path: "OmniDarwin"),
        .target(
            name: "RepoPromptShared",
            dependencies: ["OmniDarwin", .product(name: "Crypto", package: "swift-crypto")],
            path: "Upstream/Sources/RepoPromptShared",
            swiftSettings: foundation + [
                .unsafeFlags(["-module-alias", "Darwin=OmniDarwin", "-module-alias", "CryptoKit=Crypto"]),
                .unsafeFlags(["-Xfrontend", "-import-module", "-Xfrontend", "Glibc"])
            ]
        ),
        .target(name: "RepoPromptWorkspaceCore", path: "Upstream/Sources/RepoPromptWorkspaceCore"),
        .target(
            name: "CSwiftPCRE2", path: "Upstream/Sources/CSwiftPCRE2",
            exclude: ["deps/sljit/sljit_src"], publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("include"), .headerSearchPath("src"),
                .define("PCRE2_CODE_UNIT_WIDTH", to: "8"), .define("HAVE_CONFIG_H")
            ]
        ),
        .target(
            name: "RepoPromptRegexCore", dependencies: ["CSwiftPCRE2"],
            path: "Upstream/Sources/RepoPromptRegexCore"
        ),
        .target(
            name: "RepoPromptClaudeCompatibleProvider",
            path: "\(provider)/Sources/RepoPromptClaudeCompatibleProvider", swiftSettings: foundation
        ),
        .testTarget(
            name: "RepoPromptClaudeCompatibleProviderTests", dependencies: ["RepoPromptClaudeCompatibleProvider"],
            path: "\(provider)/Tests/RepoPromptClaudeCompatibleProviderTests", swiftSettings: foundation
        ),
        .testTarget(
            name: "RepoPromptWorkspaceCoreTests", dependencies: ["RepoPromptWorkspaceCore"],
            path: "Upstream/Tests/RepoPromptWorkspaceCoreTests"
        ),
        .testTarget(
            name: "RepoPromptRegexCoreTests", dependencies: ["RepoPromptRegexCore"],
            path: "Upstream/Tests/RepoPromptRegexCoreTests"
        )
    ]
)
