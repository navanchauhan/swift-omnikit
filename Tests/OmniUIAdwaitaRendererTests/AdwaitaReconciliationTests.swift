@testable import OmniUIAdwaitaRenderer
import OmniUICore
import Foundation
import Testing

@Test func adwaitaReconciliationPlansSupportedLeafUpdates() {
    let previous = SemanticNode(id: "root", kind: .stack(axis: .vertical, spacing: 0), children: [
        SemanticNode(id: "title", kind: .text("Old")),
        SemanticNode(id: "enabled", kind: .toggle(actionID: 7, isFocused: false, isOn: false), children: [
            SemanticNode(id: "enabled.label", kind: .text("Enabled"))
        ]),
        SemanticNode(id: "name", kind: .textField(actionID: 8, placeholder: "Name", text: "Omni", cursor: 4, isFocused: false, isSecure: false)),
    ])
    let next = SemanticNode(id: "root", kind: .stack(axis: .vertical, spacing: 0), children: [
        SemanticNode(id: "title", kind: .text("New")),
        SemanticNode(id: "enabled", kind: .toggle(actionID: 7, isFocused: false, isOn: true), children: [
            SemanticNode(id: "enabled.label", kind: .text("Enabled"))
        ]),
        SemanticNode(id: "name", kind: .textField(actionID: 8, placeholder: "Name", text: "Omni GTK", cursor: 8, isFocused: false, isSecure: false)),
    ])
    let changes = SemanticDiff.changes(from: previous, to: next)

    let updates = AdwaitaReconciliation.leafUpdates(changes: changes, previous: previous, root: next)

    #expect(updates == [
        AdwaitaNativeLeafUpdate(id: "enabled", kind: .toggle, text: "Enabled", active: true),
        AdwaitaNativeLeafUpdate(id: "name", kind: .textField, text: "Omni GTK"),
        AdwaitaNativeLeafUpdate(id: "title", kind: .text, text: "New"),
    ])
}

@Test func adwaitaReconciliationRebuildsControlsWithChangedNativeConfiguration() {
    let plain = SemanticNode.Kind.textField(actionID: 1, placeholder: "Value", text: "", cursor: 0, isFocused: false, isSecure: false)
    let transitions: [(SemanticNode.Kind, SemanticNode.Kind)] = [
        (plain, .textField(actionID: 1, placeholder: "Value", text: "hidden", cursor: 6, isFocused: false, isSecure: true)),
        (plain, .textField(actionID: 2, placeholder: "Value", text: "", cursor: 0, isFocused: false, isSecure: false)),
        (.button(actionID: 1, isFocused: false), .button(actionID: 2, isFocused: false)),
        (.disabledButton(label: "Open"), .button(actionID: 1, isFocused: false)),
        (.tapTarget(actionID: 1, tapCount: 1), .tapTarget(actionID: 1, tapCount: 2)),
        (.scroll(axis: .vertical, actionID: 1, offset: 0), .scroll(axis: .horizontal, actionID: 1, offset: 0)),
    ]
    for (old, new) in transitions {
        let previous = SemanticNode(id: "root.control", kind: old)
        let next = SemanticNode(id: "root.control", kind: new)
        let changes = SemanticDiff.changes(from: previous, to: next)
        #expect(AdwaitaReconciliation.leafUpdates(changes: changes, previous: previous, root: next) == nil)
        #expect(AdwaitaReconciliation.subtreeReplacement(changes: changes, previous: previous, next: next)?.id == next.id)
    }
}

@Test func adwaitaReconciliationPlansLocalizedStructuralSubtreeReplacement() {
    let previous = SemanticNode(id: "root", kind: .stack(axis: .vertical, spacing: 0), children: [
        SemanticNode(id: "root.section", kind: .stack(axis: .vertical, spacing: 0), children: [
            SemanticNode(id: "root.section.a", kind: .text("A")),
        ]),
    ])
    let next = SemanticNode(id: "root", kind: .stack(axis: .vertical, spacing: 0), children: [
        SemanticNode(id: "root.section", kind: .stack(axis: .vertical, spacing: 0), children: [
            SemanticNode(id: "root.section.a", kind: .text("A")),
            SemanticNode(id: "root.section.b", kind: .button(actionID: 1, isFocused: false), children: [
                SemanticNode(id: "root.section.b.label", kind: .text("B"))
            ]),
        ]),
    ])
    let changes = SemanticDiff.changes(from: previous, to: next)

    #expect(AdwaitaReconciliation.leafUpdates(changes: changes, root: next) == nil)
    #expect(AdwaitaReconciliation.subtreeReplacement(changes: changes, previous: previous, next: next) == AdwaitaNativeSubtreeReplacement(id: "root.section", node: next.children[0]))
}

@Test func adwaitaReconciliationPlansLocalizedChildReorderReplacement() {
    let previous = SemanticNode(id: "root", kind: .stack(axis: .vertical, spacing: 0), children: [
        SemanticNode(id: "root.section", kind: .stack(axis: .vertical, spacing: 0), children: [
            SemanticNode(id: "root.section.a", kind: .text("A")),
            SemanticNode(id: "root.section.b", kind: .text("B")),
        ]),
    ])
    let next = SemanticNode(id: "root", kind: .stack(axis: .vertical, spacing: 0), children: [
        SemanticNode(id: "root.section", kind: .stack(axis: .vertical, spacing: 0), children: [
            SemanticNode(id: "root.section.b", kind: .text("B")),
            SemanticNode(id: "root.section.a", kind: .text("A")),
        ]),
    ])
    let changes = SemanticDiff.changes(from: previous, to: next)

    #expect(changes == [SemanticChange(id: "root.section", kind: .childrenReordered)])
    #expect(AdwaitaReconciliation.leafUpdates(changes: changes, root: next) == nil)
    #expect(AdwaitaReconciliation.subtreeReplacement(changes: changes, previous: previous, next: next) == AdwaitaNativeSubtreeReplacement(id: "root.section", node: next.children[0]))
}

@Test func adwaitaReconciliationDeclinesAmbiguousStructuralChanges() {
    let previous = SemanticNode(id: "root", kind: .stack(axis: .vertical, spacing: 0), children: [
        SemanticNode(id: "root.left", kind: .stack(axis: .vertical, spacing: 0)),
        SemanticNode(id: "root.right", kind: .stack(axis: .vertical, spacing: 0)),
    ])
    let next = SemanticNode(id: "root", kind: .stack(axis: .vertical, spacing: 0), children: [
        SemanticNode(id: "root.left", kind: .stack(axis: .vertical, spacing: 0), children: [
            SemanticNode(id: "root.left.item", kind: .text("Left")),
        ]),
        SemanticNode(id: "root.right", kind: .stack(axis: .vertical, spacing: 0), children: [
            SemanticNode(id: "root.right.item", kind: .text("Right")),
        ]),
    ])
    let changes = SemanticDiff.changes(from: previous, to: next)

    #expect(AdwaitaReconciliation.subtreeReplacement(changes: changes, previous: previous, next: next) == nil)
}

@Test func adwaitaReconciliationUsesAccessibilityLabelForNativeActions() {
    let previous = SemanticNode(id: "button", kind: .button(actionID: 9, isFocused: false), children: [
        SemanticNode(id: "button.accessibility", kind: .modifier(.accessibilityLabel("Accessible button")), children: [
            SemanticNode(id: "button.label", kind: .text("Visual"))
        ])
    ])
    let next = SemanticNode(id: "button", kind: .button(actionID: 9, isFocused: true), children: [
        SemanticNode(id: "button.accessibility", kind: .modifier(.accessibilityLabel("Accessible button")), children: [
            SemanticNode(id: "button.label", kind: .text("Visual"))
        ])
    ])

    let updates = AdwaitaReconciliation.leafUpdates(
        changes: SemanticDiff.changes(from: previous, to: next),
        root: next
    )

    #expect(updates == [
        AdwaitaNativeLeafUpdate(id: "button", kind: .button, text: "Accessible button")
    ])
}

@Test func adwaitaReconciliationDeclinesIdentifierOnlyWrapperChanges() {
    let previous = SemanticNode(id: "target", kind: .text("Target"))
    let next = SemanticNode(id: "target.wrapper", kind: .modifier(.accessibilityIdentifier("native-target")), children: [
        SemanticNode(id: "target", kind: .text("Target"))
    ])

    #expect(
        AdwaitaReconciliation.leafUpdates(
            changes: SemanticDiff.changes(from: previous, to: next),
            root: next
        ) == nil
    )
}

@Test func adwaitaReconciliationPlansTextEditorLeafUpdates() {
    let previous = SemanticNode(id: "editor", kind: .textEditor(actionID: 11, text: "Old", cursor: 3, isFocused: false))
    let next = SemanticNode(id: "editor", kind: .textEditor(actionID: 11, text: "Old\nNew", cursor: 7, isFocused: false))

    let updates = AdwaitaReconciliation.leafUpdates(
        changes: SemanticDiff.changes(from: previous, to: next),
        root: next
    )

    #expect(updates == [
        AdwaitaNativeLeafUpdate(id: "editor", kind: .textEditor, text: "Old\nNew")
    ])
}

@Test func adwaitaReconciliationPlansSecureFieldLeafUpdatesAsNativeTextInput() {
    let previous = SemanticNode(id: "secret", kind: .textField(actionID: 12, placeholder: "Secret", text: "old", cursor: 3, isFocused: false, isSecure: true))
    let next = SemanticNode(id: "secret", kind: .textField(actionID: 12, placeholder: "Secret", text: "new secret", cursor: 10, isFocused: false, isSecure: true))

    let updates = AdwaitaReconciliation.leafUpdates(
        changes: SemanticDiff.changes(from: previous, to: next),
        root: next
    )

    #expect(updates == [
        AdwaitaNativeLeafUpdate(id: "secret", kind: .textField, text: "new secret")
    ])
}

@Test func adwaitaReconciliationPlansDropdownLeafUpdatesForPickerMenus() {
    let previous = SemanticNode(id: "picker", kind: .menu(actionID: 20, title: "Flavor", value: "Vanilla", isExpanded: false), children: [
        SemanticNode(id: "picker.vanilla", kind: .button(actionID: 21, isFocused: false), children: [
            SemanticNode(id: "picker.vanilla.label", kind: .text("Vanilla"))
        ]),
        SemanticNode(id: "picker.mint", kind: .button(actionID: 22, isFocused: false), children: [
            SemanticNode(id: "picker.mint.label", kind: .text("Mint"))
        ]),
    ])
    let next = SemanticNode(id: "picker", kind: .menu(actionID: 20, title: "Flavor", value: "Mint", isExpanded: false), children: previous.children)

    let updates = AdwaitaReconciliation.leafUpdates(
        changes: SemanticDiff.changes(from: previous, to: next),
        root: next
    )

    #expect(updates == [
        AdwaitaNativeLeafUpdate(id: "picker", kind: .dropdown, text: "Mint")
    ])
}

@Test func adwaitaReconciliationPlansProgressLeafUpdates() {
    let previous = SemanticNode(id: "progress", kind: .progress(label: "Load", fraction: 0.4))
    let next = SemanticNode(id: "progress", kind: .progress(label: "Load", fraction: 0.7))

    let updates = AdwaitaReconciliation.leafUpdates(
        changes: SemanticDiff.changes(from: previous, to: next),
        root: next
    )

    #expect(updates == [
        AdwaitaNativeLeafUpdate(id: "progress", kind: .progress, text: "0.7\nLoad 70%")
    ])
}

@Test func adwaitaReconciliationPlansSliderLeafUpdates() {
    let previous = SemanticNode(id: "slider", kind: .slider(label: "Level", value: 0.4, lowerBound: 0, upperBound: 1, step: 0.1, setActionID: nil, decrementActionID: 1, incrementActionID: 2))
    let next = SemanticNode(id: "slider", kind: .slider(label: "Level", value: 0.6, lowerBound: 0, upperBound: 1, step: 0.1, setActionID: nil, decrementActionID: 1, incrementActionID: 2))

    let updates = AdwaitaReconciliation.leafUpdates(
        changes: SemanticDiff.changes(from: previous, to: next),
        root: next
    )

    #expect(updates == [
        AdwaitaNativeLeafUpdate(id: "slider", kind: .slider, text: "0.6\nLevel")
    ])
}

@Test func adwaitaReconciliationPlansStepperLeafUpdates() {
    let previous = SemanticNode(id: "stepper", kind: .stepper(label: "Stepper: 2", value: 2, decrementActionID: 1, incrementActionID: 2))
    let next = SemanticNode(id: "stepper", kind: .stepper(label: "Stepper: 3", value: 3, decrementActionID: 1, incrementActionID: 2))

    let updates = AdwaitaReconciliation.leafUpdates(
        changes: SemanticDiff.changes(from: previous, to: next),
        root: next
    )

    #expect(updates == [
        AdwaitaNativeLeafUpdate(id: "stepper", kind: .stepper, text: "3.0\nStepper: 3")
    ])
}

@Test func adwaitaReconciliationPlansDatePickerLeafUpdates() {
    let previous = SemanticNode(id: "date", kind: .datePicker(label: "Due", value: "Dec 31, 2023", timestamp: 1_704_067_200, setActionID: 3, decrementActionID: 1, incrementActionID: 2))
    let next = SemanticNode(id: "date", kind: .datePicker(label: "Due", value: "Jan 1, 2024", timestamp: 1_704_153_600, setActionID: 3, decrementActionID: 1, incrementActionID: 2))

    let updates = AdwaitaReconciliation.leafUpdates(
        changes: SemanticDiff.changes(from: previous, to: next),
        root: next
    )

    #expect(updates == [
        AdwaitaNativeLeafUpdate(id: "date", kind: .datePicker, text: "1704153600.0\nJan 1, 2024\nDue")
    ])
}

@Test func adwaitaReconciliationPlansColorPickerLeafUpdates() {
    let previous = SemanticNode(id: "color", kind: .colorPicker(label: "Accent", value: "blue|1.0", supportsOpacity: true, setActionID: 1))
    let next = SemanticNode(id: "color", kind: .colorPicker(label: "Accent", value: "red|1.0", supportsOpacity: true, setActionID: 1))

    let updates = AdwaitaReconciliation.leafUpdates(
        changes: SemanticDiff.changes(from: previous, to: next),
        root: next
    )

    #expect(updates == [
        AdwaitaNativeLeafUpdate(id: "color", kind: .colorPicker, text: "red|1.0\nAccent")
    ])
}

@Test func flexibleButtonLabelsDriveLayoutThroughDecoration() {
    let flexible = SemanticNode(id: "label", kind: .modifier(.frame(
        width: nil, height: nil, minWidth: nil, maxWidth: Int.max, minHeight: nil, maxHeight: nil
    )))
    let button = SemanticNode(id: "row.content", kind: .tapTarget(actionID: 1, tapCount: 1), children: [flexible])
    let decorated = SemanticNode(id: "row", kind: .zstack(alignment: "center"), children: [button])
    #expect(AdwaitaNodeBuilder.hasRootFlexibleHorizontalFrame(decorated))
    let compact = SemanticNode(id: "row.content", kind: .text("Compact"))
    let backgroundOnly = SemanticNode(id: "row", kind: .modifier(.background("native/adwaita")), children: [flexible, compact])
    #expect(!AdwaitaNodeBuilder.hasRootFlexibleHorizontalFrame(backgroundOnly))
}

@Test func headerKeepsWorkspaceTitleSeparateFromActionLabelAndSymbol() throws {
    let button = SemanticNode(id: "action", kind: .button(actionID: 4, isFocused: false), children: [
        SemanticNode(id: "icon", kind: .image("server.rack")),
        SemanticNode(id: "label", kind: .text("MCP Server"))
    ])
    let row = SemanticNode(id: "row", kind: .stack(axis: .horizontal, spacing: 4), children: [
        SemanticNode(id: "title", kind: .text("PathKit")), button,
        SemanticNode(id: "disabled", kind: .disabledButton(label: "Run"), children: [
            SemanticNode(id: "disabled.label", kind: .text("Run"))
        ])
    ])
    let bar = SemanticNode(id: "bar", kind: .stack(axis: .vertical, spacing: 0), children: [
        row, SemanticNode(id: "divider", kind: .divider)
    ])
    let header = try #require(AdwaitaHeaderToolbar.extractToolbarBar(from: bar))
    #expect(header.title == "PathKit")
    #expect(header.actions.first?.symbol == "server.rack")
    #expect(header.actions.first?.actionID == 4)
    #expect(header.actions.last?.actionID == 0)
}

@Test func adwaitaShortcutsRespectNativeTextInputAndModifierOrder() {
    #expect(adwaitaKeyboardShortcut(modifiers: 0, codepoint: 97) == nil)
    #expect(adwaitaKeyboardShortcut(modifiers: 8, codepoint: 65) == nil)
    #expect(adwaitaKeyboardShortcut(modifiers: 2, codepoint: 13) == nil)
    #expect(adwaitaKeyboardShortcut(modifiers: 2, codepoint: 44) == KeyboardShortcut(",", modifiers: .control))
    #expect(adwaitaKeyboardShortcut(modifiers: 10, codepoint: 66) == KeyboardShortcut("b", modifiers: [.control, .shift]))
    #expect(adwaitaKeyboardShortcut(modifiers: 5, codepoint: 102) == KeyboardShortcut("f", modifiers: [.command, .option]))
}

@MainActor
private func snapshot<V: View>(_ view: V) -> (tint: Color?, nodes: [SemanticNode]) {
    func all(_ node: SemanticNode) -> [SemanticNode] { [node] + node.children.flatMap(all) }
    let runtime = _UIRuntime()
    let root = runtime.semanticSnapshot(view, size: _Size(width: 80, height: 24)).root
    return (runtime.lastWindowTint, all(root))
}

@MainActor
@Test func onlyATintAroundTheWholeWindowChangesNativeAccents() {
    #expect(snapshot(Text("a")).tint == nil)
    #expect(snapshot(VStack { Text("a"); Text("b") }.tint(.green)).tint == .green)
    #expect(snapshot(VStack { Text("a") }.padding().tint(.green).padding()).tint == .green)
    #expect(snapshot(Text("a").tint(.red).tint(.green)).tint == .red)
    #expect(snapshot(VStack { Text("a").tint(.red); Text("b") }).tint == nil)
    #expect(snapshot(VStack { Text("a").tint(.red); Text("b") }.tint(.green)).tint == .green)
    #expect(snapshot(Text("a").sheet(isPresented: .constant(true)) { Text("b").tint(.red) }.tint(.green).padding()).tint == .green)
    #expect(snapshot(Text("a").sheet(isPresented: .constant(true)) { Text("b").tint(.red) }.padding()).tint == nil)
}

@MainActor
@Test func tintStyleUsesTheNearestTint() {
    let text = snapshot(Image("a").foregroundStyle(.tint).tint(Color(red: 0, green: 1, blue: 0)))
    #expect("\(text.nodes)".contains("rgb(0.0,1.0,0.0)"))
    let shape = snapshot(Circle().fill(.tint.opacity(0.1)).tint(Color(red: 0, green: 1, blue: 0)))
    #expect("\(shape.nodes)".contains("rgb(0.0,1.0,0.0)"))
    #expect("\(shape.nodes)".contains("0.1"))
    let plain = snapshot(Image("a").foregroundStyle(.tint))
    #expect("\(plain.nodes)".contains("accentColor"))
}

@Test func accentKeepsTheDesktopColorUnlessTinted() {
    #expect(AdwaitaNodeBuilder.accentCSS(for: .accentColor) == nil)
    #expect(AdwaitaNodeBuilder.accentCSS(for: Color(red: 1, green: 0, blue: 0)) == "#ff0000")
}

@MainActor
@Test func urlFieldsKeepExactlyWhatWasTyped() throws {
    final class Box { var value = "" }
    let box = Box()
    let field = TextField("Address", text: Binding(get: { box.value }, set: { box.value = $0 }))
        .keyboardType(.URL)
        .textContentType(.URL)
    let runtime = _UIRuntime()
    _ = runtime.semanticSnapshot(field, size: _Size(width: 80, height: 10))
    runtime.focusNext()
    let action = try #require(runtime.focusedActionRawID())
    for text in ["gopher ", "gopher  history", "example.org/1/README"] {
        runtime.replaceTextForRawActionID(action, previous: box.value, next: text)
        #expect(box.value == text)
    }
}
