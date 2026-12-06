import Foundation

@main
enum RecoveryDraftTests {
    private struct Failure: Error, CustomStringConvertible {
        let description: String
    }

    private static var failures: [String] = []
    private static var passed = 0

    static func main() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("markd-recovery-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        check("Exact UTF-8 and replacement survive reopening", under: root) { directory, disk in
            let original = directory.appendingPathComponent("Original.md")
            let originalBytes = Data("# Previous version\n".utf8)
            try originalBytes.write(to: original)
            let timestamp = Date(timeIntervalSince1970: 1234)
            let text = "\u{feff}# Draft\r\né e\u{0301} 👩🏽‍💻 日本語\u{0000}\rMixed\n"
            let draft = RecoveryDraft(id: UUID(), sourceName: original.lastPathComponent,
                                      fileURL: original, updatedAt: timestamp, text: text)
            try disk.write(draft)

            let reopened = RecoveryDraftDisk(directory: disk.directory)
            let restored = try reopened.read(draft.id)
            try require(Data(restored.text.utf8) == Data(text.utf8), "draft bytes changed")
            try require(restored.id == draft.id && restored.sourceName == original.lastPathComponent &&
                        restored.fileURL == original && restored.updatedAt == timestamp, "draft metadata changed")

            let revised = RecoveryDraft(id: draft.id, sourceName: draft.sourceName, fileURL: original,
                                        updatedAt: timestamp.addingTimeInterval(1), text: text + "tail")
            try reopened.write(revised)
            let latest = try reopened.read(draft.id)
            try require(Data(latest.text.utf8) == Data(revised.text.utf8), "older draft replaced latest revision")
            try require(try Data(contentsOf: original) == originalBytes, "draft write touched the original")
        }

        check("Multiple unnamed documents and live-window exclusion", under: root) { _, disk in
            let empty = try disk.scan(excluding: [])
            try require(empty.drafts.isEmpty && !empty.hasUnreadableDrafts, "new store was not empty")

            let first = RecoveryDraft(id: UUID(), sourceName: nil, fileURL: nil, updatedAt: Date(), text: "first")
            let second = RecoveryDraft(id: UUID(), sourceName: nil, fileURL: nil, updatedAt: Date(), text: "second")
            try disk.write(first)
            try disk.write(second)
            let scan = try disk.scan(excluding: [])
            try require(Set(scan.drafts.map(\.id)) == [first.id, second.id], "unnamed drafts were merged or lost")
            try require(scan.drafts.allSatisfy { $0.sourceName == nil }, "unnamed draft gained a source name")
            try require(try disk.scan(excluding: [first.id]).drafts.map(\.id) == [second.id], "open draft was listed")
            try require(try disk.read(first.id).text == first.text, "hidden draft was removed")
            try require(try disk.read(second.id).text == second.text, "unnamed draft had another window's content")
        }

        check("Cleanup requires exact bytes and leaves an external change alone", under: root) { directory, disk in
            let original = directory.appendingPathComponent("Original.md")
            let saveAs = directory.appendingPathComponent("Recovered.md")
            let text = "a\u{0323}\u{0301}\r\n"
            let externalText = "a\u{0301}\u{0323}\r\n"
            let bytes = Data(text.utf8)
            let externalBytes = Data(externalText.utf8)
            try require(text == externalText && bytes.count == externalBytes.count && bytes != externalBytes,
                        "fixture must differ byte-for-byte while comparing equal as Swift strings")
            let draft = RecoveryDraft(id: UUID(), sourceName: original.lastPathComponent,
                                      fileURL: original, updatedAt: Date(), text: text)
            try disk.write(draft)
            try require(try disk.scan(excluding: []).drafts.map(\.id) == [draft.id], "missing original removed draft")

            try externalBytes.write(to: original)
            try require(try !disk.discardIfSaved(draft.id, at: original), "byte-different original retired draft")
            try require(try disk.scan(excluding: []).drafts.map(\.id) == [draft.id], "scan removed a conflicting draft")

            try bytes.write(to: saveAs)
            try require(try disk.discardIfSaved(draft.id, at: saveAs), "saved recovery copy did not retire draft")
            try require(try disk.scan(excluding: []).drafts.isEmpty, "retired draft reappeared")
            try require(try Data(contentsOf: original) == externalBytes, "recovery changed the external edit")
            try require(try Data(contentsOf: saveAs) == bytes, "cleanup altered the saved copy")
        }

        check("Scan retires only the already-saved draft and retains damaged records", under: root) { directory, disk in
            let original = directory.appendingPathComponent("Original.md")
            let saved = RecoveryDraft(id: UUID(), sourceName: original.lastPathComponent,
                                      fileURL: original, updatedAt: Date(), text: "saved\r\n")
            let pending = RecoveryDraft(id: UUID(), sourceName: nil, fileURL: nil, updatedAt: Date(), text: "pending")
            try disk.write(saved)
            try disk.write(pending)
            let documentBytes = Data(saved.text.utf8)
            try documentBytes.write(to: original)
            let damagedRecord = disk.directory.appendingPathComponent("\(UUID().uuidString).json")
            let damagedBytes = Data("{ truncated".utf8)
            try damagedBytes.write(to: damagedRecord)

            let scan = try disk.scan(excluding: [])
            try require(scan.drafts.map(\.id) == [pending.id] && scan.hasUnreadableDrafts,
                        "scan hid damage, lost a draft, or showed a saved record")
            try require(try Data(contentsOf: damagedRecord) == damagedBytes, "damaged record was removed")
            try require(try Data(contentsOf: original) == documentBytes, "scan changed the saved original")
            try disk.discard(pending.id)
            try require(try disk.scan(excluding: []).drafts.isEmpty, "explicitly discarded draft reappeared")
        }

        for failure in failures { fputs("FAIL: \(failure)\n", stderr) }
        print("RecoveryDraftTests: \(passed) passed, \(failures.count) failed")
        if !failures.isEmpty { exit(1) }
    }

    private static func check(_ name: String, under root: URL,
                              _ body: (URL, RecoveryDraftDisk) throws -> Void) {
        do {
            let directory = root.appendingPathComponent(UUID().uuidString, isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try body(directory, RecoveryDraftDisk(directory: directory.appendingPathComponent("Recovery", isDirectory: true)))
            passed += 1
        } catch {
            failures.append("\(name): \(error)")
        }
    }

    private static func require(_ result: @autoclosure () throws -> Bool, _ message: String) throws {
        if try !result() { throw Failure(description: message) }
    }
}
