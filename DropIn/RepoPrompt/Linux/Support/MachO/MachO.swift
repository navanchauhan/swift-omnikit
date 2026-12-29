import Foundation

public func _dyld_image_count() -> UInt32 {
    0
}

public func _dyld_get_image_name(_ imageIndex: UInt32) -> UnsafePointer<CChar>? {
    _ = imageIndex
    return nil
}
