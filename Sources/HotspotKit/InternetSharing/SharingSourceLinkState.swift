import Foundation

struct SharingSourceLinkState {
    private enum AddressProperty {
        static let interfaceName = "InterfaceName"
        static let addresses = "Addresses"
        static let subnetMasks = "SubnetMasks"
    }

    private static let placeholderAddress = "10.255.255.1"
    private static let placeholderSubnetMask = "255.255.255.255"

    let dynamicStore: DynamicStore

    func hasLiveAddress(_ service: SharingSourceService) -> Bool {
        guard let addresses = publishedAddresses(of: service) else {
            return false
        }
        return !addresses.isEmpty && addresses != [Self.placeholderAddress]
    }

    func publishPlaceholderAddressIfNeeded(for service: SharingSourceService) throws {
        guard publishedAddresses(of: service) == nil else {
            return
        }
        let placeholderState: [String: Any] = [
            AddressProperty.interfaceName: service.interfaceName,
            AddressProperty.addresses: [Self.placeholderAddress],
            AddressProperty.subnetMasks: [Self.placeholderSubnetMask]
        ]
        try dynamicStore.setDictionary(placeholderState, forKey: addressStateKey(of: service))
    }

    func withdrawPlaceholderAddress(for service: SharingSourceService) throws {
        guard publishedAddresses(of: service) == [Self.placeholderAddress] else {
            return
        }
        try dynamicStore.removeValue(forKey: addressStateKey(of: service))
    }

    private func publishedAddresses(of service: SharingSourceService) -> [String]? {
        dynamicStore.dictionary(forKey: addressStateKey(of: service))?[AddressProperty.addresses] as? [String]
    }

    private func addressStateKey(of service: SharingSourceService) -> String {
        "State:/Network/Service/\(service.serviceIdentifier)/IPv4"
    }
}
