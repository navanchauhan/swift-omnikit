import Foundation
import OmniSwiftData
import Testing
@testable import OmniUICore

@Model final class Note {
    var title: String
    var count = 0
    var tag: String?
    var created: Date
    var scores: [String: [Double]] = [:]
    @Transient var cache = "fresh"
    let kind: Kind
    static let limit = 3
    var summary: String { "\(title) \(count)" }
    var log = 0 { didSet { edits += 1 } }
    @Transient var edits = 0

    enum Kind: String, Codable { case plain, fancy }

    init(_ title: String, kind: Kind = .plain) {
        self.title = title
        self.kind = kind
        created = Date()
    }
}

/// The same entity in an older and a newer version of an app.
enum Old {
    @Model final class Item {
        var name: String
        var obsolete = 9_007_199_254_740_993
        init(name: String) { self.name = name }
    }
}

enum New {
    @Model final class Item {
        var name: String
        var color = "red"
        var note: String?
        init(name: String) { self.name = name }
    }
}

enum Broken {
    @Model final class Item {
        var name: String
        var size: Int
        init(name: String) { self.name = name; size = 1 }
    }
}

struct Opaque { var value = 1 }

@Model final class Mixed {
    var name = "mixed"
    var opaque = Opaque()
    var maybe: Opaque?
    var list: [Opaque]
    init(name: String) { self.name = name; list = [Opaque()] }
}

final class Box: Codable { var value = 1 }

@Model final class Holder {
    var box = Box()
}

@Model public final class PublicModel {
    public var id: UUID
    public init() { id = UUID() }
}

@Suite(.serialized) final class SwiftDataPersistenceTests {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("swiftdata-" + UUID().uuidString)
    var url: URL { folder.appendingPathComponent("app/test.store") }
    nonisolated(unsafe) var messages: [String] = []

    init() {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        _ModelLog.handler = { [unowned self] in messages.append($0) }
    }

    deinit {
        _ModelLog.handler = { _ in }
        chmod(url.deletingLastPathComponent().path, 0o700)
        try? FileManager.default.removeItem(at: folder)
    }

    func open(_ types: any PersistentModel.Type..., inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(types)
        let configuration = inMemory ? ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            : ModelConfiguration(schema: schema, url: url)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    func notes() throws -> [Note] { try open(Note.self).mainContext.fetch(Note.self) }
    func text() throws -> String { try String(contentsOf: url, encoding: .utf8) }
    func files() throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: url.deletingLastPathComponent().path).sorted()
    }

    @Test func roundTripKeepsEveryPropertyAndTheOrder() throws {
        let container = try open(Note.self)
        let first = Note("Line\nbreak \u{2028} \"é\" 🙂", kind: .fancy)
        first.count = .min
        first.scores = ["a": [0.1, .infinity, -0.0], "b": []]
        first.cache = "stale"
        container.mainContext.insert(first)
        for index in 0..<20 { container.mainContext.insert(Note("\(index)")) }
        try container.mainContext.save()

        let loaded = try notes()
        #expect(loaded.map(\.title) == [first.title] + (0..<20).map(String.init))
        #expect(loaded[0].count == .min)
        #expect(loaded[0].tag == nil)
        #expect(loaded[0].created == first.created)
        #expect(loaded[0].scores == first.scores)
        #expect(loaded[0].kind == .fancy)
        #expect(loaded[0].cache == "fresh")
        #expect(messages.isEmpty)
    }

    @Test func saveIncludesEditsAndDeletes() throws {
        let container = try open(Note.self)
        let context = container.mainContext
        let kept = Note("kept"), removed = Note("removed"), brief = Note("never saved")
        context.insert(kept)
        context.insert(removed)
        try context.save()
        kept.title = "edited"
        kept.tag = "x"
        kept.scores["a", default: []].append(1)
        kept.log += 1
        context.insert(brief)
        context.delete(brief)
        context.delete(removed)
        try context.save()
        #expect(kept.edits == 1)

        let loaded = try notes()
        #expect(loaded.map(\.title) == ["edited"])
        #expect(loaded.first?.tag == "x")
        #expect(loaded.first?.scores == ["a": [1]])
        #expect(loaded.first?.log == 1)
        loaded.first?.tag = nil
    }

    @Test func editsOfLoadedModelsAreSavedWhenTheContainerCloses() throws {
        do { try open(Note.self).mainContext.insert(Note("a")) }
        do {
            let container = try open(Note.self)
            container.mainContext.fetch(Note.self)[0].title = "b"
        }
        #expect(try notes().map(\.title) == ["b"])
    }

    @Test func autosavesInsertsEditsAndDeletes() async throws {
        let container = try open(Note.self)
        let note = Note("auto")
        container.mainContext.insert(note)
        #expect(!FileManager.default.fileExists(atPath: url.path))
        try await waitUntil { try self.text().contains("auto") }
        note.title = "changed"
        try await waitUntil { try self.text().contains("changed") }
        container.mainContext.delete(note)
        try await waitUntil { try !self.text().contains("changed") }
    }

    private func waitUntil(_ condition: () throws -> Bool) async throws {
        for _ in 0..<60 {
            if (try? condition()) == true { return }
            try await Task.sleep(for: .milliseconds(50))
        }
        Issue.record("Nothing was saved in time")
    }

    @Test func quittingSavesPendingChanges() throws {
        let container = try open(Note.self)
        container.mainContext.insert(Note("last"))
        NotificationCenter.default.post(name: NSNotification.Name("NSApplicationWillTerminateNotification"), object: nil)
        #expect(try text().contains("last"))
        _ = container
    }

    @Test func newPropertiesUseTheirDefaultsAndUnknownValuesSurvive() throws {
        do {
            let container = try open(Old.Item.self)
            container.mainContext.insert(Old.Item(name: "one"))
            try container.mainContext.save()
        }
        do {
            let container = try open(New.Item.self)
            let item = try #require(container.mainContext.fetch(New.Item.self).first)
            #expect((item.name, item.color, item.note) == ("one", "red", nil))
            item.color = "blue"
            try container.mainContext.save()
        }
        let item = try #require(try open(Old.Item.self).mainContext.fetch(Old.Item.self).first)
        #expect(item.obsolete == 9_007_199_254_740_993)
        #expect(try text().contains("blue"))
    }

    @Test func recordsThatCannotBeLoadedStayInTheFile() throws {
        do {
            let container = try open(Old.Item.self, Note.self)
            container.mainContext.insert(Old.Item(name: "one"))
            container.mainContext.insert(Note("other entity"))
            try container.mainContext.save()
        }
        do {
            let container = try open(Broken.Item.self)
            #expect(container.mainContext.fetch(Broken.Item.self).isEmpty)
            #expect(messages.count == 1)
            #expect(messages.first?.contains("Item.size") == true)
            container.mainContext.insert(Broken.Item(name: "two"))
            try container.mainContext.save()
        }
        #expect(try open(Old.Item.self).mainContext.fetch(Old.Item.self).map(\.name) == ["one", "two"])
        #expect(try notes().map(\.title) == ["other entity"])
    }

    @Test func propertiesThatCannotBeSavedWarnOnce() throws {
        do {
            let container = try open(Mixed.self)
            for name in ["a", "b"] { container.mainContext.insert(Mixed(name: name)) }
            try container.mainContext.save()
        }
        #expect(messages.count == 3)
        #expect(messages.contains { $0.contains("Mixed.opaque is not saved, because Opaque is not Codable") })
        let loaded = try open(Mixed.self).mainContext.fetch(Mixed.self)
        #expect(loaded.map(\.name) == ["a", "b"])
        #expect(loaded.first?.list.isEmpty == true)
    }

    @Test func changesInsideObjectsAreFoundOnSave() throws {
        do { try open(Holder.self).mainContext.insert(Holder()) }
        let container = try open(Holder.self)
        container.mainContext.fetch(Holder.self)[0].box.value = 7
        try container.mainContext.save()
        #expect(try text().contains(#""value":7"#))
    }

    @Test(arguments: ["damaged line", "cut off", "missing line", "not a store", "newer version", "empty"])
    func damagedFilesAreKeptAside(_ damage: String) throws {
        do {
            let container = try open(Note.self)
            for title in ["one", "two", "three"] { container.mainContext.insert(Note(title)) }
            try container.mainContext.save()
        }
        var lines = try text().split(separator: "\n").map(String.init)
        let readable: Int
        switch damage {
        case "damaged line": lines[2] = String(lines[2].dropLast(9)); readable = 2
        case "cut off": lines[3] = String(lines[3].prefix(20)); readable = 2
        case "missing line": lines.remove(at: 1); readable = 2
        case "newer version": lines[0] = lines[0].replacingOccurrences(of: "\"version\":1", with: "\"version\":2"); readable = 3
        case "empty": lines = []; readable = 0
        default: lines = ["binary \u{1} junk"]; readable = 0
        }
        let damaged = lines.joined(separator: "\n") + (damage == "cut off" || lines.isEmpty ? "" : "\n")
        try damaged.write(to: url, atomically: false, encoding: .utf8)

        do {
            let container = try open(Note.self)
            #expect(container.mainContext.fetch(Note.self).count == readable)
            #expect(messages.count == 1)
            container.mainContext.insert(Note("new"))
            try container.mainContext.save()
        }
        let copies = try files().filter { $0.contains(".unreadable-") }
        #expect(copies.count == 1)
        let aside = try #require(copies.first)
        let kept = try String(contentsOf: url.deletingLastPathComponent().appendingPathComponent(aside), encoding: .utf8)
        #expect(kept == damaged)
        #expect(try notes().count == readable + 1)
        #expect(messages.count == 1)
    }

    @Test func unwritableFoldersMakeSaveThrowAndKeepTheChanges() throws {
        guard geteuid() != 0 else { return }
        let container = try open(Note.self)
        container.mainContext.insert(Note("one"))
        try container.mainContext.save()
        chmod(url.deletingLastPathComponent().path, 0o500)
        container.mainContext.insert(Note("two"))
        #expect(throws: ModelStoreError.self) { try container.mainContext.save() }
        #expect(try !text().contains("two"))
        chmod(url.deletingLastPathComponent().path, 0o700)
        try container.mainContext.save()
        #expect(try notes().map(\.title) == ["one", "two"])
        #expect(try files() == ["test.store", "test.store.lock"])
    }

    @Test func damagedFilesThatCannotBeKeptAsideAreNotOverwritten() throws {
        guard geteuid() != 0 else { return }
        do {
            let container = try open(Note.self)
            for title in ["one", "two"] { container.mainContext.insert(Note(title)) }
        }
        let damaged = String(try text().dropLast(9))
        try damaged.write(to: url, atomically: false, encoding: .utf8)
        try FileManager.default.removeItem(atPath: url.path + ".lock")
        chmod(url.deletingLastPathComponent().path, 0o500)

        let container = try open(Note.self)
        #expect(container.mainContext.fetch(Note.self).map(\.title) == ["one"])
        chmod(url.deletingLastPathComponent().path, 0o700)
        container.mainContext.insert(Note("three"))
        #expect(throws: ModelStoreError.self) { try container.mainContext.save() }
        #expect(try text() == damaged)
    }

    @Test func foldersThatCannotBeCreatedMakeSaveThrow() throws {
        try Data().write(to: folder.appendingPathComponent("app"))
        let container = try open(Note.self)
        container.mainContext.insert(Note("one"))
        #expect(throws: ModelStoreError.self) { try container.mainContext.save() }
        container.mainContext.reset()
    }

    @Test func filesArePrivate() throws {
        let container = try open(Note.self)
        container.mainContext.insert(Note("secret"))
        try container.mainContext.save()
        func mode(_ path: String) throws -> Int {
            try #require(FileManager.default.attributesOfItem(atPath: path)[.posixPermissions] as? NSNumber).intValue
        }
        #expect(try mode(url.path) == 0o600)
        #expect(try mode(url.path + ".lock") == 0o600)
        #expect(try mode(url.deletingLastPathComponent().path) == 0o700)
    }

    @Test func memoryOnlyContainersWriteNothing() throws {
        let container = try open(Note.self, inMemory: true)
        container.mainContext.insert(Note("one"))
        try container.mainContext.save()
        #expect(container.mainContext.fetch(Note.self).count == 1)
        #expect(!FileManager.default.fileExists(atPath: url.deletingLastPathComponent().path))
        #expect(try open(Note.self, inMemory: true).mainContext.fetch(Note.self).isEmpty)
    }

    @Test func readOnlyContainersRefuseToSave() throws {
        do { try open(Note.self).mainContext.insert(Note("one")) }
        let container = try ModelContainer(for: Note.self, configurations: ModelConfiguration(url: url, allowsSave: false))
        container.mainContext.fetch(Note.self)[0].title = "two"
        #expect(throws: ModelStoreError.self) { try container.mainContext.save() }
        #expect(try text().contains("one"))
    }

    @Test func twoInstancesKeepEachOthersChanges() throws {
        do {
            let container = try open(Note.self)
            for title in ["shared", "left", "right"] { container.mainContext.insert(Note(title)) }
        }
        let one = try open(Note.self), two = try open(Note.self)
        one.mainContext.insert(Note("from one"))
        one.mainContext.delete(one.mainContext.fetch(Note.self)[1])
        one.mainContext.fetch(Note.self)[0].title = "edited by one"
        try one.mainContext.save()
        two.mainContext.insert(Note("from two"))
        two.mainContext.delete(two.mainContext.fetch(Note.self)[2])
        try two.mainContext.save()
        one.mainContext.insert(Note("one again"))
        try one.mainContext.save()
        #expect(try notes().map(\.title) == ["edited by one", "from one", "from two", "one again"])
    }

    @Test func aDeletedFileIsWrittenAgain() throws {
        let container = try open(Note.self)
        container.mainContext.insert(Note("one"))
        try container.mainContext.save()
        try FileManager.default.removeItem(at: url)
        container.mainContext.insert(Note("two"))
        try container.mainContext.save()
        #expect(try notes().map(\.title) == ["one", "two"])
    }

    @Test func eachConfigurationHasItsOwnFile() throws {
        let other = folder.appendingPathComponent("other.store")
        let types = Schema([Note.self, Old.Item.self])
        let configurations = [ModelConfiguration("notes", schema: Schema([Note.self]), url: url),
                              ModelConfiguration("items", schema: Schema([Old.Item.self]), url: other)]
        let container = try ModelContainer(for: types, configurations: configurations)
        container.mainContext.insert(Note("a note"))
        container.mainContext.insert(Old.Item(name: "an item"))
        try container.mainContext.save()
        #expect(try text().contains("a note"))
        #expect(try !text().contains("an item"))
        #expect(try String(contentsOf: other, encoding: .utf8).contains("an item"))
    }

    @Test func fetchDescriptorsFilterSortAndLimit() throws {
        let context = try open(Note.self, inMemory: true).mainContext
        for title in ["b", "c", "a"] { context.insert(Note(title)) }
        var descriptor = FetchDescriptor<Note>(sortBy: [SortDescriptor(\.title, order: .reverse)])
        descriptor.fetchLimit = 2
        #expect(try context.fetch(descriptor).map(\.title) == ["c", "b"])
        #expect(try context.fetch(FetchDescriptor<Note>(predicate: #Predicate { $0.title == "a" })).count == 1)
    }

    @Test func theDefaultFileFollowsXDG() {
        let old = getenv("XDG_DATA_HOME").map { String(cString: $0) }
        defer { if let old { setenv("XDG_DATA_HOME", old, 1) } else { unsetenv("XDG_DATA_HOME") } }
        _OmniApplication.identifier = "dev.example.App"
        setenv("XDG_DATA_HOME", "/data", 1)
        #expect(ModelConfiguration().url.path == "/data/dev.example.App/default.store")
        #expect(ModelConfiguration("Library").url.path == "/data/dev.example.App/Library.store")
        setenv("XDG_DATA_HOME", "relative", 1)
        #expect(ModelConfiguration().url.path.hasSuffix("/.local/share/dev.example.App/default.store"))
    }
}
