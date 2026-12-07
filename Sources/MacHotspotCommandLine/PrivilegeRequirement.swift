import ArgumentParser
import Darwin

enum PrivilegeRequirement {
    private static let rootUserIdentifier: uid_t = 0

    static func ensureRunningAsRoot() throws {
        guard geteuid() == rootUserIdentifier else {
            throw ValidationError("This command changes system network settings. Run it with sudo.")
        }
    }
}
