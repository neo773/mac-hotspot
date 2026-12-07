import Foundation

public enum HotspotError: LocalizedError, Equatable {
    case invalidNetworkName
    case invalidPassword
    case invalidChannel
    case wirelessInterfaceNotFound
    case accessPointInterfaceNotFound
    case sourceServiceNotFound
    case dynamicStoreUnavailable(reason: String)
    case dynamicStoreWriteFailed(key: String, reason: String)
    case preferencesUnavailable(fileName: String, reason: String)
    case preferencesWriteFailed(fileName: String, reason: String)
    case passwordStoreUnavailable
    case passwordStoreRejected(interfaceName: String, statusCode: Int)
    case startupTimedOut(seconds: Int)

    public var errorDescription: String? {
        switch self {
        case .invalidNetworkName:
            return "The network name must be between 1 and 32 bytes of UTF-8."
        case .invalidPassword:
            return "The password must be between 8 and 63 characters."
        case .invalidChannel:
            return "The channel must be a positive Wi-Fi channel number."
        case .wirelessInterfaceNotFound:
            return "No Wi-Fi interface was found on this Mac."
        case .accessPointInterfaceNotFound:
            return "No access point interface was found on this Mac."
        case .sourceServiceNotFound:
            return "No wired network service is available to act as the sharing source."
        case .dynamicStoreUnavailable(let reason):
            return "The system configuration dynamic store is unavailable: \(reason)"
        case .dynamicStoreWriteFailed(let key, let reason):
            return "Writing \(key) to the dynamic store failed: \(reason)"
        case .preferencesUnavailable(let fileName, let reason):
            return "Opening \(fileName) failed: \(reason)"
        case .preferencesWriteFailed(let fileName, let reason):
            return "Writing \(fileName) failed: \(reason)"
        case .passwordStoreUnavailable:
            return "The CoreWLAN access point password function is not available on this macOS version."
        case .passwordStoreRejected(let interfaceName, let statusCode):
            return "Storing the access point password for \(interfaceName) failed with status \(statusCode)."
        case .startupTimedOut(let seconds):
            return "The hotspot did not come up within \(seconds) seconds. Internet Sharing was turned off again."
        }
    }
}
