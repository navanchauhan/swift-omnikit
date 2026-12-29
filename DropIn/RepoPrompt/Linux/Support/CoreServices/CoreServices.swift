import Dispatch
import Foundation
import CoreFoundation

public typealias FSEventStreamEventFlags = UInt32
public typealias FSEventStreamEventId = UInt64
public typealias FSEventStreamCreateFlags = UInt32
public typealias FSEventStreamRef = OpaquePointer
public typealias FSEventStreamCallback = @convention(c) (
    ConstFSEventStreamRef,
    UnsafeMutableRawPointer?,
    Int,
    UnsafeMutableRawPointer,
    UnsafePointer<FSEventStreamEventFlags>,
    UnsafePointer<FSEventStreamEventId>
) -> Void
public typealias ConstFSEventStreamRef = OpaquePointer

public struct FSEventStreamContext {
    public var version: CFIndex
    public var info: UnsafeMutableRawPointer?
    public var retain: UnsafeRawPointer?
    public var release: UnsafeRawPointer?
    public var copyDescription: UnsafeRawPointer?

    public init(
        version: CFIndex,
        info: UnsafeMutableRawPointer?,
        retain: UnsafeRawPointer?,
        release: UnsafeRawPointer?,
        copyDescription: UnsafeRawPointer?
    ) {
        self.version = version
        self.info = info
        self.retain = retain
        self.release = release
        self.copyDescription = copyDescription
    }
}

public let kFSEventStreamCreateFlagUseCFTypes: FSEventStreamCreateFlags = 1 << 0
public let kFSEventStreamCreateFlagFileEvents: FSEventStreamCreateFlags = 1 << 1
public let kFSEventStreamCreateFlagNoDefer: FSEventStreamCreateFlags = 1 << 2
public let kFSEventStreamCreateFlagWatchRoot: FSEventStreamCreateFlags = 1 << 3
public let kFSEventStreamEventIdSinceNow: FSEventStreamEventId = UInt64.max

public let kFSEventStreamEventFlagMustScanSubDirs: FSEventStreamEventFlags = 1 << 0
public let kFSEventStreamEventFlagUserDropped: FSEventStreamEventFlags = 1 << 1
public let kFSEventStreamEventFlagKernelDropped: FSEventStreamEventFlags = 1 << 2
public let kFSEventStreamEventFlagRootChanged: FSEventStreamEventFlags = 1 << 3
public let kFSEventStreamEventFlagEventIdsWrapped: FSEventStreamEventFlags = 1 << 4
public let kFSEventStreamEventFlagHistoryDone: FSEventStreamEventFlags = 1 << 5
public let kFSEventStreamEventFlagItemCreated: FSEventStreamEventFlags = 1 << 8
public let kFSEventStreamEventFlagItemRemoved: FSEventStreamEventFlags = 1 << 9
public let kFSEventStreamEventFlagItemInodeMetaMod: FSEventStreamEventFlags = 1 << 10
public let kFSEventStreamEventFlagItemRenamed: FSEventStreamEventFlags = 1 << 11
public let kFSEventStreamEventFlagItemModified: FSEventStreamEventFlags = 1 << 12
public let kFSEventStreamEventFlagItemFinderInfoMod: FSEventStreamEventFlags = 1 << 13
public let kFSEventStreamEventFlagItemChangeOwner: FSEventStreamEventFlags = 1 << 14
public let kFSEventStreamEventFlagItemXattrMod: FSEventStreamEventFlags = 1 << 15
public let kFSEventStreamEventFlagItemIsFile: FSEventStreamEventFlags = 1 << 16
public let kFSEventStreamEventFlagItemIsDir: FSEventStreamEventFlags = 1 << 17
public let kFSEventStreamEventFlagItemIsSymlink: FSEventStreamEventFlags = 1 << 18

private final class FSEventStreamBox {
    var context: FSEventStreamContext

    init(context: FSEventStreamContext) {
        self.context = context
    }
}

public func FSEventStreamCreate(
    _ allocator: CFAllocator?,
    _ callback: FSEventStreamCallback,
    _ context: UnsafeMutablePointer<FSEventStreamContext>?,
    _ pathsToWatch: CFArray,
    _ sinceWhen: FSEventStreamEventId,
    _ latency: CFTimeInterval,
    _ flags: FSEventStreamCreateFlags
) -> FSEventStreamRef? {
    _ = allocator
    _ = callback
    _ = pathsToWatch
    _ = sinceWhen
    _ = latency
    _ = flags
    let box = FSEventStreamBox(context: context?.pointee ?? FSEventStreamContext(version: 0, info: nil, retain: nil, release: nil, copyDescription: nil))
    return OpaquePointer(Unmanaged.passRetained(box).toOpaque())
}

public func FSEventStreamSetDispatchQueue(_ stream: FSEventStreamRef, _ queue: DispatchQueue) {
    _ = stream
    _ = queue
}

public func FSEventStreamStart(_ stream: FSEventStreamRef) -> Bool {
    _ = stream
    return true
}

public func FSEventsGetCurrentEventId() -> FSEventStreamEventId {
    0
}

public func FSEventStreamGetLatestEventId(_ stream: FSEventStreamRef) -> FSEventStreamEventId {
    _ = stream
    return 0
}

public func FSEventStreamStop(_ stream: FSEventStreamRef) {
    _ = stream
}

public func FSEventStreamFlushSync(_ stream: FSEventStreamRef) {
    _ = stream
}

public func FSEventStreamInvalidate(_ stream: FSEventStreamRef) {
    _ = stream
}

public func FSEventStreamRelease(_ stream: FSEventStreamRef) {
    Unmanaged<FSEventStreamBox>.fromOpaque(UnsafeRawPointer(stream)).release()
}
