#if os(Linux)
import Glibc
import CDarwinPOSIX

// Darwin callers store optional handles. Keep the initialized glibc values
// in that storage, including any allocations owned by the file actions.
public func posix_spawn_file_actions_init(_ actions: inout posix_spawn_file_actions_t?) -> Int32 {
    var value = posix_spawn_file_actions_t()
    let result = Glibc.posix_spawn_file_actions_init(&value)
    if result == 0 { actions = value }
    return result
}

@discardableResult
public func posix_spawn_file_actions_destroy(_ actions: inout posix_spawn_file_actions_t?) -> Int32 {
    guard actions != nil else { return EINVAL }
    let result = Glibc.posix_spawn_file_actions_destroy(&actions!)
    actions = nil
    return result
}

public func posix_spawn_file_actions_adddup2(
    _ actions: inout posix_spawn_file_actions_t?, _ from: Int32, _ to: Int32
) -> Int32 {
    guard actions != nil else { return EINVAL }
    return Glibc.posix_spawn_file_actions_adddup2(&actions!, from, to)
}

public func posix_spawn_file_actions_addchdir_np(
    _ actions: inout posix_spawn_file_actions_t?, _ directory: UnsafePointer<CChar>
) -> Int32 {
    guard actions != nil else { return EINVAL }
    return omni_spawn_add_chdir(&actions!, directory)
}

public func posix_spawn_file_actions_addclose(_ actions: inout posix_spawn_file_actions_t?, _ fd: Int32) -> Int32 {
    guard actions != nil else { return EINVAL }
    return Glibc.posix_spawn_file_actions_addclose(&actions!, fd)
}

public func posix_spawnattr_init(_ attributes: inout posix_spawnattr_t?) -> Int32 {
    var value = posix_spawnattr_t()
    let result = Glibc.posix_spawnattr_init(&value)
    if result == 0 { attributes = value }
    return result
}

@discardableResult
public func posix_spawnattr_destroy(_ attributes: inout posix_spawnattr_t?) -> Int32 {
    guard attributes != nil else { return EINVAL }
    let result = Glibc.posix_spawnattr_destroy(&attributes!)
    attributes = nil
    return result
}

public func posix_spawnattr_getflags(_ attributes: inout posix_spawnattr_t?, _ flags: inout Int16) -> Int32 {
    guard attributes != nil else { return EINVAL }
    return Glibc.posix_spawnattr_getflags(&attributes!, &flags)
}

public func posix_spawnattr_setflags(_ attributes: inout posix_spawnattr_t?, _ flags: Int16) -> Int32 {
    guard attributes != nil else { return EINVAL }
    return Glibc.posix_spawnattr_setflags(&attributes!, flags)
}

public func posix_spawnattr_setsigdefault(_ attributes: inout posix_spawnattr_t?, _ signals: inout sigset_t) -> Int32 {
    guard attributes != nil else { return EINVAL }
    return Glibc.posix_spawnattr_setsigdefault(&attributes!, &signals)
}

public func posix_spawnattr_setsigmask(_ attributes: inout posix_spawnattr_t?, _ signals: inout sigset_t) -> Int32 {
    guard attributes != nil else { return EINVAL }
    return Glibc.posix_spawnattr_setsigmask(&attributes!, &signals)
}

public func posix_spawnattr_setpgroup(_ attributes: inout posix_spawnattr_t?, _ group: pid_t) -> Int32 {
    guard attributes != nil else { return EINVAL }
    return Glibc.posix_spawnattr_setpgroup(&attributes!, group)
}

public func posix_spawnp(
    _ pid: inout pid_t, _ command: UnsafePointer<CChar>,
    _ actions: inout posix_spawn_file_actions_t?, _ attributes: inout posix_spawnattr_t?,
    _ argv: UnsafePointer<UnsafeMutablePointer<CChar>?>,
    _ envp: UnsafePointer<UnsafeMutablePointer<CChar>?>
) -> Int32 {
    guard actions != nil, attributes != nil else { return EINVAL }
    return Glibc.posix_spawnp(&pid, command, &actions!, &attributes!, argv, envp)
}
#endif
