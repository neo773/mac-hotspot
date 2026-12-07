import Darwin
import Foundation

struct SharingGatewayInspector {
    private enum LinkProperty {
        static let active = "Active"
    }

    private static let bridgeInterfaceNamePrefix = "bridge"
    private static let lowestSharingBridgeNumber = 100

    let dynamicStore: DynamicStore

    func isLinkActive(onInterfaceNamed interfaceName: String) -> Bool {
        let linkState = dynamicStore.dictionary(forKey: "State:/Network/Interface/\(interfaceName)/Link")
        return linkState?[LinkProperty.active] as? Bool ?? false
    }

    func gatewayAddress() -> String? {
        var firstInterfaceAddress: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&firstInterfaceAddress) == 0 else {
            return nil
        }
        defer { freeifaddrs(firstInterfaceAddress) }

        for interfaceAddress in sequence(first: firstInterfaceAddress, next: { $0?.pointee.ifa_next }) {
            guard
                let interfaceAddress,
                let socketAddress = interfaceAddress.pointee.ifa_addr,
                socketAddress.pointee.sa_family == sa_family_t(AF_INET),
                isSharingBridge(interfaceNamed: String(cString: interfaceAddress.pointee.ifa_name))
            else {
                continue
            }
            return presentationAddress(of: socketAddress)
        }
        return nil
    }

    private func isSharingBridge(interfaceNamed interfaceName: String) -> Bool {
        guard
            interfaceName.hasPrefix(Self.bridgeInterfaceNamePrefix),
            let bridgeNumber = Int(interfaceName.dropFirst(Self.bridgeInterfaceNamePrefix.count))
        else {
            return false
        }
        return bridgeNumber >= Self.lowestSharingBridgeNumber
    }

    private func presentationAddress(of socketAddress: UnsafeMutablePointer<sockaddr>) -> String? {
        var hostNameBuffer = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        let resolutionStatus = getnameinfo(
            socketAddress,
            socklen_t(socketAddress.pointee.sa_len),
            &hostNameBuffer,
            socklen_t(hostNameBuffer.count),
            nil,
            0,
            NI_NUMERICHOST
        )
        guard resolutionStatus == 0 else {
            return nil
        }
        return String(cString: hostNameBuffer)
    }
}
