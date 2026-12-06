import SwiftUI
import AppKit

@main
struct MarkDApp: App {
    @NSApplicationDelegateAdaptor(MarkDAppDelegate.self) private var appDelegate
    @AppStorage("appLanguage") private var storedLanguage = AppLanguage.system.rawValue
    @StateObject private var updater = AppUpdater()
    @StateObject private var recovery = RecoveryStore()

    var body: some Scene {
        DocumentGroup(newDocument: MarkDocument()) { file in
            ThemedSceneContent(usesUnifiedDocumentToolbar: true) {
                ContentView(document: file.$document, fileURL: file.fileURL, recovery: recovery)
            }
            .modifier(OfferRecoveryOnLaunch(store: recovery))
        }
        .windowResizability(.contentMinSize)
        .defaultLaunchBehavior(.suppressed)
        .commands {
            UpdateCommands(updater: updater)
            RecoveryCommands()
            FindCommands()
            ViewModeCommands()
            ThemeCommands()
            FontSizeCommands()
        }

        Window(AppLanguage.from(stored: storedLanguage).strings.welcome.windowTitle,
               id: AppIdentity.welcomeWindowID) {
            ThemedSceneContent {
                WelcomeView()
            }
            .modifier(OfferRecoveryOnLaunch(store: recovery))
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
        .defaultSize(width: 900, height: 560)
        .defaultPosition(.center)
        .defaultLaunchBehavior(.presented)
        .restorationBehavior(.disabled)

        Window(AppLanguage.from(stored: storedLanguage).strings.recovery.title,
               id: RecoveryView.windowID) {
            ThemedSceneContent {
                RecoveryView(store: recovery)
            }
        }
        .defaultSize(width: 560, height: 370)
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)

        // Standard Settings scene — enables the "Settings…" item in the app
        // menu with the system Cmd+, shortcut.
        Settings {
            ThemedSceneContent {
                SettingsView()
            }
        }
    }
}

@MainActor
final class MarkDAppDelegate: NSObject, NSApplicationDelegate, NSMenuItemValidation {
    private let nativeSaveAction = #selector(NSDocument.save(_:))
    private var pendingSaves: [ObjectIdentifier: DocumentSaveCompletion] = [:]
    private var saveKeyMonitor: Any?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // SwiftUI must create its document controller before configuring periodic autosaving.
        NSDocumentController.shared.autosavingDelay = 1
        NotificationCenter.default.addObserver(self, selector: #selector(menuWillSendAction(_:)),
                                               name: NSMenu.willSendActionNotification, object: nil)
        saveKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let modifiers = event.modifierFlags.intersection([.command, .option, .shift, .control])
            guard modifiers == .command, event.charactersIgnoringModifiers?.lowercased() == "s",
                  let self, let document = self.currentSaveDocument(in: event.window ?? NSApp.keyWindow) else { return event }
            self.enqueueSave(for: document)
            return nil
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let saveKeyMonitor { NSEvent.removeMonitor(saveKeyMonitor) }
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func menuWillSendAction(_ notification: Notification) {
        // SwiftUI may recreate the Save item. Route the instance AppKit is about to dispatch.
        guard let item = notification.userInfo?["MenuItem"] as? NSMenuItem,
              item.action == nativeSaveAction else { return }
        item.target = self
        item.action = #selector(performQueuedSave(_:))
    }

    func validateMenuItem(_ item: NSMenuItem) -> Bool {
        currentSaveDocument(in: NSApp.keyWindow) != nil
    }

    @objc private func performQueuedSave(_ sender: NSMenuItem) {
        if let document = currentSaveDocument(in: NSApp.keyWindow) { enqueueSave(for: document) }
    }

    private func currentSaveDocument(in window: NSWindow?) -> NSDocument? {
        guard let window, !window.isSheet, window.attachedSheet == nil, NSApp.modalWindow == nil else { return nil }
        let nativeItem = NSMenuItem(title: "", action: nativeSaveAction, keyEquivalent: "s")
        guard let document = NSApp.target(forAction: nativeSaveAction, to: nil, from: nativeItem) as? NSDocument else { return nil }
        return document.validateUserInterfaceItem(nativeItem) ? document : nil
    }

    private func enqueueSave(for document: NSDocument) {
        let id = ObjectIdentifier(document)
        if let pending = pendingSaves[id] {
            pending.saveAgain = true
            return
        }
        let callback = DocumentSaveCompletion()
        pendingSaves[id] = callback
        // Native Save waits synchronously for earlier document activities. Keep the main thread
        // available to finish those activities, then run the same native save inside our turn.
        document.performActivity(withSynchronousWaiting: false) { [weak self, weak document] finish in
            guard let self, let document,
                  NSDocumentController.shared.documents.contains(where: { $0 === document }) else {
                self?.pendingSaves.removeValue(forKey: id)
                finish()
                return
            }
            callback.finished = { [weak self, weak document] saved in
                let saveAgain = self?.pendingSaves.removeValue(forKey: id)?.saveAgain == true
                finish()
                if saved, saveAgain, let document {
                    self?.enqueueSave(for: document)
                }
            }
            document.continueActivity {
                document.save(withDelegate: callback, didSave: #selector(DocumentSaveCompletion.didSave(_:success:context:)),
                              contextInfo: nil)
            }
        }
    }
}

@MainActor
private final class DocumentSaveCompletion: NSObject {
    var saveAgain = false
    var finished: ((Bool) -> Void)?

    @objc func didSave(_ document: NSDocument, success: Bool, context: UnsafeMutableRawPointer?) {
        let completion = finished
        finished = nil
        completion?(success)
    }
}

struct FindCommands: Commands {
    @FocusedValue(\.previewFindActions) private var previewFindActions
    @FocusedValue(\.editorFindController) private var editorFindController
    @FocusedBinding(\.viewMode) private var viewMode: ViewMode?
    @AppStorage("appLanguage") private var storedLanguage: String = AppLanguage.system.rawValue

    private var strings: L10n { AppLanguage.from(stored: storedLanguage).strings }
    private var hasDocument: Bool { viewMode != nil }

    var body: some Commands {
        CommandGroup(after: .pasteboard) {
            Menu(strings.find) {
                Button(strings.findEllipsis) {
                    if viewMode == .preview {
                        previewFindActions?.show()
                    } else {
                        performNativeFindAction(.showFindInterface)
                    }
                }
                .keyboardShortcut("f", modifiers: .command)
                .disabled(!hasDocument)

                Button(strings.findNext) {
                    if viewMode == .preview {
                        previewFindActions?.next()
                    } else {
                        performNativeFindAction(.nextMatch)
                    }
                }
                .keyboardShortcut("g", modifiers: .command)
                .disabled(!hasDocument || (previewFindActions?.canNavigate == false))

                Button(strings.findPrevious) {
                    if viewMode == .preview {
                        previewFindActions?.previous()
                    } else {
                        performNativeFindAction(.previousMatch)
                    }
                }
                .keyboardShortcut("g", modifiers: [.command, .shift])
                .disabled(!hasDocument || (previewFindActions?.canNavigate == false))
            }
        }
    }

    private func performNativeFindAction(_ action: NSTextFinder.Action) {
        editorFindController?.perform(action)
    }
}

struct ViewModeCommands: Commands {
    @FocusedBinding(\.viewMode) private var viewMode: ViewMode?
    @AppStorage("appLanguage") private var storedLanguage: String = AppLanguage.system.rawValue

    private var strings: L10n { AppLanguage.from(stored: storedLanguage).strings }

    var body: some Commands {
        CommandGroup(after: .toolbar) {
            Button(strings.edit) { viewMode = .edit }
                .keyboardShortcut("1", modifiers: .command)
                .disabled(viewMode == nil)
            Button(strings.preview) { viewMode = .preview }
                .keyboardShortcut("2", modifiers: .command)
                .disabled(viewMode == nil)
            Button(strings.raw) { viewMode = .raw }
                .keyboardShortcut("3", modifiers: .command)
                .disabled(viewMode == nil)
        }
    }
}

struct ThemeCommands: Commands {
    @AppStorage("selectedTheme") private var selectedThemeName: String = AppTheme.light.rawValue
    @AppStorage("appLanguage") private var storedLanguage: String = AppLanguage.system.rawValue

    private var strings: L10n { AppLanguage.from(stored: storedLanguage).strings }

    var body: some Commands {
        CommandGroup(after: .toolbar) {
            Divider()
            Picker(strings.theme, selection: $selectedThemeName) {
                ForEach(AppTheme.allCases) { theme in
                    Text(strings.themeName(theme)).tag(theme.rawValue)
                }
            }
        }
    }
}

struct FontSizeCommands: Commands {
    @AppStorage("editorFontSize") private var fontSize: Double = 14
    @AppStorage("appLanguage") private var storedLanguage: String = AppLanguage.system.rawValue

    private var strings: L10n { AppLanguage.from(stored: storedLanguage).strings }

    var body: some Commands {
        CommandGroup(after: .toolbar) {
            Menu(strings.fontSize) {
                Button(strings.increase) { fontSize = min(fontSize + 2, 32) }
                    .keyboardShortcut("=", modifiers: .command)
                Button(strings.decrease) { fontSize = max(fontSize - 2, 10) }
                    .keyboardShortcut("-", modifiers: .command)
                Divider()
                Button(strings.resetToDefault) { fontSize = 14 }
                    .keyboardShortcut("0", modifiers: .command)
            }
        }
    }
}
