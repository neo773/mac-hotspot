# mac-hotspot

Turn a Mac into a Wi-Fi access point from the command line, with no router, no cable and no System Settings.

```sh
sudo mac-hotspot start --network-name "My Hotspot" --password "a-strong-password"
```

Another device can then join the network and reach the Mac directly, for example to copy large files over SSH at local Wi-Fi speed.

## Why this exists

macOS can broadcast its own Wi-Fi network through Internet Sharing, but only from System Settings, and only when the Mac has a second, wired connection to share. A Mac whose only network is Wi-Fi cannot enable it, and the older command-line recipes that edit `com.apple.nat.plist` no longer work on current macOS.

`mac-hotspot` drives the same system components that System Settings uses, so the access point is created by macOS itself.

## Requirements

- Apple silicon Mac with a built-in Wi-Fi card
- macOS 14 or later (developed and tested on macOS 27)
- Swift 5.9 or later to build
- Administrator rights (`sudo`)

## Installation

```sh
git clone https://github.com/neo773/mac-hotspot.git
cd mac-hotspot
swift build -c release
sudo install .build/release/mac-hotspot /usr/local/bin/mac-hotspot
```

## Usage

### Start

```sh
sudo mac-hotspot start --network-name "My Hotspot" --password "a-strong-password"
```

| Option | Default | Description |
|---|---|---|
| `--network-name` | required | Name of the network to broadcast, up to 32 bytes |
| `--password` | `MAC_HOTSPOT_PASSWORD` | Network password, 8 to 63 characters |
| `--channel` | `36` | Wi-Fi channel |
| `--security` | `wpa2-wpa3` | `wpa2`, `wpa3` or `wpa2-wpa3` |
| `--source-service` | automatic | Identifier of the wired network service to share from |
| `--startup-timeout` | `45` | Seconds to wait for the hotspot to come up |

To keep the password out of the process list, pass it through the environment:

```sh
sudo MAC_HOTSPOT_PASSWORD="a-strong-password" mac-hotspot start --network-name "My Hotspot"
```

The Mac leaves its current Wi-Fi network while the hotspot is on. If you run the command over SSH through that network, the session will drop.

### Status

```sh
mac-hotspot status
```

```
Hotspot:           broadcasting
Internet Sharing:  enabled
Access point link: active
Gateway address:   192.168.2.1
Network name:      My Hotspot
Channel:           36
Security:          WPA2/WPA3 Personal
```

Devices that join the hotspot reach the Mac at the gateway address.

### Stop

```sh
sudo mac-hotspot stop
```

The Mac rejoins its usual Wi-Fi network on its own.

## How it works

Internet Sharing on current macOS is split across three system components. `mac-hotspot` prepares the input each one expects and then lets macOS do the rest.

```
com.apple.nat.plist
        |
configd plugin  InternetSharingPreference.bundle
        |-- resolves the sharing source through the dynamic store
        |-- asks airportd to start the access point
        `-- asks /usr/libexec/InternetSharing for the bridge, DHCP and NAT
```

1. **Access point settings.** `airportd` reads the network name, channel and security mode from the `InternetSharing` entry of `com.apple.airport.preferences.plist`. The legacy `AirPort` entry in `com.apple.nat.plist` is ignored.
2. **Access point password.** The password is handed to `airportd` through CoreWLAN, which stores it in the System keychain.
3. **Sharing source.** The configd plugin only starts when the service being shared from has an IPv4 entry in the dynamic store. A wired service with no cable has none, so `mac-hotspot` publishes a placeholder entry for it. The entry lives in memory only, is removed by `stop`, and disappears on reboot.
4. **Activation.** Internet Sharing is switched on in `com.apple.nat.plist` through `SCPreferences`, which notifies configd. macOS then starts the access point and creates the sharing bridge.

## Project layout

```
Sources/
  HotspotKit/                    Library with all hotspot logic
    HotspotController.swift      Start, stop and status orchestration
    AccessPoint/                 Access point settings, password and Wi-Fi interfaces
    InternetSharing/             Sharing preferences, source service and gateway
    SystemConfiguration/         Thin wrappers over SCPreferences and SCDynamicStore
  MacHotspotCommandLine/         Command-line interface
    Commands/                    start, stop and status subcommands
Tests/
  HotspotKitTests/               Unit tests
```

## Development

```sh
swift build
swift test
```

## Limitations

- Devices on the hotspot can reach the Mac but not the internet, unless a real wired connection is plugged in and used as the source.
- The tool relies on private macOS interfaces and undocumented preference keys. A macOS update can break it without notice.
- The access point settings and keychain password remain stored after `stop`, as they do when the hotspot is configured in System Settings.
- Closing the lid puts the Mac to sleep and stops the hotspot.

## License

[MIT](LICENSE)
