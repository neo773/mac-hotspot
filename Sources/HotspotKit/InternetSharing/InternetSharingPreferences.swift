import Foundation

struct InternetSharingPreferences {
    private enum PreferenceKey {
        static let networkAddressTranslation = "NAT"
        static let enabled = "Enabled"
        static let wirelessSharing = "AirPort"
        static let sourceServiceIdentifier = "PrimaryService"
        static let sourceInterface = "PrimaryInterface"
        static let sourceInterfaceName = "Device"
        static let sourceInterfaceHardwareKey = "HardwareKey"
        static let sourceInterfaceDisplayName = "PrimaryUserReadable"
        static let sharedInterfaceNames = "SharingDevices"
    }

    private static let enabledValue = 1
    private static let disabledValue = 0

    private let preferencesFile = SystemPreferencesFile(fileName: "com.apple.nat.plist")

    func isEnabled() throws -> Bool {
        try loadSettings()[PreferenceKey.enabled] as? Int == Self.enabledValue
    }

    func sourceServiceIdentifier() throws -> String? {
        try loadSettings()[PreferenceKey.sourceServiceIdentifier] as? String
    }

    func enable(sourceService: SharingSourceService, sharedWirelessInterfaceName: String) throws {
        var settings = try loadSettings()
        var wirelessSharing = settings[PreferenceKey.wirelessSharing] as? [String: Any] ?? [:]
        wirelessSharing[PreferenceKey.enabled] = Self.enabledValue
        settings[PreferenceKey.wirelessSharing] = wirelessSharing
        settings[PreferenceKey.sourceServiceIdentifier] = sourceService.serviceIdentifier
        settings[PreferenceKey.sourceInterface] = [
            PreferenceKey.sourceInterfaceName: sourceService.interfaceName,
            PreferenceKey.enabled: Self.enabledValue,
            PreferenceKey.sourceInterfaceHardwareKey: "",
            PreferenceKey.sourceInterfaceDisplayName: sourceService.displayName
        ] as [String: Any]
        settings[PreferenceKey.sharedInterfaceNames] = [sharedWirelessInterfaceName]
        settings[PreferenceKey.enabled] = Self.enabledValue
        try saveSettings(settings)
    }

    func disable() throws {
        var settings = try loadSettings()
        settings[PreferenceKey.enabled] = Self.disabledValue
        try saveSettings(settings)
    }

    private func loadSettings() throws -> [String: Any] {
        try preferencesFile.dictionary(forKey: PreferenceKey.networkAddressTranslation) ?? [:]
    }

    private func saveSettings(_ settings: [String: Any]) throws {
        try preferencesFile.setValue(settings, forKey: PreferenceKey.networkAddressTranslation)
    }
}
