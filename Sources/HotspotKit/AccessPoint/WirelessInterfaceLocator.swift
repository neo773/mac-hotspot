import CoreWLAN
import Foundation

struct WirelessInterfaceLocator {
    private static let interfaceListKey = "State:/Network/Interface"
    private static let interfaceListProperty = "Interfaces"
    private static let accessPointInterfaceNamePrefix = "ap"

    let dynamicStore: DynamicStore

    func stationInterfaceName() throws -> String {
        guard let interfaceName = CWWiFiClient.shared().interface()?.interfaceName else {
            throw HotspotError.wirelessInterfaceNotFound
        }
        return interfaceName
    }

    func accessPointInterfaceNames() throws -> [String] {
        let interfaceList = dynamicStore.dictionary(forKey: Self.interfaceListKey)
        let interfaceNames = interfaceList?[Self.interfaceListProperty] as? [String] ?? []
        let accessPointInterfaceNames = interfaceNames.filter { interfaceName in
            interfaceName.hasPrefix(Self.accessPointInterfaceNamePrefix)
                && Int(interfaceName.dropFirst(Self.accessPointInterfaceNamePrefix.count)) != nil
        }
        guard !accessPointInterfaceNames.isEmpty else {
            throw HotspotError.accessPointInterfaceNotFound
        }
        return accessPointInterfaceNames
    }
}
