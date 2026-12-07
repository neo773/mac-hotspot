import Foundation
import SystemConfiguration

struct DynamicStore {
    private static let clientName = "mac-hotspot"

    private let store: SCDynamicStore

    init() throws {
        guard let store = SCDynamicStoreCreate(nil, Self.clientName as CFString, nil, nil) else {
            throw HotspotError.dynamicStoreUnavailable(reason: SystemConfigurationFailure.lastReason())
        }
        self.store = store
    }

    func dictionary(forKey key: String) -> [String: Any]? {
        SCDynamicStoreCopyValue(store, key as CFString) as? [String: Any]
    }

    func keys(matchingPattern pattern: String) -> [String] {
        SCDynamicStoreCopyKeyList(store, pattern as CFString) as? [String] ?? []
    }

    func setDictionary(_ dictionary: [String: Any], forKey key: String) throws {
        guard SCDynamicStoreSetValue(store, key as CFString, dictionary as CFDictionary) else {
            throw HotspotError.dynamicStoreWriteFailed(key: key, reason: SystemConfigurationFailure.lastReason())
        }
    }

    func removeValue(forKey key: String) throws {
        guard SCDynamicStoreRemoveValue(store, key as CFString) else {
            throw HotspotError.dynamicStoreWriteFailed(key: key, reason: SystemConfigurationFailure.lastReason())
        }
    }
}
