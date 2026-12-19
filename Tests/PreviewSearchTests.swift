import Foundation

@main
enum PreviewSearchTests {
    static func main() {
        testSearchUsesRenderedTextAndEveryBlockType()
        testSearchIsCaseAndDiacriticInsensitive()
        testSearchUsesNonOverlappingMatches()
        testSelectionNavigationWraps()
        testPartialGraphemesHaveVisibleRanges()
        testSearchResultGrouping()
        testDerivedCacheIsBoundedAndIndependent()
        testExactSource()
        testTableTaskAndImageSearch()
        testDistantRowMatches()
        testSearchScrollTargets()
        print("PreviewSearchTests: 11 passed")
    }

    private static func testTableTaskAndImageSearch() {
        let blocks = parseBlocks(from: """
        | One | **Café** |
        | --- | ---: |
        | Café | Café |
        - [x] Café
        ![Café](photos/Café.png)
        """)
        let matches = previewSearchMatches(in: blocks, query: "cafe")
        guard matches.map(\.blockLine) == [0, 0, 0, 3, 4],
              matches.map(\.segmentIndex) == [1, 2, 3, 0, 0],
              matches.allSatisfy({ $0.characterRange == 0..<4 }),
              previewSearchMatches(in: blocks, query: "[x]").isEmpty,
              previewSearchMatches(in: blocks, query: "photos").isEmpty else {
            fail("search should index rendered cells, task text and image descriptions exactly once")
        }
    }

    private static func testSearchScrollTargets() {
        let source = """
        # Hit
        Hit

        > Hit
        - Hit
        - [ ] Hit
        1. Hit

        | Name | Hit |
        | --- | --- |
        | Day | Hit |

        ![Hit](pic.png)
        ```
        Hit
        ```
        """
        let blocks = parseBlocks(from: source)
        let byLine = Dictionary(uniqueKeysWithValues: blocks.map { ($0.lineNumber, $0.content) })
        let targets = previewSearchMatches(in: blocks, query: "Hit").map { match in
            match.rowSegment(in: byLine[match.blockLine]!)
        }
        guard targets == [nil, nil, nil, 0, 1, 0, 0, 2, nil, nil] else {
            fail("only lists and tables should request a second scroll to a row")
        }
    }

    private static func testDistantRowMatches() {
        let rows = [0, 0, 1, 3, 3, 3, 12_345, 12_345]
        let matches = rows.enumerated().map { id, row in
            PreviewSearchMatch(id: id, blockLine: 4, segmentIndex: row, characterRange: id..<(id + 1))
        }
        for row in [0, 1, 2, 3, 4, 12_345, 12_346] {
            let actual = previewRowMatches(in: matches, segmentIndex: row)
            guard actual == matches.filter({ $0.segmentIndex == row }) else {
                fail("row lookup changed match IDs or order")
            }
        }
        precondition(previewRowMatches(in: [], segmentIndex: 0).isEmpty)
    }

    private static func testSearchUsesRenderedTextAndEveryBlockType() {
        let blocks = parseBlocks(from: """
        # Alpha

        **Alpha** and alpha.

        > Alpha quote

        - Alpha item
        - second Alpha

        ```swift
        let alpha = "Alpha"
        ```
        """)
        let matches = previewSearchMatches(in: blocks, query: "alpha")

        guard matches.count == 8 else {
            fail("expected 8 rendered matches, got \(matches.count)")
        }
        guard Set(matches.map(\.blockLine)).count == 5 else {
            fail("search did not cover headings, paragraphs, quotes, lists, and code")
        }
        guard matches.filter({ $0.blockLine == 6 }).map(\.segmentIndex) == [0, 1] else {
            fail("list matches did not preserve their item index")
        }
        guard previewSearchMatches(in: blocks, query: "**").isEmpty else {
            fail("Markdown formatting markers should not be searchable in Preview")
        }
    }

    private static func testSearchIsCaseAndDiacriticInsensitive() {
        let blocks = parseBlocks(from: "# Café\n\nCAFÉ cafe")
        let matches = previewSearchMatches(in: blocks, query: "cafe")
        guard matches.count == 3 else {
            fail("case/diacritic-insensitive search returned \(matches.count) matches")
        }
    }

    private static func testSearchUsesNonOverlappingMatches() {
        let blocks = parseBlocks(from: "aaaa")
        let matches = previewSearchMatches(in: blocks, query: "aa")
        guard matches.map(\.characterRange) == [0..<2, 2..<4] else {
            fail("expected two non-overlapping ranges, got \(matches.map(\.characterRange))")
        }
        guard previewSearchMatches(in: blocks, query: "").isEmpty else {
            fail("an empty query should not return matches")
        }
    }

    private static func testSelectionNavigationWraps() {
        guard previewSearchIndex(after: 2, total: 3, direction: .next) == 0,
              previewSearchIndex(after: 0, total: 3, direction: .previous) == 2,
              previewSearchIndex(after: 0, total: 0, direction: .next) == nil else {
            fail("match navigation did not wrap safely")
        }
    }

    private static func testPartialGraphemesHaveVisibleRanges() {
        let cases: [(String, String, [Range<Int>])] = [
            ("👨‍👩‍👧‍👦👨‍👩‍👧‍👦", "👩", [0..<1, 1..<2]),
            ("👩🏽👩🏽", "👩", [0..<1, 1..<2]),
            ("🇨🇷🇨🇷", "🇨", [0..<1, 1..<2]),
            ("ｶﾞｶﾞｶﾞ", "ｶ", [0..<1, 1..<2, 2..<3]),
            ("👩‍👩‍👧‍👧", "👩", [0..<1]),
            ("x👩🏽a👩🏽a", "👩🏽a", [1..<3, 3..<5]),
            ("e\u{301} é", "e", [0..<1, 2..<3]),
            ("Straße STRASSE", "strasse", [0..<6, 7..<14])
        ]
        for (text, query, expected) in cases {
            let actual = previewSearchMatches(in: parseBlocks(from: text), query: query)
                .map(\.characterRange)
            guard actual == expected else {
                fail("\(text) / \(query): expected \(expected), got \(actual)")
            }
        }
    }

    private static func fail(_ message: String) -> Never {
        FileHandle.standardError.write(Data("FAIL: \(message)\n".utf8))
        exit(1)
    }

    private static func testSearchResultGrouping() {
        let blocks = parseBlocks(from: "# Alpha\n\nalpha then alpha\n\nOther")
        let results = PreviewSearchResults(blocks: blocks, query: "ALPHA")
        guard results.matches.map(\.id) == [0, 1, 2],
              results.matchesByBlock[0]?.map(\.id) == [0],
              results.matchesByBlock[2]?.map(\.id) == [1, 2],
              results.matchesByBlock[4] == nil else {
            fail("prepared search results dropped or reordered the matches")
        }
        let empty = PreviewSearchResults(blocks: blocks, query: "")
        guard empty.matches.isEmpty, empty.matchesByBlock.isEmpty else {
            fail("an empty query should not expose the previous matches")
        }
    }

    private static func testDerivedCacheIsBoundedAndIndependent() {
        let cache = DerivedValueCache<String, [MarkdownHeading]>()
        var parses = 0
        func outline(_ source: String) -> [MarkdownHeading] {
            cache.value(for: source) { parses += 1; return parseHeadings(from: source) }
        }
        _ = outline("# one")
        _ = outline("# one")
        guard parses == 1 else { fail("outline was recomputed for unchanged source") }
        guard outline("# two").first?.title == "two", parses == 2 else { fail("stale outline") }
        _ = outline("# one")
        guard parses == 3 else { fail("cache retained historical entries instead of one snapshot") }
    }

    private static func testExactSource() {
        let composed = "caf\u{e9} word"
        let decomposed = "cafe\u{301} word"
        guard composed == decomposed,
              MarkdownSource(composed) != MarkdownSource(decomposed) else {
            fail("source identity did not distinguish exact Unicode bytes")
        }
        let prefix = String(repeating: "Capítulo 👩🏽‍💻 ", count: 1000)
        let a = prefix + composed + decomposed
        let b = prefix + decomposed + composed
        guard a == b, a.utf8.count == b.utf8.count, MarkdownSource(a) != MarkdownSource(b),
              MarkdownSource(a) == MarkdownSource(String(decoding: Array(a.utf8), as: UTF8.self)),
              MarkdownSource("") == MarkdownSource("") else {
            fail("same length or canonical equivalence cannot replace byte equality")
        }
    }
}
