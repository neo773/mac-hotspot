public struct HotspotStatus: Equatable, Sendable {
    public let isInternetSharingEnabled: Bool
    public let isAccessPointActive: Bool
    public let gatewayAddress: String?
    public let accessPointSettings: StoredAccessPointSettings?

    public var isBroadcasting: Bool {
        isInternetSharingEnabled && isAccessPointActive && gatewayAddress != nil
    }
}
