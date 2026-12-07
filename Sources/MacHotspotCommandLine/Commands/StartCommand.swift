import ArgumentParser
import Foundation
import HotspotKit

struct StartCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "start",
        abstract: "Start broadcasting the hotspot. The Mac leaves its current Wi-Fi network while the hotspot is on."
    )

    private static let passwordEnvironmentVariableName = "MAC_HOTSPOT_PASSWORD"

    @Option(name: .long, help: "Name of the Wi-Fi network to broadcast.")
    var networkName: String

    @Option(name: .long, help: "Network password. Falls back to the MAC_HOTSPOT_PASSWORD environment variable.")
    var password: String?

    @Option(name: .long, help: "Wi-Fi channel to broadcast on.")
    var channel: Int = AccessPointConfiguration.defaultChannel

    @Option(name: .long, help: "Security mode: \(SecurityOption.allValueStrings.joined(separator: ", ")).")
    var security: SecurityOption = .wpa2Wpa3

    @Option(name: .long, help: "Identifier of the wired network service to share from. Chosen automatically when omitted.")
    var sourceService: String?

    @Option(name: .long, help: "Seconds to wait for the hotspot to come up.")
    var startupTimeout: Int = HotspotController.defaultStartupTimeoutSeconds

    func run() throws {
        try PrivilegeRequirement.ensureRunningAsRoot()
        let accessPointConfiguration = try AccessPointConfiguration(
            networkName: networkName,
            password: try resolvePassword(),
            channel: channel,
            security: security.accessPointSecurity
        )
        let hotspotStatus = try HotspotController().start(
            configuration: accessPointConfiguration,
            preferredSourceServiceIdentifier: sourceService,
            startupTimeoutSeconds: startupTimeout
        )
        print(StatusReport(hotspotStatus: hotspotStatus).text)
    }

    private func resolvePassword() throws -> String {
        if let password {
            return password
        }
        if let environmentPassword = ProcessInfo.processInfo.environment[Self.passwordEnvironmentVariableName] {
            return environmentPassword
        }
        throw ValidationError("Provide --password or set \(Self.passwordEnvironmentVariableName).")
    }
}
