#if os(Linux)
import Foundation
import OmniUICore
import Testing

@Test func appStoragePreservesRemoteAddressesAndLocalPaths() throws {
    let suite = "OmniKit.URLTests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    let remote = try #require(URL(string: "gopher://127.0.0.1:7071/notes%20folder?tag=swift"))
    let local = URL(fileURLWithPath: "/tmp/notes folder")
    let home = AppStorage(wrappedValue: local, "home", store: defaults)
    home.wrappedValue = remote
    #expect(URL._read(from: defaults, key: "home") == remote)
    home.wrappedValue = local
    #expect(URL._read(from: defaults, key: "home") == local)
}
#endif
