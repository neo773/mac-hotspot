public struct AccessPointConfiguration: Equatable, Sendable {
    public static let defaultChannel = 36
    public static let defaultSecurity = AccessPointSecurity.wpa2AndWpa3Personal

    private static let networkNameByteCountRange = 1...32
    private static let passwordCharacterCountRange = 8...63

    public let networkName: String
    public let password: String
    public let channel: Int
    public let security: AccessPointSecurity

    public init(
        networkName: String,
        password: String,
        channel: Int = AccessPointConfiguration.defaultChannel,
        security: AccessPointSecurity = AccessPointConfiguration.defaultSecurity
    ) throws {
        guard Self.networkNameByteCountRange.contains(networkName.utf8.count) else {
            throw HotspotError.invalidNetworkName
        }
        guard Self.passwordCharacterCountRange.contains(password.count) else {
            throw HotspotError.invalidPassword
        }
        guard channel > 0 else {
            throw HotspotError.invalidChannel
        }
        self.networkName = networkName
        self.password = password
        self.channel = channel
        self.security = security
    }
}
