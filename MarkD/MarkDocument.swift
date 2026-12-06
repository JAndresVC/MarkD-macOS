import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static var markdownText: UTType {
        UTType(importedAs: "net.daringfireball.markdown", conformingTo: .plainText)
    }
}

struct MarkDocument: FileDocument {
    var text: String
    let recoveryID: UUID?
    let recoverySourceName: String?

    static var readableContentTypes: [UTType] { [.markdownText, .plainText] }
    static var writableContentTypes: [UTType] { [.markdownText, .plainText] }

    init(text: String = "", recoveryID: UUID? = nil, recoverySourceName: String? = nil) {
        self.text = text
        self.recoveryID = recoveryID
        self.recoverySourceName = recoverySourceName
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents
        else { throw CocoaError(.fileReadCorruptFile) }
        try self.init(data: data)
    }

    init(data: Data) throws {
        // Foundation's encoding initializer strips a UTF-8 BOM. Validate without changing source bytes.
        guard let string = String(validating: data, as: UTF8.self)
        else { throw CocoaError(.fileReadCorruptFile) }
        self.init(text: string)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        fileWrapper()
    }

    func fileWrapper() -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }

}
