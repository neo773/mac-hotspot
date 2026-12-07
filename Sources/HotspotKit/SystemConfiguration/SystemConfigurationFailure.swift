import SystemConfiguration

enum SystemConfigurationFailure {
    static func lastReason() -> String {
        String(cString: SCErrorString(SCError()))
    }
}
