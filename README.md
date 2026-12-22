# PimTap Plugin Market

**English** · [简体中文](README.zh-CN.md)

Download individual plugins for PimTap, inspect their source, or contribute your own. The first three releases run on Apple Silicon Macs with macOS 14 or later.

## Install a plugin

1. In a build of PimTap configured for this market, open **Plugin Center → Plugin Market** and select **Refresh**.
2. Choose a plugin, review its permissions, and confirm installation. To install a package from the table below, choose **Import Plugin…** and select the downloaded file.
3. Enable the plugin. Type its command in the launcher and press Return.

| Download | Command | Data and permissions |
| --- | --- | --- |
| [AI Quick Chat v1](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/arm64/org.pimtap.chat-1-arm64.pimtapplugin) | `ask` | Supply an HTTPS Chat Completions endpoint, model, and API key. Review each message before sending. Your provider may retain data or charge for requests. |
| [JSON Formatter v1](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/arm64/org.pimtap.json-1-arm64.pimtapplugin) | `json` | Validate, indent, or compact JSON locally. The sandbox blocks network access. |
| [Currency Converter v1](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/arm64/org.pimtap.currency-1-arm64.pimtapplugin) | `fx` | Fetch public rates from api.frankfurter.dev on request. Amounts stay on your Mac. Rates are for reference only. |

## Verification and updates

PimTap verifies the Ed25519 signatures on the [catalog](arm64/catalog.json) and each package using the market public key built into the app. It checks the architecture and content digest, then verifies the macOS code signature and sandbox entitlements before each launch. Each plugin runs in its own process and exits when you close its panel. Enable it again after installing an update.

The PimTap maintainers sign the market releases. These builds use ad hoc macOS code signatures and have not been notarized by Apple. If verification fails, stop the installation and report the plugin name, version, and macOS version in Issues. Keep keys, personal paths, and chat content out of reports.

## Build and contribute

On a Mac with Swift 6 command line tools, run `./scripts/plugins.sh`. The script writes packages to `build/PluginMarket/`. Local builds use a development key for testing with a development build of the host. Keep private keys out of Git.

Start with the [JSON example](Plugins/JSON) and the [panel SDK](Plugins/SDK). Submit a pull request with the source, manifest, test instructions, network destinations, and reasons for each permission. Increment the manifest version when changing an existing plugin. Maintainers review, sign, and publish approved releases.

The plugins and their corresponding source are available under the [GNU General Public License, version 3](LICENSE) (GPL-3.0-only).
