import Foundation

public struct HotspotController {
    public static let defaultStartupTimeoutSeconds = 45

    private static let preferenceSettleSeconds: TimeInterval = 3
    private static let statusPollSeconds: TimeInterval = 1

    private let wirelessInterfaceLocator: WirelessInterfaceLocator
    private let sourceServiceLocator: SharingSourceServiceLocator
    private let sourceLinkState: SharingSourceLinkState
    private let gatewayInspector: SharingGatewayInspector
    private let accessPointSettingsStore = AccessPointSettingsStore()
    private let accessPointPasswordStore = AccessPointPasswordStore()
    private let internetSharingPreferences = InternetSharingPreferences()

    public init() throws {
        let dynamicStore = try DynamicStore()
        let sourceLinkState = SharingSourceLinkState(dynamicStore: dynamicStore)
        self.sourceLinkState = sourceLinkState
        self.wirelessInterfaceLocator = WirelessInterfaceLocator(dynamicStore: dynamicStore)
        self.sourceServiceLocator = SharingSourceServiceLocator(dynamicStore: dynamicStore, sourceLinkState: sourceLinkState)
        self.gatewayInspector = SharingGatewayInspector(dynamicStore: dynamicStore)
    }

    public func start(
        configuration: AccessPointConfiguration,
        preferredSourceServiceIdentifier: String? = nil,
        startupTimeoutSeconds: Int = HotspotController.defaultStartupTimeoutSeconds
    ) throws -> HotspotStatus {
        let stationInterfaceName = try wirelessInterfaceLocator.stationInterfaceName()
        let accessPointInterfaceNames = try wirelessInterfaceLocator.accessPointInterfaceNames()
        let wirelessInterfaceNames = [stationInterfaceName] + accessPointInterfaceNames
        let sourceService = try sourceServiceLocator.locate(
            preferredServiceIdentifier: preferredSourceServiceIdentifier,
            excludingInterfaceNames: wirelessInterfaceNames
        )

        try internetSharingPreferences.disable()
        try accessPointSettingsStore.save(configuration)
        try accessPointPasswordStore.save(password: configuration.password, forInterfaceNames: wirelessInterfaceNames)
        try sourceLinkState.publishPlaceholderAddressIfNeeded(for: sourceService)
        Thread.sleep(forTimeInterval: Self.preferenceSettleSeconds)
        try internetSharingPreferences.enable(sourceService: sourceService, sharedWirelessInterfaceName: stationInterfaceName)

        guard let broadcastingStatus = try waitUntilBroadcasting(timeoutSeconds: startupTimeoutSeconds) else {
            try stop()
            throw HotspotError.startupTimedOut(seconds: startupTimeoutSeconds)
        }
        return broadcastingStatus
    }

    public func stop() throws {
        let sourceServiceIdentifier = try internetSharingPreferences.sourceServiceIdentifier()
        try internetSharingPreferences.disable()
        if let sourceServiceIdentifier, let sourceService = sourceServiceLocator.service(withIdentifier: sourceServiceIdentifier) {
            try sourceLinkState.withdrawPlaceholderAddress(for: sourceService)
        }
    }

    public func status() throws -> HotspotStatus {
        let accessPointInterfaceNames = try wirelessInterfaceLocator.accessPointInterfaceNames()
        return HotspotStatus(
            isInternetSharingEnabled: try internetSharingPreferences.isEnabled(),
            isAccessPointActive: accessPointInterfaceNames.contains(where: gatewayInspector.isLinkActive(onInterfaceNamed:)),
            gatewayAddress: gatewayInspector.gatewayAddress(),
            accessPointSettings: try accessPointSettingsStore.load()
        )
    }

    private func waitUntilBroadcasting(timeoutSeconds: Int) throws -> HotspotStatus? {
        let deadline = Date().addingTimeInterval(TimeInterval(timeoutSeconds))
        while Date() < deadline {
            let currentStatus = try status()
            if currentStatus.isBroadcasting {
                return currentStatus
            }
            Thread.sleep(forTimeInterval: Self.statusPollSeconds)
        }
        return nil
    }
}
