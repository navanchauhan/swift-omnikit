import Foundation
import SwiftUI

public enum KeyboardShortcuts {
    public struct Key: Hashable, Sendable, RawRepresentable, ExpressibleByStringLiteral {
        public var rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }

        public init(stringLiteral value: StringLiteralType) {
            self.rawValue = value
        }

        public static let one = Key(rawValue: "1")
        public static let two = Key(rawValue: "2")
        public static let three = Key(rawValue: "3")
        public static let four = Key(rawValue: "4")
        public static let five = Key(rawValue: "5")
        public static let six = Key(rawValue: "6")
        public static let seven = Key(rawValue: "7")
        public static let eight = Key(rawValue: "8")
        public static let nine = Key(rawValue: "9")
        public static let s = Key(rawValue: "s")
        public static let p = Key(rawValue: "p")
        public static let t = Key(rawValue: "t")
        public static let w = Key(rawValue: "w")
        public static let n = Key(rawValue: "n")
        public static let b = Key(rawValue: "b")
        public static let k = Key(rawValue: "k")
        public static let tab = Key(rawValue: "tab")
        public static let equal = Key(rawValue: "=")
        public static let minus = Key(rawValue: "-")
        public static let leftBracket = Key(rawValue: "[")
        public static let rightBracket = Key(rawValue: "]")
    }

    public struct Modifiers: OptionSet, Hashable, Sendable {
        public let rawValue: Int

        public init(rawValue: Int) {
            self.rawValue = rawValue
        }

        public static let command = Modifiers(rawValue: 1 << 0)
        public static let option = Modifiers(rawValue: 1 << 1)
        public static let shift = Modifiers(rawValue: 1 << 2)
        public static let control = Modifiers(rawValue: 1 << 3)
    }

    public struct Shortcut: Hashable, Sendable {
        public var key: Key
        public var modifiers: Modifiers

        public init(_ key: Key, modifiers: Modifiers = []) {
            self.key = key
            self.modifiers = modifiers
        }
    }

    public struct Name: Hashable, Sendable, RawRepresentable, ExpressibleByStringLiteral {
        public var rawValue: String
        public var defaultShortcut: Shortcut?

        public init(_ rawValue: String, default defaultShortcut: Shortcut? = nil) {
            self.rawValue = rawValue
            self.defaultShortcut = defaultShortcut
        }

        public init(rawValue: String) {
            self.rawValue = rawValue
            self.defaultShortcut = nil
        }

        public init(stringLiteral value: StringLiteralType) {
            self.rawValue = value
            self.defaultShortcut = nil
        }
    }

    public static var isEnabled = false

    /// Returns the configured shortcut when available. Linux does not install
    /// a global event monitor, so the compatibility layer exposes the declared
    /// default rather than attempting to read platform-specific preferences.
    public static func getShortcut(for name: Name) -> Shortcut? {
        name.defaultShortcut
    }

    public static func onKeyDown(for name: Name, action: @escaping () -> Void) {
        _ = name
        _ = action
    }

    public struct Recorder: View {
        public let name: Name

        public init(for name: Name) {
            self.name = name
        }

        public var body: some View {
            Text("Unavailable")
        }
    }
}
