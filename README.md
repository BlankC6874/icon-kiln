<p align="center"><img src="macos/app-icon.png" width="128" height="128" alt="Icon Kiln 应用图标"></p>

<h1 align="center">Icon Kiln</h1>

<p align="center">简体中文 · <a href="README_EN.md">English</a> · <a href="CHANGELOG.md">变更日志</a> · <a href="Docs/USER_GUIDE.md">使用指南</a> · <a href="Docs/README.md">全部文档</a></p>

Icon Kiln 是一款原生 Mac 图标编辑器。用照片、透明标志或多层图案为 Finder 制作图标，也可在 Mac 上为 macOS、iPhone 和 iPad 应用制作 Xcode 图标资源。

**[Icon Kiln 1.0.7](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.7) · 构建 17 · 2026-12-30** · [与 1.0.6 比较](https://github.com/BlankC6874/icon-kiln/compare/v1.0.6...v1.0.7)

本版新增 [iOS / iPadOS 应用图标](Docs/USER_GUIDE.md#为-iphone-和-ipad-制作-appicon)。可对照 iOS 26 和 27 的液态玻璃效果，导出可编辑的 `AppIcon.icon`、Xcode 资源目录用的 `AppIcon.appiconset` 或单张 1024 px PNG。

![在 Icon Kiln 的 iOS 应用图标模版中预览叠在绿色方块上的橙色圆形](Docs/Images/EditorZh.jpg)

## 安装、更新与回退

**需要搭载 Apple 芯片（arm64）的 Mac 和 macOS 14 或更高版本。** 在 macOS 27.3.1 上验证了工作台和打包应用。两种 iOS 图标资源都通过了 iPhone 和 iPad 编译检查。macOS 14 和 26 实机、iPhone 和 iPad 主屏幕效果仍待验证。

下载 [1.0.7 应用 ZIP](https://github.com/BlankC6874/icon-kiln/releases/download/v1.0.7/icon-kiln-macos-arm64.zip) 和[对应的校验文件](https://github.com/BlankC6874/icon-kiln/releases/download/v1.0.7/icon-kiln-macos-arm64.zip.sha256)，放在同一目录。在下载目录运行以下命令，看到 `OK` 后解压，将 **Icon Kiln.app** 拖入「应用程序」。

```sh
shasum -a 256 -c icon-kiln-macos-arm64.zip.sha256
```

应用使用临时签名，未经 Apple 公证。若 macOS 阻止首次打开，请先核对下载来源和校验值，再参阅 [Apple 的首次打开说明](https://support.apple.com/zh-cn/102445)。

**从 1.0.6 升级**时，可在「设置…」→「更新」点按「立即检查」。升级前备份项目和旧版 ZIP，按 ⌘Q 退出所有运行中的副本。替换后在「更新」中核对 1.0.7 构建 17。**同为构建 17 的 1.0.7 测试版需手动替换**，更新检查无法区分这两个版本。

**回退到 [1.0.6 构建 11](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.6)** 前，请先检查项目。选用 iOS / iPadOS 或保留自定义 iOS 设置时，项目会保存为 v7，1.0.6 只能读取 v1 至 v6。要保留最新构图，请先在 1.0.7 中[另存兼容副本](Docs/USER_GUIDE.md#将项目交给-106-用户)。安装旧版后，打开兼容副本或升级前的备份。

## 编辑与保存

要制作上图的 iOS 应用图标，请先安装兼容的 Xcode 或 Icon Composer，以便生成 Apple 预览和导出静态图像。

1. 依次导入[绿色方块](Experiments/AppleIcon/Samples/back.svg)和[橙色圆形](Experiments/AppleIcon/Samples/front.svg)。选「应用图标」，将「画布」→「平台」设为「iOS / iPadOS」。
2. 将「背景」设为「颜色」。在窗口底部选择「PNG · 1024 px」，用「系统版本」切换 iOS 26 和 27。选择「未处理原素材」可查看实际导出的方形图片。
3. 按 **⇧⌘S 保存项目**，保留图层和 iOS 设置。按 **⌘S 导出成品**。两种预览风格导出的 PNG 相同。

制作 Mac 图标时，可选「应用图标」「文件夹」「文档」或「存储介质」。按 ⇧⌘C 拷贝图标，再在 Finder 中[更换图标](Docs/USER_GUIDE.md#保存项目与使用图标)。

[文件夹封面](Docs/USER_GUIDE.md#制作第一个文件夹图标) · [自适应文档图标](Docs/USER_GUIDE.md#手动导出自适应文档图标106) · [批量导出](Docs/USER_GUIDE.md#批量导出) · [分层应用图标](Docs/USER_GUIDE.md#分层应用图标) · [素材、语言与帮助](Docs/USER_GUIDE.md#素材语言与帮助)

## 从源码构建和检查

在搭载 Apple 芯片的 Mac 上安装 Xcode 和 macOS SDK，在仓库根目录运行 `swift test` 和 `bash Scripts/PackageMacOS.sh`。本地测试版固定在 `dist/macos/Icon Kiln.app`。再次打包会替换这份应用及同目录的 ZIP 和校验文件。

[贡献指南](CONTRIBUTING.md) · [构建与验收](Docs/BUILDING.md) · [仓库结构](Docs/README.md#仓库结构) · [工程记录](Docs/DEVELOPMENT_LOG.md)

## 特别鸣谢

- 我们用 [chinese-skill](https://github.com/Zakk-Lab/Chinese-skill) 审校工作台、设置和帮助菜单的简体中文，统一控件名称，并在错误提示中说明如何处理。
- 我们参考 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 编写[变更日志](CHANGELOG.md)，按版本列出新增功能、变更和修复，方便用户在升级前查阅。

## 许可证与源码

按 [GPL-3.0-only](LICENSE) 分发。每个正式版本随附同标签的源码和构建脚本，素材与依赖归属见 [NOTICE.md](NOTICE.md)。
