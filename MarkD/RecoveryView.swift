import SwiftUI

struct OfferRecoveryOnLaunch: ViewModifier {
    let store: RecoveryStore
    @Environment(\.openWindow) private var openWindow

    func body(content: Content) -> some View {
        content.onAppear {
            store.offerOnLaunch { openWindow(id: RecoveryView.windowID) }
        }
    }
}

struct RecoveryCommands: Commands {
    @Environment(\.openWindow) private var openWindow
    @AppStorage("appLanguage") private var language = AppLanguage.system.rawValue

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button(AppLanguage.from(stored: language).strings.recovery.menuTitle) {
                openWindow(id: RecoveryView.windowID)
            }
        }
    }
}

struct RecoveryView: View {
    static let windowID = "recovery"

    @ObservedObject var store: RecoveryStore
    @Environment(\.newDocument) private var newDocument
    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(\.appTheme) private var theme
    @AppStorage("appLanguage") private var language = AppLanguage.system.rawValue
    @State private var selection: UUID?
    @State private var isWorking = false
    @State private var confirmingDiscard = false
    @State private var discardTarget: UUID?
    @State private var operationFailed = false

    private var strings: RecoveryStrings { AppLanguage.from(stored: language).strings.recovery }
    private var selected: UUID? {
        store.drafts.first { $0.id == selection }?.id ?? store.drafts.first?.id
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if store.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if store.drafts.isEmpty {
                Text(strings.empty)
                    .foregroundStyle(theme.colors.secondaryText)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Text(strings.instructions)
                List(store.drafts, selection: $selection) { draft in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(draft.sourceName ?? strings.untitled)
                            .fontWeight(.medium)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Text(draft.updatedAt, format: .dateTime.year().month().day().hour().minute().second())
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                    .tag(draft.id)
                }
                .accessibilityLabel(strings.title)
                HStack {
                    Button(strings.discard) {
                        discardTarget = selected
                        confirmingDiscard = true
                    }
                    Spacer()
                    Button(strings.openCopy, action: openSelected)
                        .keyboardShortcut(.defaultAction)
                }
                .disabled(isWorking || selected == nil)
            }
            if store.hasReadError || operationFailed {
                Label(strings.readError, systemImage: "exclamationmark.triangle")
                    .font(.callout)
            }
        }
        .padding(20)
        .frame(minWidth: 430, minHeight: 270)
        .foregroundStyle(theme.colors.text)
        .onAppear { store.refresh() }
        .onChange(of: store.drafts.map(\.id), initial: true) { _, ids in
            if !ids.contains(where: { $0 == selection }) { selection = ids.first }
        }
        .alert(strings.confirmDiscard, isPresented: $confirmingDiscard, presenting: discardTarget) { id in
            Button(strings.cancel, role: .cancel) {}
            Button(strings.discard, role: .destructive) { discard(id) }
        }
    }

    private func openSelected() {
        guard let id = selected else { return }
        isWorking = true
        let lastDraft = store.drafts.count == 1
        store.openCopy(id) { result in
            isWorking = false
            switch result {
            case .success(let draft):
                newDocument(MarkDocument(
                    text: draft.text, recoveryID: draft.id, recoverySourceName: draft.sourceName
                ))
                if lastDraft { dismissWindow(id: Self.windowID) }
            case .failure:
                operationFailed = true
                store.refresh()
            }
        }
    }

    private func discard(_ id: UUID) {
        isWorking = true
        store.discard(id) { result in
            isWorking = false
            if case .failure = result { operationFailed = true }
        }
    }
}
