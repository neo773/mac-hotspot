import Foundation

struct AccessPointPasswordStore {
    private typealias StorePasswordFunction = @convention(c) (NSString, NSString, UnsafeRawPointer?) -> Int

    private static let coreWLANLibraryPath = "/System/Library/Frameworks/CoreWLAN.framework/CoreWLAN"
    private static let storePasswordSymbolName = "CWSystemKeychainSetHostAPModePassword"
    private static let successStatusCode = 0

    func save(password: String, forInterfaceNames interfaceNames: [String]) throws {
        let storePassword = try loadStorePasswordFunction()
        for interfaceName in interfaceNames {
            let statusCode = storePassword(interfaceName as NSString, password as NSString, nil)
            guard statusCode == Self.successStatusCode else {
                throw HotspotError.passwordStoreRejected(interfaceName: interfaceName, statusCode: statusCode)
            }
        }
    }

    private func loadStorePasswordFunction() throws -> StorePasswordFunction {
        guard
            let libraryHandle = dlopen(Self.coreWLANLibraryPath, RTLD_NOW),
            let symbolAddress = dlsym(libraryHandle, Self.storePasswordSymbolName)
        else {
            throw HotspotError.passwordStoreUnavailable
        }
        return unsafeBitCast(symbolAddress, to: StorePasswordFunction.self)
    }
}
