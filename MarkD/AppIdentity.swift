import Foundation

enum AppIdentity {
    static let welcomeWindowID = "welcome"

    static var versionDescription: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        guard let channel = Bundle.main.object(forInfoDictionaryKey: "MarkDReleaseChannel") as? String,
              channel != "Stable" else { return version }
        return "\(version) \(channel)"
    }
}
