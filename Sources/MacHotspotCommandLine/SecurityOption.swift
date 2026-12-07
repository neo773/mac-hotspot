import ArgumentParser
import HotspotKit

enum SecurityOption: String, ExpressibleByArgument, CaseIterable {
    case wpa2 = "wpa2"
    case wpa3 = "wpa3"
    case wpa2Wpa3 = "wpa2-wpa3"

    var accessPointSecurity: AccessPointSecurity {
        switch self {
        case .wpa2:
            return .wpa2Personal
        case .wpa3:
            return .wpa3Personal
        case .wpa2Wpa3:
            return .wpa2AndWpa3Personal
        }
    }
}
