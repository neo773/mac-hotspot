import Foundation

struct AccessPointSettingsStore {
    private enum PreferenceKey {
        static let internetSharing = "InternetSharing"
        static let networkNameData = "SSID"
        static let networkNameString = "SSIDString"
        static let security = "SecurityType"
        static let channel = "Channel"
    }

    private let preferencesFile = SystemPreferencesFile(fileName: "com.apple.airport.preferences.plist")

    func save(_ configuration: AccessPointConfiguration) throws {
        let settings: [String: Any] = [
            PreferenceKey.networkNameData: Data(configuration.networkName.utf8),
            PreferenceKey.networkNameString: configuration.networkName,
            PreferenceKey.security: configuration.security.rawValue,
            PreferenceKey.channel: configuration.channel
        ]
        try preferencesFile.setValue(settings, forKey: PreferenceKey.internetSharing)
    }

    func load() throws -> StoredAccessPointSettings? {
        guard
            let settings = try preferencesFile.dictionary(forKey: PreferenceKey.internetSharing),
            let networkName = settings[PreferenceKey.networkNameString] as? String,
            let channel = settings[PreferenceKey.channel] as? Int,
            let security = settings[PreferenceKey.security] as? String
        else {
            return nil
        }
        return StoredAccessPointSettings(networkName: networkName, channel: channel, security: security)
    }
}
