#if os(Linux)
import Foundation
import Glibc
import OmniDarwin
import Testing

@Test func spawnActionsChangeOnlyTheChildDirectoryAndRouteOutput() throws {
    let original = FileManager.default.currentDirectoryPath
    let temporary = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: temporary) }

    var actions: posix_spawn_file_actions_t?
    var attributes: posix_spawnattr_t?
    try #require(posix_spawn_file_actions_init(&actions) == 0)
    defer { posix_spawn_file_actions_destroy(&actions) }
    try #require(posix_spawnattr_init(&attributes) == 0)
    defer { posix_spawnattr_destroy(&attributes) }
    let output = Pipe()
    try #require(posix_spawn_file_actions_addchdir_np(&actions, temporary.path) == 0)
    try #require(posix_spawn_file_actions_adddup2(&actions, output.fileHandleForWriting.fileDescriptor, STDOUT_FILENO) == 0)
    try #require(posix_spawn_file_actions_addclose(&actions, output.fileHandleForReading.fileDescriptor) == 0)
    try #require(posix_spawnattr_setpgroup(&attributes, 0) == 0)
    try #require(posix_spawnattr_setflags(&attributes, Int16(POSIX_SPAWN_SETPGROUP)) == 0)
    var pid: pid_t = 0
    let name = strdup("pwd")
    defer { free(name) }
    try #require(posix_spawnp(&pid, "/bin/pwd", &actions, &attributes, [name, nil], [nil]) == 0)
    try output.fileHandleForWriting.close()
    var status: Int32 = 0
    let result = Glibc.waitpid(pid, &status, 0)
    #expect(result == pid)
    #expect(status == 0)
    let data = try #require(try output.fileHandleForReading.readToEnd())
    #expect(String(decoding: data, as: UTF8.self) == temporary.path + "\n")
    #expect(FileManager.default.currentDirectoryPath == original)
}

@Test func uninitializedSpawnStorageIsRejected() {
    var attributes: posix_spawnattr_t?
    var actions: posix_spawn_file_actions_t?
    #expect(posix_spawn_file_actions_addclose(&actions, 1) == EINVAL)
    #expect(posix_spawnattr_setpgroup(&attributes, 0) == EINVAL)
}
#endif
