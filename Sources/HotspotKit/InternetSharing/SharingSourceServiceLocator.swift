import Foundation

struct SharingSourceServiceLocator {
    private enum InterfaceProperty {
        static let deviceName = "DeviceName"
        static let hardwareType = "Type"
        static let displayName = "UserDefinedName"
    }

    private static let serviceInterfaceKeyPattern = "Setup:/Network/Service/[^/]+/Interface"
    private static let serviceIdentifierKeyComponentIndex = 3
    private static let wiredHardwareType = "Ethernet"
    private static let bridgeInterfaceNamePrefix = "bridge"

    let dynamicStore: DynamicStore
    let sourceLinkState: SharingSourceLinkState

    func locate(preferredServiceIdentifier: String?, excludingInterfaceNames excludedInterfaceNames: [String]) throws -> SharingSourceService {
        let wiredServices = allWiredServices().filter { service in
            !excludedInterfaceNames.contains(service.interfaceName)
        }
        if let preferredServiceIdentifier {
            guard let preferredService = wiredServices.first(where: { $0.serviceIdentifier == preferredServiceIdentifier }) else {
                throw HotspotError.sourceServiceNotFound
            }
            return preferredService
        }
        guard let bestService = wiredServices.min(by: { selectionRank(of: $0) < selectionRank(of: $1) }) else {
            throw HotspotError.sourceServiceNotFound
        }
        return bestService
    }

    func service(withIdentifier serviceIdentifier: String) -> SharingSourceService? {
        allWiredServices().first { $0.serviceIdentifier == serviceIdentifier }
    }

    private func allWiredServices() -> [SharingSourceService] {
        dynamicStore.keys(matchingPattern: Self.serviceInterfaceKeyPattern)
            .sorted()
            .compactMap(wiredService(fromInterfaceKey:))
    }

    private func wiredService(fromInterfaceKey interfaceKey: String) -> SharingSourceService? {
        let keyComponents = interfaceKey.split(separator: "/")
        guard
            keyComponents.count > Self.serviceIdentifierKeyComponentIndex,
            let interface = dynamicStore.dictionary(forKey: interfaceKey),
            interface[InterfaceProperty.hardwareType] as? String == Self.wiredHardwareType,
            let interfaceName = interface[InterfaceProperty.deviceName] as? String
        else {
            return nil
        }
        return SharingSourceService(
            serviceIdentifier: String(keyComponents[Self.serviceIdentifierKeyComponentIndex]),
            interfaceName: interfaceName,
            displayName: interface[InterfaceProperty.displayName] as? String ?? interfaceName
        )
    }

    private func selectionRank(of service: SharingSourceService) -> Int {
        if sourceLinkState.hasLiveAddress(service) {
            return 0
        }
        if service.interfaceName.hasPrefix(Self.bridgeInterfaceNamePrefix) {
            return 1
        }
        return 2
    }
}
