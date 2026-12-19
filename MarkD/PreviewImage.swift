import AppKit
import Darwin
import ImageIO
import SwiftUI
import UniformTypeIdentifiers

nonisolated enum PreviewImageLoad: Sendable {
    case ready(CGImage)
    case needsAccess
    case unavailable

    static func target(source: String, documentURL: URL?) -> URL? {
        guard let documentURL, documentURL.isFileURL, documentURL.host()?.isEmpty != false,
              let path = relativePath(source) else { return nil }
        return documentURL.deletingLastPathComponent().appending(path: path, directoryHint: .notDirectory)
    }

    static func relativePath(_ source: String) -> String? {
        guard source.utf8.count <= 3 * Int(PATH_MAX), let path = source.removingPercentEncoding,
              path.rangeOfCharacter(from: .controlCharacters) == nil else { return nil }
        // A combining character must never hide a path separator from traversal checks.
        let scalars = path.unicodeScalars
        guard scalars.first != "/", scalars.first != "~", scalars.last != "/",
              !scalars.contains(":"), !scalars.contains("\\") else { return nil }
        let parts = scalars.split(separator: "/").map(String.init).filter { $0 != "." }
        guard !parts.isEmpty, !parts.contains("..") else { return nil }
        return parts.joined(separator: "/")
    }

    static func read(_ target: URL, selected: URL? = nil) -> Self {
        if let selected {
            guard selected.isFileURL, selected.host()?.isEmpty != false,
                  selected.path == target.path else { return .needsAccess }
        }
        let scoped = selected?.startAccessingSecurityScopedResource() == true
        defer { if scoped { selected?.stopAccessingSecurityScopedResource() } }

        // Reject links in any path component during open, without a check/use race.
        let fd = open(target.path, O_RDONLY | O_NONBLOCK | O_NOFOLLOW_ANY | O_CLOEXEC)
        guard fd >= 0 else {
            return (errno == EACCES || errno == EPERM) && selected == nil ? .needsAccess : .unavailable
        }
        let handle = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        defer { try? handle.close() }
        var info = stat()
        let limit = 20 * 1024 * 1024
        guard fstat(fd, &info) == 0, info.st_mode & S_IFMT == S_IFREG,
              info.st_size > 0, info.st_size <= limit, !Task.isCancelled,
              let data = try? handle.read(upToCount: Int(info.st_size) + 1), data.count == info.st_size,
              let source = CGImageSourceCreateWithData(data as CFData, nil),
              let type = CGImageSourceGetType(source) as String?,
              [UTType.png, .jpeg, .gif, .heic, .webP, .tiff, .bmp].contains(where: { $0.identifier == type }),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int,
              width > 0, height > 0, width <= 50_000_000 / height, !Task.isCancelled else {
            return .unavailable
        }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: 1280
        ]
        guard let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
        else { return .unavailable }
        return .ready(thumbnail)
    }
}

struct PreviewImage: View {
    let alt: String
    let source: String
    let documentURL: URL?
    @Environment(\.appTheme) private var theme
    @Environment(\.l10n) private var strings

    var body: some View {
        Group {
            if let target = PreviewImageLoad.target(source: source, documentURL: documentURL) {
                LocalImage(target: target, alt: alt).id(target)
            } else {
                let unsaved = documentURL == nil && PreviewImageLoad.relativePath(source) != nil
                let message = unsaved ? strings.imageSaveFirst : strings.imageLocalOnly
                Label(message, systemImage: "photo")
                    .accessibilityLabel([alt, message].filter { !$0.isEmpty }.joined(separator: ". "))
            }
        }
        .foregroundStyle(theme.colors.secondaryText)
    }
}

private struct LocalImage: View {
    let target: URL
    let alt: String
    @Environment(\.l10n) private var strings
    @State private var result: PreviewImageLoad?
    @State private var selection: URL?
    private var description: String { alt.isEmpty ? target.lastPathComponent : alt }

    var body: some View {
        VStack {
            switch result {
            case .ready(let thumbnail):
                Image(thumbnail, scale: 1, label: Text(description))
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: CGFloat(thumbnail.width), maxHeight: 640, alignment: .leading)
            case .needsAccess:
                VStack(alignment: .leading, spacing: 6) {
                    if selection != nil {
                        Label(strings.imageUnavailable, systemImage: "exclamationmark.circle")
                    }
                    Text(strings.imageChooseExact + " " + target.lastPathComponent)
                        .accessibilityLabel([alt, strings.imageChooseExact + " " + target.lastPathComponent]
                            .filter { !$0.isEmpty }.joined(separator: ". "))
                    Button(strings.imageChoose, action: chooseImage)
                }
            case .unavailable:
                Label(strings.imageUnavailable, systemImage: "photo")
                    .accessibilityLabel(description)
                    .accessibilityValue(strings.imageUnavailable)
            case nil:
                ProgressView().controlSize(.small).accessibilityLabel(description)
            }
        }
        .task(id: selection) {
            let selected = selection
            guard let value = await backgroundMarkdownAnalysis({ [target] in
                PreviewImageLoad.read(target, selected: selected)
            }) else { return }
            result = value
        }
        .onDisappear { result = nil }
    }

    private func chooseImage() {
        guard let window = NSApp.keyWindow, window.attachedSheet == nil else { return }
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.resolvesAliases = false
        panel.directoryURL = target.deletingLastPathComponent()
        panel.message = strings.imageChooseExact + "\n" + target.lastPathComponent
        panel.beginSheetModal(for: window) { response in
            if response == .OK { selection = panel.url }
        }
    }
}
