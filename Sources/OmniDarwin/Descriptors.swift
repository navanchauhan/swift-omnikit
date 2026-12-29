#if os(Linux)
import CDarwinPOSIX
import Foundation
import Glibc

// Distinct command types prevent Darwin-only commands from reaching Linux
// fcntl as unrelated numeric operations (in particular F_DUPFD).
public enum GetNoSigPipe: Sendable { case get }
public enum SetNoSigPipe: Sendable { case set }
public let F_GETNOSIGPIPE = GetNoSigPipe.get
public let F_SETNOSIGPIPE = SetNoSigPipe.set

final class DescriptorSignalPolicy: @unchecked Sendable {
    private let lock = NSLock()
    private var protected: [Int32: (dev_t, ino_t)] = [:]

    func clear(_ fd: Int32) {
        lock.withLock { protected[fd] = nil }
    }

    func update(_ fd: Int32, enabled: Bool? = nil) -> Int32 {
        lock.withLock {
            var info = Glibc.stat()
            guard fstat(fd, &info) == 0 else { return -1 }
            let identity = (info.st_dev, info.st_ino)
            if let enabled {
                protected[fd] = enabled ? identity : nil
                return 0
            }
            guard let old = protected[fd] else { return 0 }
            if old == identity { return 1 }
            protected[fd] = nil
            return 0
        }
    }

    func isProtected(_ fd: Int32) -> Bool {
        lock.withLock { protected[fd] != nil } && update(fd) == 1
    }
}

let signalPolicy = DescriptorSignalPolicy()

public func fcntl(_ fd: Int32, _ command: GetNoSigPipe) -> Int32 {
    signalPolicy.update(fd)
}

public func fcntl(_ fd: Int32, _ command: SetNoSigPipe, _ value: Int32) -> Int32 {
    signalPolicy.update(fd, enabled: value != 0)
}

func writeWithSignalPolicy(_ fd: Int32, _ buffer: UnsafeRawPointer?, _ count: Int) -> Int {
    signalPolicy.isProtected(fd)
        ? omni_write_without_sigpipe(fd, buffer, count)
        : Glibc.write(fd, buffer, count)
}

public func shutdown(_ fd: Int32, _ how: Int) -> Int32 {
    Glibc.shutdown(fd, Int32(how))
}
#endif
