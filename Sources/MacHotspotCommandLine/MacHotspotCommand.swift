import ArgumentParser

@main
struct MacHotspotCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "mac-hotspot",
        abstract: "Turn a Mac into a Wi-Fi access point from the command line.",
        version: "1.0.0",
        subcommands: [StartCommand.self, StopCommand.self, StatusCommand.self]
    )
}
