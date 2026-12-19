import AppKit
import SwiftUI

// Keep integration windows hidden and simulate only which document is active.
// NSTextView, its first responder, and the native Find bar remain real AppKit.
private final class FindTestWindow: NSWindow {
    var activeDocument = true
    override var isKeyWindow: Bool { activeDocument }
}

@MainActor
private final class FindFixture {
    let controller = EditorFindController()
    let source = "First needle café 日本語\nSecond needle\n"
    let window = FindTestWindow(contentRect: NSRect(x: 0, y: 0, width: 600, height: 400),
                                styleMask: [.titled], backing: .buffered, defer: false)
    var host: NSHostingView<EditorView>!
    var editor: NSTextView!
    var scroll: NSScrollView { editor.enclosingScrollView! }

    init() {
        host = NSHostingView(rootView: view())
        window.contentView = host
        settle()
        editor = findTextView(host)
        require(editor != nil, "editor created")
        window.makeFirstResponder(nil)
        require(window.firstResponder !== editor, "fixture starts without editor focus")
    }

    func view(visible: Bool = true, editable: Bool = true) -> EditorView {
        EditorView(text: .constant(source), scrollToLine: .constant(nil),
                   isEditable: editable, isVisible: visible, findController: controller)
    }

    func settle() {
        host.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
    }
}

@MainActor
private func findTextView(_ view: NSView) -> NSTextView? {
    if let text = view as? NSTextView { return text }
    return view.subviews.lazy.compactMap { findTextView($0) }.first
}

private func require(_ condition: Bool, _ message: String) {
    guard condition else {
        fputs("FAIL: \(message)\n", stderr)
        exit(1)
    }
}

@main
@MainActor
enum EditorFindTests {
    static func main() {
        _ = NSApplication.shared
        findWithoutInitialFocus()
        findInRAWWithoutPreviousFocus()
        onlyActiveWindowFinds()
        hiddenAndDetachedEditorsDoNotFind()
        sheetKeepsItsFocus()
        toggleTaskInPreview()
        undoAcrossModes()
        sceneUndoManager()
        reloadingTasksClearsSceneUndo()
        print("EditorFindTests: 9 passed")
    }

    private static func toggleTaskInPreview() {
        let fixture = FindFixture()
        let document = NSDocument()
        let windowController = NSWindowController(window: fixture.window)
        document.addWindowController(windowController)
        defer { document.removeWindowController(windowController) }
        let original = "\u{feff}- [ ] 👩🏽‍💻\r\ne\u{301}\r  - [X] 同じ\n"
        let expected = "\u{feff}- [ ] 👩🏽‍💻\r\ne\u{301}\r  - [ ] 同じ\n"
        var source = original
        fixture.host.rootView = EditorView(text: Binding(get: { source }, set: { source = $0 }),
            scrollToLine: .constant(nil), isEditable: false, isVisible: false, findController: fixture.controller)
        fixture.settle()
        let selection = NSRange(location: 1, length: 1)
        fixture.editor.setSelectedRange(selection)
        let controller = fixture.controller
        require(controller.togglePreviewTask(in: original.precomposedStringWithCanonicalMapping,
                                             line: 2, column: 5, checked: true) == nil,
                "stale preview cannot edit canonically equivalent source")
        require(controller.togglePreviewTask(in: original, line: 2, column: 4, checked: true) == nil,
                "invalid marker cannot affect the document")
        let updated = controller.togglePreviewTask(in: original, line: 2, column: 5, checked: true)
        require(updated == expected && source.utf8.elementsEqual(expected.utf8),
                "only the requested marker changes in the document binding")
        require(fixture.editor.selectedRange() == selection && !fixture.editor.isEditable,
                "preview preserves the selection and read-only editor")
        fixture.settle()
        let undo = NSMenuItem(title: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        let search = NSSearchField(frame: NSRect(x: 0, y: 0, width: 160, height: 25))
        fixture.host.addSubview(search)
        require(fixture.window.makeFirstResponder(search), "search can receive focus")
        guard let fieldEditor = search.currentEditor() as? NSTextView else {
            preconditionFailure("search lacks a native field editor")
        }
        fieldEditor.insertText("café", replacementRange: NSRange(location: 0, length: 0))
        fixture.settle()
        require(fieldEditor.tryToPerform(Selector(("undo:")), with: undo), "Undo dispatched to focused field")
        fixture.settle()
        require(fieldEditor.string.isEmpty && source == expected, "Undo in Search leaves the task unchanged")
        fixture.window.makeFirstResponder(nil)
        search.removeFromSuperview()
        fixture.settle()
        require(fixture.window.validateMenuItem(undo), "native menu validates Undo in Preview")
        require(fixture.window.undoManager?.canUndo == true, "native menu must find editor undo actions in Preview")
        require(fixture.window.tryToPerform(Selector(("undo:")), with: undo), "window dispatches Undo from Preview")
        fixture.settle()
        require(source.utf8.elementsEqual(original.utf8), "undo restores exact original bytes")
        let redo = NSMenuItem(title: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        require(fixture.window.validateMenuItem(redo), "native menu validates Redo in Preview")
        require(fixture.window.tryToPerform(Selector(("redo:")), with: redo), "window dispatches Redo from Preview")
        fixture.settle()
        require(source.utf8.elementsEqual(expected.utf8), "redo reapplies only the marker")
    }

    private static func sceneUndoManager() {
        let fixture = FindFixture()
        let manager = UndoManager()
        var source = "- [ ] Test"
        fixture.host.rootView = EditorView(text: Binding(get: { source }, set: { source = $0 }),
            scrollToLine: .constant(nil), isEditable: false, isVisible: false, findController: fixture.controller)
        fixture.settle()
        let result = fixture.controller.togglePreviewTask(in: source, line: 0, column: 3,
                                                         checked: false, documentUndoManager: manager)
        fixture.settle()
        require(result == "- [x] Test" && manager.canUndo, "the scene has an explicit undo action")
        require(fixture.editor.undoManager?.canUndo != true, "no duplicate task history in another manager")
        manager.undo()
        require(source == "- [ ] Test", "scene undo restores the document")
        manager.redo()
        require(source == "- [x] Test", "scene redo also updates the binding")
    }

    private static func reloadingTasksClearsSceneUndo() {
        let fixture = FindFixture()
        let manager = UndoManager()
        let unrelated = NSObject()
        var unrelatedUndone = false
        manager.registerUndo(withTarget: unrelated) { _ in unrelatedUndone = true }
        fixture.settle()
        var source = "- [ ] Original"
        func refresh() {
            fixture.host.rootView = EditorView(text: Binding(get: { source }, set: { source = $0 }),
                scrollToLine: .constant(nil), isEditable: false, isVisible: false, findController: fixture.controller)
            fixture.settle()
        }
        refresh()
        let result = fixture.controller.togglePreviewTask(in: source, line: 0, column: 3,
                                                         checked: false, documentUndoManager: manager)
        fixture.settle()
        require(result == "- [x] Original" && manager.canUndo, "task undo should exist before reload")
        let external = "- [x] Otro documento"
        source = external
        refresh()
        require(fixture.editor.string == external, "external replacement must reach the editor")
        if manager.canUndo { manager.undo() }
        require(source == external && fixture.editor.string == external,
                "an earlier scene undo must never toggle an unrelated task after reload")
        require(unrelatedUndone, "discarding task history must leave unrelated actions intact")
    }

    private static func undoAcrossModes() {
        let fixture = FindFixture()
        let original = "\u{feff}- [ ] First\r\n- [x] Second"
        var source = original
        func showEditor(_ visible: Bool) {
            fixture.host.rootView = EditorView(text: Binding(get: { source }, set: { source = $0 }),
                scrollToLine: .constant(nil), isEditable: visible, isVisible: visible, findController: fixture.controller)
            fixture.settle()
        }
        showEditor(true)
        let controller = fixture.controller
        require(controller.togglePreviewTask(in: original, line: 0, column: 4, checked: false) == nil,
                "preview action cannot edit a visible editor")
        fixture.editor.insertText("!", replacementRange: NSRange(location: original.utf16.count, length: 0))
        fixture.settle()
        showEditor(false)
        let edited = original + "!"
        let first = "\u{feff}- [x] First\r\n- [x] Second!"
        let second = "\u{feff}- [x] First\r\n- [ ] Second!"
        require(source == edited, "prior edit preserved when switching to Preview")
        require(controller.togglePreviewTask(in: edited, line: 0, column: 4, checked: false) == first,
                "initial BOM is preserved when checking first task")
        fixture.settle()
        require(controller.togglePreviewTask(in: first, line: 1, column: 3, checked: true) == second,
                "second task can toggle independently")
        fixture.settle()
        for expected in [first, edited, original] {
            fixture.editor.undoManager?.undo()
            fixture.settle()
            require(source == expected && fixture.editor.string == expected, "undo must preserve earlier edits")
        }
        showEditor(true)
        for expected in [edited, first, second] {
            fixture.editor.undoManager?.redo()
            fixture.settle()
            require(source == expected && fixture.editor.string == expected, "redo across modes must preserve prior edits")
        }
    }

    private static func findWithoutInitialFocus() {
        let fixture = FindFixture()
        fixture.controller.perform(.showFindInterface)
        fixture.settle()
        require(fixture.scroll.isFindBarVisible, "Find opens before any click in the editor (QA-06)")
        require(fixture.editor.string == fixture.source, "Find preserves Unicode document text")
    }

    private static func findInRAWWithoutPreviousFocus() {
        let fixture = FindFixture()
        fixture.host.rootView = fixture.view(visible: false, editable: false)
        fixture.settle()
        fixture.host.rootView = fixture.view(editable: false)
        fixture.settle()
        require(fixture.window.firstResponder !== fixture.editor, "RAW has no prior focus restoration")
        fixture.controller.perform(.showFindInterface)
        fixture.settle()
        require(fixture.scroll.isFindBarVisible, "Preview to RAW opens Find without prior focus")
        require(findTextView(fixture.scroll.contentView) === fixture.editor,
                "mode changes retain the same editor")
        require(!fixture.editor.isEditable && fixture.editor.isSelectable,
                "RAW stays selectable and read-only")
    }

    private static func onlyActiveWindowFinds() {
        let first = FindFixture()
        let second = FindFixture()
        first.window.activeDocument = false
        first.controller.perform(.showFindInterface)
        require(!first.scroll.isFindBarVisible, "background document cannot open Find")
        second.controller.perform(.showFindInterface)
        second.settle()
        require(second.scroll.isFindBarVisible && !first.scroll.isFindBarVisible,
                "Find opens only in the active document")
        first.window.activeDocument = true
        second.window.activeDocument = false
        first.controller.perform(.showFindInterface)
        first.settle()
        require(first.scroll.isFindBarVisible, "Find follows the newly active document")
    }

    private static func hiddenAndDetachedEditorsDoNotFind() {
        let fixture = FindFixture()
        fixture.host.rootView = fixture.view(visible: false)
        fixture.settle()
        fixture.controller.perform(.showFindInterface)
        require(!fixture.scroll.isFindBarVisible, "Preview cannot activate hidden native Find")
        fixture.host.rootView = fixture.view()
        fixture.settle()
        // An old representable must not detach a newer editor association.
        fixture.controller.detach(NSTextView())
        fixture.controller.perform(.showFindInterface)
        fixture.settle()
        require(fixture.scroll.isFindBarVisible, "unrelated dismantle preserves the current editor")
        fixture.controller.perform(.hideFindInterface)
        fixture.controller.detach(fixture.editor)
        fixture.controller.perform(.showFindInterface)
        fixture.settle()
        require(!fixture.scroll.isFindBarVisible, "detached editor cannot reopen Find")
    }

    private static func sheetKeepsItsFocus() {
        let fixture = FindFixture()
        let sheet = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 300, height: 100),
                             styleMask: [.titled], backing: .buffered, defer: false)
        fixture.window.beginSheet(sheet)
        defer { fixture.window.endSheet(sheet) }
        require(fixture.window.attachedSheet === sheet, "fixture has an attached sheet")
        let previous = fixture.window.firstResponder
        fixture.controller.perform(.showFindInterface)
        require(!fixture.scroll.isFindBarVisible && fixture.window.firstResponder === previous,
                "Find leaves a document with an attached sheet alone")
    }
}
