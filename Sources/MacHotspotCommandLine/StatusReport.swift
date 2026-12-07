import HotspotKit

struct StatusReport {
    private static let unavailableValue = "none"

    let hotspotStatus: HotspotStatus

    var text: String {
        let accessPointSettings = hotspotStatus.accessPointSettings
        let reportLines = [
            "Hotspot:           \(hotspotStatus.isBroadcasting ? "broadcasting" : "off")",
            "Internet Sharing:  \(hotspotStatus.isInternetSharingEnabled ? "enabled" : "disabled")",
            "Access point link: \(hotspotStatus.isAccessPointActive ? "active" : "inactive")",
            "Gateway address:   \(hotspotStatus.gatewayAddress ?? Self.unavailableValue)",
            "Network name:      \(accessPointSettings?.networkName ?? Self.unavailableValue)",
            "Channel:           \(accessPointSettings.map { String($0.channel) } ?? Self.unavailableValue)",
            "Security:          \(accessPointSettings?.security ?? Self.unavailableValue)"
        ]
        return reportLines.joined(separator: "\n")
    }
}
