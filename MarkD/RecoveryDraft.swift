import Foundation

struct RecoveryDraft: Codable, Identifiable, Sendable {
    let id: UUID
    let sourceName: String?
    let fileURL: URL?
    let updatedAt: Date
    let text: String
}

struct RecoveryDraftSummary: Identifiable, Sendable {
    let id: UUID
    let sourceName: String?
    let updatedAt: Date
}

struct RecoveryDraftScan: Sendable {
    let drafts: [RecoveryDraftSummary]
    let hasUnreadableDrafts: Bool
}

struct RecoveryDraftDisk: Sendable {
    let directory: URL

    func write(_ draft: RecoveryDraft) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try JSONEncoder().encode(draft).write(to: path(for: draft.id), options: .atomic)
    }

    func read(_ id: UUID) throws -> RecoveryDraft {
        let url = path(for: id)
        let values = try url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
        guard values.isRegularFile == true, values.isSymbolicLink != true else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let draft = try JSONDecoder().decode(RecoveryDraft.self, from: Data(contentsOf: url))
        guard draft.id == id else { throw CocoaError(.fileReadCorruptFile) }
        return draft
    }

    func discard(_ id: UUID) throws {
        do {
            try FileManager.default.removeItem(at: path(for: id))
        } catch CocoaError.fileNoSuchFile {
            return
        }
    }

    func discardIfSaved(_ id: UUID, at fileURL: URL) throws -> Bool {
        let draft: RecoveryDraft
        do {
            draft = try read(id)
        } catch CocoaError.fileReadNoSuchFile {
            return false
        } catch CocoaError.fileNoSuchFile {
            return false
        }
        guard matchesFile(draft, at: fileURL) else { return false }
        try discard(id)
        return true
    }

    func scan(excluding ids: Set<UUID>) throws -> RecoveryDraftScan {
        let files: [URL]
        do {
            files = try FileManager.default.contentsOfDirectory(
                at: directory, includingPropertiesForKeys: nil, options: .skipsHiddenFiles
            )
        } catch CocoaError.fileReadNoSuchFile {
            return RecoveryDraftScan(drafts: [], hasUnreadableDrafts: false)
        }
        var drafts: [RecoveryDraftSummary] = []
        var hasUnreadableDrafts = false
        for file in files where file.pathExtension == "json" {
            guard let id = UUID(uuidString: file.deletingPathExtension().lastPathComponent),
                  !ids.contains(id) else { continue }
            do {
                let draft = try read(id)
                if let url = draft.fileURL, matchesFile(draft, at: url) {
                    try discard(id)
                } else {
                    drafts.append(RecoveryDraftSummary(
                        id: id, sourceName: draft.sourceName, updatedAt: draft.updatedAt
                    ))
                }
            } catch {
                // Retain unreadable records so an error cannot erase a draft.
                hasUnreadableDrafts = true
            }
        }
        return RecoveryDraftScan(
            drafts: drafts.sorted { $0.updatedAt > $1.updatedAt },
            hasUnreadableDrafts: hasUnreadableDrafts
        )
    }

    private func path(for id: UUID) -> URL {
        directory.appendingPathComponent(id.uuidString).appendingPathExtension("json")
    }

    private func matchesFile(_ draft: RecoveryDraft, at url: URL) -> Bool {
        guard url.isFileURL,
              let attributes = try? FileManager.default.attributesOfItem(atPath: url.path(percentEncoded: false)),
              attributes[.type] as? FileAttributeType == .typeRegular,
              (attributes[.size] as? NSNumber)?.intValue == draft.text.utf8.count,
              let bytes = try? Data(contentsOf: url) else { return false }
        return bytes.elementsEqual(draft.text.utf8)
    }
}
