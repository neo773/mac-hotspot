import ArgumentParser
import HotspotKit

struct StopCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "stop",
        abstract: "Stop the hotspot. The Mac rejoins its usual Wi-Fi network on its own."
    )

    func run() throws {
        try PrivilegeRequirement.ensureRunningAsRoot()
        try HotspotController().stop()
        print("Hotspot stopped.")
    }
}
