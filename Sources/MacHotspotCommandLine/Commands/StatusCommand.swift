import ArgumentParser
import HotspotKit

struct StatusCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "status",
        abstract: "Show whether the hotspot is broadcasting."
    )

    func run() throws {
        let hotspotStatus = try HotspotController().status()
        print(StatusReport(hotspotStatus: hotspotStatus).text)
    }
}
