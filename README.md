# PimTap 插件市场

**简体中文** · [English](README.en.md)

这里提供 PimTap 的独立插件、签名目录和对应源码。插件支持 Apple Silicon 和 Intel Mac，最低系统版本为 macOS 14。应用会自动选择匹配的架构。

v2 跟随宿主界面语言，默认使用简体中文，也可切换到英文。已安装 Apple Silicon 版 v1 的用户可刷新目录，在「已安装」中点「更新」。[查看 v1 源码与安装包](https://github.com/0x03b5/pimtap-plugins/tree/b3598aa9332104e9691f13db9b8005a966c3ec61)。

## 安装插件

1. 在 PimTap 中打开「插件中心 → 插件市场」，点「刷新」。此时只获取签名目录，选定插件后才下载安装包。
2. 选择插件，核对权限后确认安装。也可以从下表下载单个插件包，点「导入插件…」并选择下载的文件。
3. 启用插件，在主搜索框输入对应命令并按回车。

| 插件 | 下载 | 命令 | 数据与权限 |
| --- | --- | --- | --- |
| AI 快速对话 v2 | [Apple Silicon](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/arm64/org.pimtap.chat-2-arm64.pimtapplugin) · [Intel](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/x86_64/org.pimtap.chat-2-x86_64.pimtapplugin) | `ask` | 自行填写 HTTPS Chat Completions 地址、模型和密钥。核对并确认后才发送至所选服务，服务可能保留内容或计费。 |
| JSON 格式化 v2 | [Apple Silicon](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/arm64/org.pimtap.json-2-arm64.pimtapplugin) · [Intel](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/x86_64/org.pimtap.json-2-x86_64.pimtapplugin) | `json` | 本机校验、缩进与压缩，未申请联网权限。 |
| 全球汇率转换 v2 | [Apple Silicon](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/arm64/org.pimtap.currency-2-arm64.pimtapplugin) · [Intel](https://raw.githubusercontent.com/0x03b5/pimtap-plugins/main/x86_64/org.pimtap.currency-2-x86_64.pimtapplugin) | `fx` | 手动获取 api.frankfurter.dev 的公开汇率表，金额在本机换算。汇率仅供参考。 |

## 认证与更新

[Apple Silicon 目录](arm64/catalog.json)、[Intel 目录](x86_64/catalog.json)和每个安装包都带有 Ed25519 签名。PimTap 使用应用内置的市场公钥核验签名、架构和内容摘要。每次启动前检查代码签名和沙盒权限。每个插件按需启动独立进程，关闭面板时退出。安装和更新后需要手动启用。

本批程序使用 macOS 临时代码签名，尚未经过 Apple 公证。市场认证由 PimTap 维护者签发。遇到校验错误时请停止安装，并在 Issues 中报告插件名称、版本与系统版本。请勿提交密钥、个人路径或问答原文。

## 构建与贡献

在装有 Swift 6 命令行工具的 Mac 上运行 `./scripts/plugins.sh`，产物位于 `build/PluginMarket/`。自行构建的插件使用本机开发密钥。测试时用 `PIMTAP_MARKET_URL=local ./scripts/package.sh` 打包宿主，将测试市场放在应用旁边。请勿将私钥提交到仓库。

新插件可参考 [JSON 示例](Plugins/JSON) 和 [面板 SDK](Plugins/SDK)。请通过 Pull Request 提交源码、清单、测试步骤、联网目标及权限说明。维护者审核后统一签名并发布。已有插件修改内容时请递增清单中的版本号。

本仓库的插件及对应源码按 [GNU GPL 第 3 版](LICENSE)（GPL-3.0-only）分发。
