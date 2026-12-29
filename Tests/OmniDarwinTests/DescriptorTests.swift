import Glibc
import OmniDarwin
import Testing

@Test func closedPipeReportsEPIPEWithoutChangingOtherDescriptors() throws {
    var descriptors: [Int32] = [-1, -1]
    try #require(Glibc.pipe(&descriptors) == 0)
    let writer = descriptors[1]
    defer { _ = OmniDarwin.close(writer) }
    #expect(fcntl(writer, F_GETNOSIGPIPE) == 0)
    #expect(fcntl(writer, F_SETNOSIGPIPE, 1) == 0)
    #expect(fcntl(writer, F_GETNOSIGPIPE) == 1)
    #expect(fcntl(descriptors[0], F_GETNOSIGPIPE) == 0)
    _ = Glibc.close(descriptors[0])
    var byte: UInt8 = 1
    let result = OmniDarwin.write(writer, &byte, 1)
    let code = errno
    #expect(result == -1)
    #expect(code == EPIPE)
    #expect(fcntl(writer, F_SETNOSIGPIPE, 0) == 0)
    #expect(fcntl(writer, F_GETNOSIGPIPE) == 0)
}

@Test func invalidDescriptorRejectsSignalPolicy() {
    #expect(fcntl(-1, F_GETNOSIGPIPE) == -1)
    #expect(fcntl(-1, F_SETNOSIGPIPE, 1) == -1)
}
