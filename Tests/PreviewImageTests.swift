import Foundation
import ImageIO
import UniformTypeIdentifiers

@main
enum PreviewImageTests {
    static func main() throws {
        let directory = URL(filePath: CommandLine.arguments[1], directoryHint: .isDirectory)
        let document = directory.appending(path: "note.md")
        let assets = directory.appending(path: "assets", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: assets, withIntermediateDirectories: false)
        let png = assets.appending(path: "café 日本.png")
        let source = "./assets/café%20日本.png"
        precondition(PreviewImageLoad.target(source: source, documentURL: document)?.path == png.path)
        precondition(PreviewImageLoad.target(source: source, documentURL: nil) == nil)
        for invalid in ["", ".", "/tmp/a.png", "//cdn.invalid/a", "file:///a", "https://a",
                        "data:image/png,a", "../outside", "a/%2E%2E%2Foutside", "%2Fabsolute",
                        "~user/file.png", "../%CC%81escape", "a%00.jpg", "a%5Cb.jpg", "https%3A//a"] {
            precondition(PreviewImageLoad.target(source: invalid, documentURL: document) == nil,
                         "Unexpected image path: \(invalid)")
        }

        let context = CGContext(data: nil, width: 2400, height: 1200, bitsPerComponent: 8,
                                bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let destination = CGImageDestinationCreateWithURL(png as CFURL, UTType.png.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, context.makeImage()!, nil)
        precondition(CGImageDestinationFinalize(destination))
        let decomposed = URL(filePath: png.path.decomposedStringWithCanonicalMapping)
        for selection in [nil, png, decomposed] {
            guard case .ready(let image) = PreviewImageLoad.read(png, selected: selection) else {
                preconditionFailure("Valid local PNG failed")
            }
            precondition(image.width == 1280 && image.height == 640)
        }

        let other = directory.appending(path: png.lastPathComponent)
        try FileManager.default.copyItem(at: png, to: other)
        guard case .needsAccess = PreviewImageLoad.read(png, selected: other) else {
            preconditionFailure("Different file accepted")
        }
        let link = directory.appending(path: "alias")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: assets)
        let broken = assets.appending(path: "broken.jpg")
        try Data("invalid image".utf8).write(to: broken)
        let large = directory.appending(path: "oversize.png")
        try FileManager.default.copyItem(at: png, to: large)
        let handle = try FileHandle(forWritingTo: large)
        try handle.truncate(atOffset: 20 * 1024 * 1024 + 1)
        try handle.close()
        for file in [broken, large, assets, link.appending(path: png.lastPathComponent), directory.appending(path: "missing")] {
            guard case .unavailable = PreviewImageLoad.read(file) else {
                preconditionFailure("Invalid image accepted")
            }
        }
        print("PreviewImageTests: paths, local PNG, downsampling, selection and invalid images passed")
    }
}
