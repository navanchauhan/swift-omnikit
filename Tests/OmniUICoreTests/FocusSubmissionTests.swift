import OmniUICore
import Testing

@MainActor
@Test func returnSubmitsFocusedFieldInsideNestedModifiers() throws {
    final class Counter { var submits = 0 }
    struct AddressBar: View {
        @FocusState var focused: Bool
        let counter: Counter

        var body: some View {
            TextField("Address", text: .constant("localhost"))
                .focused($focused)
                .onSubmit { counter.submits += 1 }
        }
    }
    let counter = Counter()
    let runtime = _UIRuntime()
    _ = runtime.semanticSnapshot(AddressBar(counter: counter), size: _Size(width: 80, height: 10))
    runtime.focusNext()
    let action = try #require(runtime.focusedActionRawID())
    runtime.handleNativeKeyForRawActionID(action, keyKind: 7, codepoint: 0)
    #expect(counter.submits == 1)
}

@MainActor
@Test func semanticPopoverUsesNativeDialogSurface() {
    let runtime = _UIRuntime()
    let root = Text("Project").popover(isPresented: .constant(true), arrowEdge: .bottom) {
        Text("Workspace settings")
    }
    let snapshot = runtime.semanticSnapshot(root, size: _Size(width: 100, height: 40))
    func hasDialog(_ node: SemanticNode) -> Bool {
        if case .modifier(.background("adw-dialog")) = node.kind { return true }
        return node.children.contains(where: hasDialog)
    }
    #expect(hasDialog(snapshot.root))
}

@MainActor
@Test func nativeFocusPreservesPlainButtonLabel() throws {
    let runtime = _UIRuntime()
    let root = Button("Review") {}.buttonStyle(.plain)
    let size = _Size(width: 80, height: 10)
    _ = runtime.semanticSnapshot(root, size: size)
    runtime.focusNext()
    _ = try #require(runtime.focusedActionRawID())
    func labels(_ node: SemanticNode) -> [String] {
        if case .text(let value) = node.kind { return [value] }
        return node.children.flatMap { labels($0) }
    }
    #expect(labels(runtime.semanticSnapshot(root, size: size).root) == ["Review"])
}

@MainActor
@Test func replaceTextUpdatesBindingInSingleWrite() throws {
    final class Box {
        var value = String(repeating: "a", count: 1000)
        var writes = 0
    }
    let box = Box()
    let binding = Binding<String>(
        get: { box.value },
        set: {
            box.value = $0
            box.writes += 1
        }
    )
    let runtime = _UIRuntime()
    let root = TextField("Prompt", text: binding)
    _ = runtime.semanticSnapshot(root, size: _Size(width: 80, height: 10))
    runtime.focusNext()
    let action = try #require(runtime.focusedActionRawID())
    let updated = box.value + "!"
    runtime.replaceTextForRawActionID(action, previous: box.value, next: updated)
    #expect(box.value == updated)
    #expect(box.writes == 1)
}

@MainActor
@Test func dirtyCallbackFiresOncePerCleanToDirtyTransition() {
    final class Counter: @unchecked Sendable { var count = 0 }
    let counter = Counter()
    let runtime = _UIRuntime()
    _ = runtime.semanticSnapshot(Text("Ready"), size: _Size(width: 40, height: 10))
    runtime._onDirty = { counter.count += 1 }
    runtime._markDirtyFromExternalResource()
    runtime._markDirtyFromExternalResource()
    #expect(counter.count == 1)
    _ = runtime.semanticSnapshot(Text("Updated"), size: _Size(width: 40, height: 10))
    runtime._markDirtyFromExternalResource()
    #expect(counter.count == 2)
}

@Test func semanticDiffFastPathHandlesLargeTreesAndStructuralEdits() {
    let previousChildren = (0..<1000).map { SemanticNode(id: "root.row.\($0)", kind: .text("Row \($0)")) }
    var nextChildren = previousChildren
    nextChildren[500] = SemanticNode(id: "root.row.500", kind: .text("Updated 500"))
    nextChildren[10] = SemanticNode(id: "root.row.10", kind: .text("Updated 10"))

    let previous = SemanticNode(id: "root", kind: .stack(axis: .vertical, spacing: 0), children: previousChildren)
    let next = SemanticNode(id: "root", kind: .stack(axis: .vertical, spacing: 0), children: nextChildren)
    #expect(SemanticDiff.changes(from: previous, to: next) == [
        SemanticChange(id: "root.row.10", kind: .updated),
        SemanticChange(id: "root.row.500", kind: .updated),
    ])

    nextChildren.append(SemanticNode(id: "root.row.1000", kind: .text("Inserted")))
    let inserted = SemanticNode(id: "root", kind: .stack(axis: .vertical, spacing: 0), children: nextChildren)
    let structural = SemanticDiff.changes(from: previous, to: inserted)
    #expect(structural.contains(SemanticChange(id: "root.row.1000", kind: .inserted)))
    #expect(structural.contains(SemanticChange(id: "root", kind: .childrenReordered)))
}
