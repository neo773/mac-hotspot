import XCTest
@testable import HotspotKit

final class AccessPointConfigurationTests: XCTestCase {
    private let validNetworkName = "Example-Hotspot"
    private let validPassword = "correct-horse-battery"

    func testAcceptsValidValuesAndAppliesDefaults() throws {
        let configuration = try AccessPointConfiguration(networkName: validNetworkName, password: validPassword)

        XCTAssertEqual(configuration.networkName, validNetworkName)
        XCTAssertEqual(configuration.channel, AccessPointConfiguration.defaultChannel)
        XCTAssertEqual(configuration.security, .wpa2AndWpa3Personal)
    }

    func testRejectsEmptyNetworkName() {
        XCTAssertThrowsError(try AccessPointConfiguration(networkName: "", password: validPassword)) { error in
            XCTAssertEqual(error as? HotspotError, .invalidNetworkName)
        }
    }

    func testRejectsNetworkNameLongerThanThirtyTwoBytes() {
        let oversizedNetworkName = String(repeating: "n", count: 33)

        XCTAssertThrowsError(try AccessPointConfiguration(networkName: oversizedNetworkName, password: validPassword)) { error in
            XCTAssertEqual(error as? HotspotError, .invalidNetworkName)
        }
    }

    func testRejectsPasswordShorterThanEightCharacters() {
        XCTAssertThrowsError(try AccessPointConfiguration(networkName: validNetworkName, password: "short")) { error in
            XCTAssertEqual(error as? HotspotError, .invalidPassword)
        }
    }

    func testRejectsPasswordLongerThanSixtyThreeCharacters() {
        let oversizedPassword = String(repeating: "p", count: 64)

        XCTAssertThrowsError(try AccessPointConfiguration(networkName: validNetworkName, password: oversizedPassword)) { error in
            XCTAssertEqual(error as? HotspotError, .invalidPassword)
        }
    }

    func testRejectsNonPositiveChannel() {
        XCTAssertThrowsError(try AccessPointConfiguration(networkName: validNetworkName, password: validPassword, channel: 0)) { error in
            XCTAssertEqual(error as? HotspotError, .invalidChannel)
        }
    }

    func testSecurityRawValuesMatchSystemSchemaStrings() {
        XCTAssertEqual(AccessPointSecurity.wpa2Personal.rawValue, "WPA2 Personal")
        XCTAssertEqual(AccessPointSecurity.wpa3Personal.rawValue, "WPA3 Personal")
        XCTAssertEqual(AccessPointSecurity.wpa2AndWpa3Personal.rawValue, "WPA2/WPA3 Personal")
    }
}
