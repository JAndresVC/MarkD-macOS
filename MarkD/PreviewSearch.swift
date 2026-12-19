import SwiftUI

struct PreviewSearchMatch: Identifiable, Equatable, Sendable {
    let id: Int
    let blockLine: Int
    let segmentIndex: Int
    let characterRange: Range<Int>

    // Only lists and tables expose nested row IDs. Looking for a nonexistent
    // ID forces SwiftUI to walk the lazy stack, including distant chapters.
    func rowSegment(in content: BlockContent) -> Int? {
        switch content {
        case .bulletList, .orderedList: return segmentIndex
        case .table(let table): return segmentIndex - segmentIndex % table.alignments.count
        default: return nil
        }
    }
}

enum PreviewSearchDirection {
    case next
    case previous
}

struct PreviewFindActions {
    let show: () -> Void
    let next: () -> Void
    let previous: () -> Void
    let canNavigate: Bool
}

private struct PreviewFindActionsKey: FocusedValueKey {
    typealias Value = PreviewFindActions
}

extension FocusedValues {
    var previewFindActions: PreviewFindActions? {
        get { self[PreviewFindActionsKey.self] }
        set { self[PreviewFindActionsKey.self] = newValue }
    }
}

struct PreviewSearchResults: Sendable {
    let matches: [PreviewSearchMatch]
    let matchesByBlock: [Int: [PreviewSearchMatch]]

    init(blocks: [MarkdownBlock], query: String, locale: Locale = .current) {
        let matches = previewSearchMatches(in: blocks, query: query, locale: locale)
        self.matches = matches
        matchesByBlock = Task.isCancelled ? [:] : Dictionary(grouping: matches, by: \.blockLine)
    }
}

func previewSearchMatches(in blocks: [MarkdownBlock], query: String, locale: Locale = .current) -> [PreviewSearchMatch] {
    guard !query.isEmpty else { return [] }

    var matches: [PreviewSearchMatch] = []
    for block in blocks {
        guard !Task.isCancelled else { return [] }
        func search(_ text: String, segmentIndex: Int) {
            guard !Task.isCancelled else { return }
            for range in previewSearchRanges(in: text, query: query, locale: locale) {
                matches.append(PreviewSearchMatch(
                    id: matches.count,
                    blockLine: block.lineNumber,
                    segmentIndex: segmentIndex,
                    characterRange: range
                ))
            }
        }

        switch block.content {
        case .heading(_, let text), .paragraph(let text), .blockquote(let text):
            search(String(text.characters), segmentIndex: 0)
        case .code(let code, _):
            search(code, segmentIndex: 0)
        case .image(let alt, _):
            search(alt, segmentIndex: 0)
        case .bulletList(let items), .orderedList(let items):
            for (index, item) in items.enumerated() {
                search(String(item.text.characters), segmentIndex: index)
            }
        case .table(let table):
            for (row, cells) in table.rows.enumerated() {
                for (column, text) in cells.enumerated() {
                    search(String(text.characters), segmentIndex: row * table.alignments.count + column)
                }
            }
        case .divider:
            break
        }
    }
    return matches
}

func previewSearchIndex(
    after currentIndex: Int,
    total: Int,
    direction: PreviewSearchDirection
) -> Int? {
    guard total > 0 else { return nil }
    let safeIndex = min(max(currentIndex, 0), total - 1)
    switch direction {
    case .next:
        return (safeIndex + 1) % total
    case .previous:
        return (safeIndex - 1 + total) % total
    }
}

// Search emits each block in row order. Skip earlier rows without scanning every match.
func previewRowMatches(in matches: [PreviewSearchMatch], segmentIndex: Int) -> [PreviewSearchMatch] {
    var low = matches.startIndex
    var high = matches.endIndex
    while low < high {
        let mid = low + (high - low) / 2
        if matches[mid].segmentIndex < segmentIndex {
            low = mid + 1
        } else {
            high = mid
        }
    }
    return Array(matches[low...].prefix { $0.segmentIndex == segmentIndex })
}

func applyingPreviewSearchHighlights(
    to source: AttributedString,
    matches: [PreviewSearchMatch],
    activeMatchID: Int?,
    colors: ThemeColors
) -> AttributedString {
    guard !matches.isEmpty else { return source }

    var result = source
    for match in matches {
        let characters = result.characters
        guard let lowerBound = characters.index(
            characters.startIndex,
            offsetBy: match.characterRange.lowerBound,
            limitedBy: characters.endIndex
        ), let upperBound = characters.index(
            characters.startIndex,
            offsetBy: match.characterRange.upperBound,
            limitedBy: characters.endIndex
        ), lowerBound < upperBound else { continue }

        if match.id == activeMatchID {
            result[lowerBound..<upperBound].backgroundColor = colors.selectionBackground
            result[lowerBound..<upperBound].foregroundColor = colors.selectionText
        } else {
            result[lowerBound..<upperBound].backgroundColor = colors.selectionBackground.opacity(0.35)
        }
    }
    return result
}

private func previewSearchRanges(in text: String, query: String, locale: Locale) -> [Range<Int>] {
    var ranges: [Range<Int>] = []
    var searchStart = text.startIndex
    var characterCursor = text.startIndex
    var characterOffset = 0
    let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive, .widthInsensitive]

    while !Task.isCancelled, searchStart < text.endIndex,
          let match = text.range(
              of: query,
              options: options,
              range: searchStart..<text.endIndex,
              locale: locale
          ) {
        // Foundation can match only a scalar within an emoji/combined character.
        // Walk grapheme boundaries monotonically, covering the whole visible
        // character instead of producing an empty Character-offset range.
        guard !match.isEmpty else { break }
        while characterCursor < text.endIndex {
            let next = text.index(after: characterCursor)
            guard next <= match.lowerBound else { break }
            characterCursor = next
            characterOffset += 1
        }
        let lowerBound = characterOffset
        while characterCursor < match.upperBound {
            characterCursor = text.index(after: characterCursor)
            characterOffset += 1
        }
        ranges.append(lowerBound..<characterOffset)
        // Skip the covered grapheme: two matching scalars within one displayed
        // character are one navigable result, not duplicate highlights.
        searchStart = characterCursor
    }
    return ranges
}
