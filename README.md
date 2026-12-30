<p align="center"><img src="macos/app-icon.png" width="128" height="128" alt="Icon Kiln 应用图标"></p>

<h1 align="center">Icon Kiln</h1>

<p align="center">简体中文 · <a href="README_EN.md">English</a> · <a href="CHANGELOG.md">变更日志</a> · <a href="Docs/USER_GUIDE.md">使用指南</a> · <a href="Docs/README.md">全部文档</a></p>

把照片、透明标志或一组图层做成 Mac 图标。Icon Kiln 是面向 Apple 芯片 Mac 的原生图标编辑器，可以在本机为 Finder 文件夹做封面，也可以为 Xcode 制作能随系统外观变化的分层应用图标。

**1.0.7 开发中。** 用当前源码构建后，可在 Mac 上[为 iPhone 和 iPad 制作 AppIcon](Docs/USER_GUIDE.md#为-iphone-和-ipad-制作-appicon)，导出可编辑的 `AppIcon.icon`、Xcode 资源目录用的 `AppIcon.appiconset` 或单张 1024 px PNG。保存项目会保留平台和 iOS 设置。需要在 1.0.6 打开时，请[另存兼容副本](Docs/USER_GUIDE.md#将项目交给-106-用户)。下方下载的是 1.0.6 正式版。

![在 Icon Kiln 中用陶碗照片制作文件夹封面](Docs/Images/EditorZh.jpg)

## 安装、更新与回退

**需要搭载 Apple 芯片（arm64）的 Mac 和 macOS 14 或更高版本。** 已在 macOS 27.3 实机验收，macOS 14 和 26 实机待验。

下载[应用 ZIP](https://github.com/BlankC6874/icon-kiln/releases/download/v1.0.6/icon-kiln-macos-arm64.zip)和[对应的校验文件](https://github.com/BlankC6874/icon-kiln/releases/download/v1.0.6/icon-kiln-macos-arm64.zip.sha256)，放在同一目录。在下载目录运行以下命令，看到 `OK` 后解压，将 **Icon Kiln.app** 拖入「应用程序」。

```sh
shasum -a 256 -c icon-kiln-macos-arm64.zip.sha256
```

应用使用临时签名，未经 Apple 公证。若 macOS 阻止首次打开，请先核对下载来源和校验值，再参阅 [Apple 的首次打开说明](https://support.apple.com/zh-cn/102445)。

从 1.0.5 升级时，可在「设置…」→「更新」点「立即检查」。**1.0.6 测试版构建 11 与正式版的版本号和构建号相同，需手动替换。** 升级前备份项目和旧版 ZIP，按 ⌘Q 退出所有运行中的副本。替换后在「更新」中核对版本。要回退，请换回旧版并打开备份，或按[项目兼容与回退](Docs/USER_GUIDE.md#项目兼容与回退)另存兼容副本。

## 编辑与保存

工作台提供「应用图标」「文件夹」「文档」「存储介质」四种模版。用一张照片就能做出上图的文件夹封面。

1. 把 PNG 或 JPEG 照片拖进窗口，选「文件夹」，在「画布」→「样式」中选「封面」。选中照片，在「单一尺寸」预览中拖动照片调整构图。
2. 按 **⇧⌘S 保存项目**，下次可以接着编辑。按 **⌘S 导出成品**，可选 PNG、ICNS 或 iconset ZIP。
3. 按 ⇧⌘C 拷贝图标。在 Finder 选中文件夹，按 ⌘I，点选「显示简介」左上角的小图标，再按 ⌘V。

[自适应文档图标](Docs/USER_GUIDE.md#手动导出自适应文档图标106) · [批量导出](Docs/USER_GUIDE.md#批量导出) · [分层应用图标](Docs/USER_GUIDE.md#分层应用图标) · [素材、语言与帮助](Docs/USER_GUIDE.md#素材语言与帮助)

## 从源码构建和检查

在搭载 Apple 芯片的 Mac 上安装 Xcode 和 macOS SDK，在仓库根目录运行 `swift test` 和 `bash Scripts/PackageMacOS.sh`。生成的应用和分发包位于 `dist/macos/`。

[构建与验收](Docs/BUILDING.md) · [仓库结构](Docs/README.md#仓库结构) · [工程记录](Docs/DEVELOPMENT_LOG.md)

## 特别鸣谢

- 我们用 [chinese-skill](https://github.com/Zakk-Lab/Chinese-skill) 审校工作台、设置和帮助菜单的简体中文，统一控件名称，并在错误提示中说明如何处理。
- 我们参考 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 编写[变更日志](CHANGELOG.md)，按版本列出新增功能、变更和修复，方便用户在升级前查阅。

## 许可证与源码

按 [GPL-3.0-only](LICENSE) 分发。每个正式版本随附同标签的源码和构建脚本，素材与依赖归属见 [NOTICE.md](NOTICE.md)。
