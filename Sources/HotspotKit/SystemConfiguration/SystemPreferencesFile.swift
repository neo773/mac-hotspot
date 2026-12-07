import Foundation
import SystemConfiguration

struct SystemPreferencesFile {
    private static let clientName = "mac-hotspot"

    let fileName: String

    func dictionary(forKey key: String) throws -> [String: Any]? {
        let preferences = try openPreferences()
        return SCPreferencesGetValue(preferences, key as CFString) as? [String: Any]
    }

    func setValue(_ value: [String: Any], forKey key: String) throws {
        let preferences = try openPreferences()
        guard SCPreferencesLock(preferences, true) else {
            throw writeFailure()
        }
        defer { SCPreferencesUnlock(preferences) }
        guard
            SCPreferencesSetValue(preferences, key as CFString, value as CFDictionary),
            SCPreferencesCommitChanges(preferences),
            SCPreferencesApplyChanges(preferences)
        else {
            throw writeFailure()
        }
    }

    private func openPreferences() throws -> SCPreferences {
        guard let preferences = SCPreferencesCreate(nil, Self.clientName as CFString, fileName as CFString) else {
            throw HotspotError.preferencesUnavailable(fileName: fileName, reason: SystemConfigurationFailure.lastReason())
        }
        return preferences
    }

    private func writeFailure() -> HotspotError {
        HotspotError.preferencesWriteFailed(fileName: fileName, reason: SystemConfigurationFailure.lastReason())
    }
}
