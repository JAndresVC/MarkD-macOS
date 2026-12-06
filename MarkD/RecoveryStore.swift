import Combine
import Foundation

@MainActor
final class RecoveryStore: ObservableObject {
    @Published private(set) var drafts: [RecoveryDraftSummary] = []
    @Published private(set) var hasReadError = false
    @Published private(set) var writeFailures: Set<UUID> = []
    @Published private(set) var isLoading = true

    private let disk: RecoveryDraftDisk
    private let worker = DispatchQueue(label: "MarkD.Recovery", qos: .utility)
    private var activeIDs: Set<UUID> = []
    private var pending: [UUID: RecoveryDraft] = [:]
    private var saveChecks: [UUID: Task<Void, Never>] = [:]
    private var offeredOnLaunch = false

    init() {
        disk = RecoveryDraftDisk(directory: URL.applicationSupportDirectory
            .appending(path: "MarkD/Recovery", directoryHint: .isDirectory))
    }

    func mounted(_ id: UUID) {
        activeIDs.insert(id)
        if drafts.contains(where: { $0.id == id }) {
            drafts.removeAll { $0.id == id }
        }
    }

    func closed(_ id: UUID, fileURL: URL?) {
        flush(id)
        if let fileURL { checkSave(id, at: fileURL) }
        activeIDs.remove(id)
        if writeFailures.contains(id) { writeFailures.remove(id) }
    }

    func edited(_ draft: RecoveryDraft) {
        let id = draft.id
        let needsFlush = pending.updateValue(draft, forKey: id) == nil
        guard needsFlush else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(200)) { [weak self] in
            self?.flush(id)
        }
    }

    private func flush(_ id: UUID) {
        guard let draft = pending.removeValue(forKey: id) else { return }
        worker.async { [disk, weak self] in
            let failed: Bool
            do {
                try disk.write(draft)
                failed = false
            } catch {
                failed = true
            }
            DispatchQueue.main.async { [weak self] in
                guard let self, self.activeIDs.contains(id) else { return }
                if failed && !self.writeFailures.contains(id) {
                    self.writeFailures.insert(id)
                } else if !failed && self.writeFailures.contains(id) {
                    self.writeFailures.remove(id)
                }
            }
        }
        if let url = draft.fileURL { checkSave(id, at: url) }
    }

    func fileURLChanged(_ id: UUID, to url: URL?) {
        flush(id)
        if let url { checkSave(id, at: url) }
    }

    private func checkSave(_ id: UUID, at url: URL) {
        saveChecks[id]?.cancel()
        saveChecks[id] = Task { [weak self] in
            do { try await Task.sleep(for: .seconds(2)) }
            catch { return }
            guard let self else { return }
            self.saveChecks[id] = nil
            self.worker.async { [disk = self.disk, weak self] in
                // The FileDocument writer only serializes the text. Check the saved bytes.
                guard (try? disk.discardIfSaved(id, at: url)) == true else { return }
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.drafts.contains(where: { $0.id == id }) else { return }
                    self.drafts.removeAll { $0.id == id }
                }
            }
        }
    }

    func offerOnLaunch(_ present: @escaping () -> Void) {
        guard !offeredOnLaunch else { return }
        offeredOnLaunch = true
        refresh {
            if !self.drafts.isEmpty || self.hasReadError { present() }
        }
    }

    func refresh(_ finished: (() -> Void)? = nil) {
        isLoading = true
        worker.async { [disk, excluded = activeIDs, weak self] in
            let result = try? disk.scan(excluding: excluded)
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.drafts = result?.drafts.filter { !self.activeIDs.contains($0.id) } ?? []
                self.hasReadError = result?.hasUnreadableDrafts ?? true
                self.isLoading = false
                finished?()
            }
        }
    }

    func openCopy(_ id: UUID, completion: @escaping (Result<RecoveryDraft, Error>) -> Void) {
        worker.async { [disk] in
            let result = Result { try disk.read(id) }
            DispatchQueue.main.async { completion(result) }
        }
    }

    func discard(_ id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        worker.async { [disk, weak self] in
            let result = Result { try disk.discard(id) }
            DispatchQueue.main.async { [weak self] in
                if case .success = result { self?.drafts.removeAll { $0.id == id } }
                completion(result)
            }
        }
    }
}
