import SwiftUI

public struct Markdown: View {
    private let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
    }
}
