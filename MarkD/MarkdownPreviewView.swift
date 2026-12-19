import SwiftUI

// MARK: - Main View

@Observable
final class PreviewDocumentCache {
    var prepared: (source: MarkdownSource, blocks: [MarkdownBlock])?
}

private struct PreviewSearchRequest: Equatable {
    let source: MarkdownSource
    let query: String
    let locale: Locale
}

private struct PreviewMatchNavigation: Equatable {
    let match: PreviewSearchMatch
    let request: Int
}

struct MarkdownPreviewView: View {
    let markdown: String
    @Binding var scrollToLine: Int?
    var documentURL: URL? = nil
    var toggleTask: ((String, TaskMarker) -> String?)? = nil
    var documentCache: PreviewDocumentCache? = nil
    @State private var searchText = ""
    @State private var isSearchPresented = false
    @State private var activeMatchIndex = 0
    @State private var localCache = PreviewDocumentCache()
    @State private var pendingTaskEdit: MarkdownSource?
    @State private var searchResult: (request: PreviewSearchRequest, result: PreviewSearchResults)?
    @State private var revealRequest = 0
    @FocusState private var isSearchFieldFocused: Bool
    @Environment(\.appTheme) private var theme
    @Environment(\.editorFontSize) private var fontSize
    @Environment(\.l10n) private var strings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let source = MarkdownSource(markdown)
        let cache = documentCache ?? localCache
        let prepared = cache.prepared
        let isReady = prepared?.source == source
        // Task markers do not change searchable text or source line numbers.
        let isToggling = !isReady && pendingTaskEdit == source
        let displayed = isReady || isToggling ? prepared : nil
        let effectiveQuery = isSearchPresented ? searchText : ""
        let request = displayed.flatMap { snapshot in
            effectiveQuery.isEmpty ? nil : PreviewSearchRequest(
                source: snapshot.source, query: effectiveQuery, locale: .current
            )
        }
        let result = searchResult?.request == request ? searchResult?.result : nil
        let isSearching = !effectiveQuery.isEmpty && result == nil
        let blocks = displayed?.blocks ?? []
        let matches = result?.matches ?? []
        let activeMatch = matches.indices.contains(activeMatchIndex) ? matches[activeMatchIndex] : nil
        let navigation = activeMatch.map { PreviewMatchNavigation(match: $0, request: revealRequest) }

        ScrollViewReader { proxy in
            ScrollView(.vertical) {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(blocks) { block in
                        MarkdownBlockView(
                            block: block,
                            documentURL: documentURL,
                            toggleTask: { marker in
                                guard isReady else { return }
                                DispatchQueue.main.async {
                                    guard cache.prepared?.source == source, pendingTaskEdit == nil,
                                          let updated = toggleTask?(source.text, marker) else { return }
                                    pendingTaskEdit = MarkdownSource(updated)
                                }
                            },
                            searchMatches: result?.matchesByBlock[block.lineNumber] ?? [],
                            activeMatchID: activeMatch?.blockLine == block.lineNumber ? activeMatch?.id : nil
                        )
                        .environment(\.previewSearchRevealRequest,
                                     activeMatch?.blockLine == block.lineNumber ? revealRequest : 0)
                    }
                }
                .padding(.horizontal, 40)
                .padding(.vertical, 24)
                .frame(maxWidth: 720, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: isReady ? scrollToLine : nil, initial: true) { _, newVal in
                guard let line = newVal else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                    proxy.scrollTo(line, anchor: .top)
                }
                DispatchQueue.main.async { if scrollToLine == line { scrollToLine = nil } }
            }
            .onChange(of: navigation) { _, next in
                guard let next else { return }
                let match = next.match
                // The active block may have moved offscreen since the last command,
                // even when the requested match is in the same block.
                proxy.scrollTo(match.blockLine, anchor: .top)
                guard let block = blocks.first(where: { $0.lineNumber == match.blockLine }),
                      let segment = match.rowSegment(in: block.content) else { return }
                DispatchQueue.main.async {
                    guard isSearchPresented, activeMatchIndex == match.id,
                          searchText == effectiveQuery, revealRequest == next.request,
                          cache.prepared?.source == displayed?.source else { return }
                    proxy.scrollTo(PreviewListRowID(blockLine: match.blockLine,
                                                   segmentIndex: segment), anchor: .top)
                }
            }
        }
        .background(theme.colors.background)
        .overlay {
            if !isReady && !isToggling { ProgressView(strings.loadingDocument) }
        }
        .task(id: source) {
            guard cache.prepared?.source != source,
                  let blocks = await backgroundMarkdownAnalysis({ parseBlocks(from: source.text) }) else { return }
            if pendingTaskEdit == source, let searchResult, searchResult.request.source == cache.prepared?.source {
                // A checkbox edit changes no match. Retag the results without jumping.
                self.searchResult = (PreviewSearchRequest(source: source, query: searchResult.request.query,
                                                          locale: searchResult.request.locale), searchResult.result)
            }
            cache.prepared = (source, blocks)
            pendingTaskEdit = nil
        }
        .task(id: request) {
            guard let request, let displayed else {
                searchResult = nil
                activeMatchIndex = 0
                return
            }
            guard searchResult?.request != request else { return }
            // Coalesce typing and stop scanning when a newer query replaces this one.
            do { try await Task.sleep(for: .milliseconds(75)) } catch { return }
            let blocks = displayed.blocks
            guard let found = await backgroundMarkdownAnalysis({
                PreviewSearchResults(blocks: blocks, query: request.query, locale: request.locale)
            }) else { return }
            activeMatchIndex = 0
            searchResult = (request, found)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if isSearchPresented {
                searchBar(matchCount: matches.count, isSearching: isSearching)
            }
        }
        .focusedSceneValue(\.previewFindActions, PreviewFindActions(
            show: { showSearch() },
            next: {
                if isSearchPresented {
                    selectMatch(.next, total: matches.count)
                } else {
                    showSearch()
                }
            },
            previous: {
                if isSearchPresented {
                    selectMatch(.previous, total: matches.count)
                } else {
                    showSearch()
                }
            },
            canNavigate: !matches.isEmpty
        ))
    }

    private func selectMatch(_ direction: PreviewSearchDirection, total: Int) {
        guard let newIndex = previewSearchIndex(
            after: activeMatchIndex,
            total: total,
            direction: direction
        ) else { return }
        activeMatchIndex = newIndex
        revealRequest &+= 1
    }

    private func showSearch() {
        isSearchPresented = true
        DispatchQueue.main.async {
            isSearchFieldFocused = true
        }
    }

    private func closeSearch() {
        isSearchFieldFocused = false
        isSearchPresented = false
    }

    private func searchBar(matchCount: Int, isSearching: Bool) -> some View {
        HStack(spacing: 6) {
            Spacer(minLength: 20)

            TextField(strings.findInPreview, text: $searchText)
                .textFieldStyle(.roundedBorder)
                .focused($isSearchFieldFocused)
                .frame(minWidth: 140, idealWidth: 220, maxWidth: 280)
                .onSubmit {
                    selectMatch(.next, total: matchCount)
                }

            if isSearching {
                ProgressView()
                    .accessibilityLabel(strings.searchingPreview)
                    .frame(minWidth: 34)
            } else {
                Text(matchCount == 0
                     ? (searchText.isEmpty ? "0/0" : strings.noMatches)
                     : "\(activeMatchIndex + 1)/\(matchCount)")
                    .foregroundStyle(theme.colors.secondaryText)
                    .monospacedDigit()
                    .frame(minWidth: 34)
            }

            Button {
                selectMatch(.previous, total: matchCount)
            } label: {
                Image(systemName: "chevron.up")
            }
            .disabled(matchCount == 0)
            .help(strings.findPrevious)
            .accessibilityLabel(strings.findPrevious)

            Button {
                selectMatch(.next, total: matchCount)
            } label: {
                Image(systemName: "chevron.down")
            }
            .disabled(matchCount == 0)
            .help(strings.findNext)
            .accessibilityLabel(strings.findNext)

            Button {
                closeSearch()
            } label: {
                Image(systemName: "xmark")
            }
            .help(strings.closeSearch)
            .accessibilityLabel(strings.closeSearch)
        }
        .controlSize(.small)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(.ultraThinMaterial)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(theme.colors.divider)
                .frame(height: 1)
        }
        .onExitCommand {
            closeSearch()
        }
    }
}

// MARK: - Block Renderers

private struct MarkdownBlockView: View {
    let block: MarkdownBlock
    let documentURL: URL?
    let toggleTask: (TaskMarker) -> Void
    let searchMatches: [PreviewSearchMatch]
    let activeMatchID: Int?
    @Environment(\.appTheme) private var theme
    @Environment(\.editorFontSize) private var fontSize

    var body: some View {
        switch block.content {
        case .heading(let level, let text):
            HeadingView(
                level: level,
                text: text,
                searchMatches: searchMatches,
                activeMatchID: activeMatchID
            )
        case .paragraph(let attr):
            PreviewSearchText(text: highlighted(attr, segmentIndex: 0),
                              matches: searchMatches, activeMatchID: activeMatchID)
                .font(.system(size: fontSize))
                .foregroundStyle(theme.colors.text)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 12)
        case .code(let code, let language):
            CodeBlockView(
                code: code,
                language: language,
                searchMatches: searchMatches,
                activeMatchID: activeMatchID
            )
        case .blockquote(let attr):
            BlockquoteView(
                attributed: attr,
                searchMatches: searchMatches,
                activeMatchID: activeMatchID
            )
        case .bulletList(let items):
            ListBlockView(
                blockLine: block.lineNumber,
                items: items,
                ordered: false,
                searchMatches: searchMatches,
                activeMatchID: activeMatchID,
                toggleTask: toggleTask
            )
        case .orderedList(let items):
            ListBlockView(
                blockLine: block.lineNumber,
                items: items,
                ordered: true,
                searchMatches: searchMatches,
                activeMatchID: activeMatchID,
                toggleTask: toggleTask
            )
        case .image(let alt, let source):
            VStack(spacing: 6) {
                PreviewImage(alt: alt, source: source, documentURL: documentURL)
                if !alt.isEmpty {
                    PreviewSearchText(text: highlighted(AttributedString(alt), segmentIndex: 0),
                                      matches: searchMatches, activeMatchID: activeMatchID)
                        .font(.system(size: fontSize))
                        .foregroundStyle(theme.colors.secondaryText)
                        .textSelection(.enabled)
                        .accessibilityHidden(true) // The image already exposes its description.
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 12)
        case .table(let table):
            tableView(table)
        case .divider:
            Rectangle()
                .fill(theme.colors.divider)
                .frame(height: 1)
                .padding(.vertical, 12)
        }
    }

    private func tableView(_ table: MarkdownTable) -> some View {
        let width = max(100, min(fontSize * 13, 630 / CGFloat(table.alignments.count)))
        return ScrollView(.horizontal) {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(table.rows.indices, id: \.self) { row in
                    let base = row * table.alignments.count
                    HStack(alignment: .top, spacing: 0) {
                        ForEach(table.alignments.indices, id: \.self) { column in
                            let cells = table.rows[row]
                            let text = cells.indices.contains(column) ? cells[column] : AttributedString()
                            let alignment = table.alignments[column]
                            let hits = previewRowMatches(in: searchMatches, segmentIndex: base + column)
                            PreviewSearchText(text: applyingPreviewSearchHighlights(
                                to: text.applyingMarkdownTheme(theme.colors), matches: hits,
                                activeMatchID: activeMatchID, colors: theme.colors
                            ), matches: hits, activeMatchID: activeMatchID)
                                .font(.system(size: fontSize, weight: row == 0 ? .semibold : .regular))
                                .foregroundStyle(theme.colors.text)
                                .textSelection(.enabled)
                                .accessibilityAddTraits(row == 0 ? .isHeader : [])
                                .multilineTextAlignment(alignment == .center ? .center : alignment == .trailing ? .trailing : .leading)
                                .padding(8)
                                .frame(width: width, alignment: alignment == .center ? .center : alignment == .trailing ? .trailing : .leading)
                        }
                    }
                    .background(row == 0 ? theme.colors.codeBackground : Color.clear)
                    .overlay(alignment: .bottom) { Rectangle().fill(theme.colors.divider).frame(height: 1) }
                    .id(PreviewListRowID(blockLine: block.lineNumber, segmentIndex: base))
                }
            }
        }
        .padding(.bottom, 12)
    }

    private func highlighted(_ text: AttributedString, segmentIndex: Int) -> AttributedString {
        applyingPreviewSearchHighlights(
            to: text.applyingMarkdownTheme(theme.colors),
            matches: previewRowMatches(in: searchMatches, segmentIndex: segmentIndex),
            activeMatchID: activeMatchID,
            colors: theme.colors
        )
    }
}

private struct HeadingView: View {
    let level: Int
    let text: AttributedString
    let searchMatches: [PreviewSearchMatch]
    let activeMatchID: Int?
    @Environment(\.appTheme) private var theme
    @Environment(\.editorFontSize) private var fontSize

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            PreviewSearchText(text: accessibleThemedText,
                              matches: searchMatches, activeMatchID: activeMatchID)
                // On macOS the header trait exposes AXHeading, while the
                // attributed-string value preserves the exact H1...H6 level.
                .accessibilityAddTraits(.isHeader)
                .accessibilityHeading(swiftUIHeadingLevel(for: level))
                .font(headingFont)
                .foregroundStyle(theme.colors.heading)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
            if level == 2 {
                Rectangle()
                    .fill(theme.colors.divider)
                    .frame(height: 1)
            }
        }
        .padding(.top, level <= 2 ? 20 : 12)
        .padding(.bottom, 6)
    }

    private var headingFont: Font {
        // Scale proportionally relative to base font size (default 14pt)
        let base = fontSize
        switch level {
        case 1: return .system(size: base * 2.0,    weight: .bold)
        case 2: return .system(size: base * 1.571,  weight: .semibold)
        case 3: return .system(size: base * 1.286,  weight: .semibold)
        case 4: return .system(size: base * 1.143,  weight: .semibold)
        case 5: return .system(size: base * 1.0,    weight: .semibold)
        default: return .system(size: base * 0.929, weight: .semibold)
        }
    }

    private var accessibleThemedText: AttributedString {
        textMarkingMarkdownHeading(
            applyingPreviewSearchHighlights(
                to: text.applyingMarkdownTheme(theme.colors),
                matches: searchMatches,
                activeMatchID: activeMatchID,
                colors: theme.colors
            ),
            level: level
        )
    }
}

private struct CodeBlockView: View {
    let code: String
    let language: String
    let searchMatches: [PreviewSearchMatch]
    let activeMatchID: Int?
    @Environment(\.appTheme) private var theme
    @Environment(\.editorFontSize) private var fontSize

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            PreviewSearchText(text: applyingPreviewSearchHighlights(
                to: SyntaxHighlighter.highlight(code, language: language, colors: theme.colors),
                matches: searchMatches,
                activeMatchID: activeMatchID,
                colors: theme.colors
            ), matches: searchMatches, activeMatchID: activeMatchID)
                .font(.system(size: max(fontSize - 1, 10), design: .monospaced))
                .foregroundStyle(theme.colors.text)
                .textSelection(.enabled)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(theme.colors.codeBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(theme.colors.codeBorder, lineWidth: 1)
                )
        )
        .padding(.bottom, 12)
    }
}

private struct BlockquoteView: View {
    let attributed: AttributedString
    let searchMatches: [PreviewSearchMatch]
    let activeMatchID: Int?
    @Environment(\.appTheme) private var theme
    @Environment(\.editorFontSize) private var fontSize

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            RoundedRectangle(cornerRadius: 2)
                .fill(theme.colors.blockquoteBorder)
                .frame(width: 3)
                .padding(.trailing, 12)
            PreviewSearchText(text: applyingPreviewSearchHighlights(
                to: attributed.applyingMarkdownTheme(theme.colors),
                matches: searchMatches,
                activeMatchID: activeMatchID,
                colors: theme.colors
            ), matches: searchMatches, activeMatchID: activeMatchID)
                .font(.system(size: fontSize))
                .foregroundStyle(theme.colors.secondaryText)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.bottom, 12)
    }
}

struct PreviewListRowID: Hashable {
    let blockLine: Int
    let segmentIndex: Int
}

struct ListBlockView: View {
    let blockLine: Int
    let items: [ListItem]
    let ordered: Bool
    let searchMatches: [PreviewSearchMatch]
    let activeMatchID: Int?
    @Environment(\.appTheme) private var theme
    @Environment(\.editorFontSize) private var fontSize

    @Environment(\.l10n) private var strings
    var toggleTask: ((TaskMarker) -> Void)? = nil

    private func bulletSymbol(for indent: Int) -> String {
        switch indent % 3 {
        case 0:  return "•"
        case 1:  return "◦"
        default: return "▪"
        }
    }

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 4) {
            ForEach(items.indices, id: \.self) { index in
                let item = items[index]
                let matches = previewRowMatches(in: searchMatches, segmentIndex: index)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    if ordered || item.task == nil {
                        Text(ordered ? "\(item.displayNumber ?? 1)." : bulletSymbol(for: item.indent))
                            .font(.system(size: fontSize))
                            .foregroundStyle(theme.colors.secondaryText)
                            .monospacedDigit()
                            .frame(minWidth: ordered ? 20 : 10, alignment: .trailing)
                    }
                    if let task = item.task {
                        Toggle(isOn: Binding(get: { task.checked }, set: { checked in
                            if checked != task.checked { toggleTask?(task) }
                        })) {
                            Text(item.text.characters.isEmpty ? strings.taskLabel : String(item.text.characters))
                        }
                        .toggleStyle(.checkbox)
                        .labelsHidden()
                        .tint(theme.colors.accent)
                        .disabled(toggleTask == nil)
                    }
                    PreviewSearchText(text: applyingPreviewSearchHighlights(
                        to: item.text.applyingMarkdownTheme(theme.colors),
                        matches: matches,
                        activeMatchID: activeMatchID,
                        colors: theme.colors
                    ), matches: matches,
                                      activeMatchID: activeMatchID)
                        .font(.system(size: fontSize))
                        .foregroundStyle(theme.colors.text)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.leading, CGFloat(item.indent) * 20)
                .id(PreviewListRowID(blockLine: blockLine, segmentIndex: index))
            }
        }
        .padding(.bottom, 12)
    }
}

// MARK: - Preview

#Preview {
    MarkdownPreviewView(markdown: """
    # Hello, MarkD!

    This is **bold**, *italic*, and `inline code`.

    ## A Section

    > A blockquote with *emphasis* and **strong** text.

    - Bullet one
    - Bullet **two**
    - Bullet three

    1. First item
    2. Second item
    3. Third item

    ```swift
    let greeting = "Hello, World!"
    print(greeting)
    ```

    ---

    A [link](https://apple.com) and ~~strikethrough~~ text.
    """, scrollToLine: .constant(nil))
    .frame(width: 600, height: 500)
}
