# PimTap Plugin Market

[简体中文](README.md) · **English**

Download individual plugins for PimTap, inspect their source, or contribute your own. These plugins support both Apple silicon and Intel Macs running macOS 14 or later. PimTap selects the matching architecture automatically.

Version 2 follows the host’s interface language, with Simplified Chinese as the default and English as an option. Apple silicon users with v1 can refresh the catalog and choose **Update** in **Installed**. [Version 1 source and packages](https://github.com/0x03b5/pimtap-plugins/tree/b3598aa9332104e9691f13db9b8005a966c3ec61).

## Install a plugin

1. Open **Plugin Center → Marketplace** and select **Refresh**. PimTap downloads only the signed catalog until you choose a plugin.
2. Choose a plugin, review its permissions, and confirm installation. To install a package from the table below, choose **Import Plugin…** and select the downloaded file.
3. Enable the plugin. Type its command in the launcher and press Return.

| Plugin | Download | Command | Data and permissions |
| --- | --- | --- | --- |
| AI Quick Chat v2 | [Apple Silicon](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/arm64/org.pimtap.chat-2-arm64.pimtapplugin) · [Intel](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/x86_64/org.pimtap.chat-2-x86_64.pimtapplugin) | `ask` | Supply an HTTPS Chat Completions endpoint, model, and API key. Review each message before sending. Your provider may retain data or charge for requests. |
| JSON Formatter v2 | [Apple Silicon](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/arm64/org.pimtap.json-2-arm64.pimtapplugin) · [Intel](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/x86_64/org.pimtap.json-2-x86_64.pimtapplugin) | `json` | Validate, indent, or compact JSON locally. The sandbox blocks network access. |
| Currency Converter v2 | [Apple Silicon](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/arm64/org.pimtap.currency-2-arm64.pimtapplugin) · [Intel](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/x86_64/org.pimtap.currency-2-x86_64.pimtapplugin) | `fx` | Fetch public rates from api.frankfurter.dev on request. Amounts stay on your Mac. Rates are for reference only. |

## Verification and updates

PimTap verifies the Ed25519 signatures on the [Apple silicon catalog](arm64/catalog.json), the [Intel catalog](x86_64/catalog.json), and each package using the market public key built into the app. It checks the architecture and content digest, then verifies the macOS code signature and sandbox entitlements before each launch. Each plugin runs in its own process and exits when you close its panel. Enable it again after installing an update.

The PimTap maintainers sign the market releases. These builds use ad hoc macOS code signatures and have not been notarized by Apple. If verification fails, stop the installation and report the plugin name, version, and macOS version in Issues. Keep keys, personal paths, and chat content out of reports.

## Build and contribute

On a Mac with Swift 6 command line tools, run `./scripts/plugins.sh`. The script writes packages to `build/PluginMarket/`. Local builds use a development key. To test them, package the host with `PIMTAP_MARKET_URL=local ./scripts/package.sh` and place the test market beside the app. Keep private keys out of Git.

Start with the [JSON example](Plugins/JSON) and the [panel SDK](Plugins/SDK). Submit a pull request with the source, manifest, test instructions, network destinations, and reasons for each permission. Increment the manifest version when changing an existing plugin. Maintainers review, sign, and publish approved releases.

The plugins and their corresponding source are available under the [GNU General Public License, version 3](LICENSE) (GPL-3.0-only).
