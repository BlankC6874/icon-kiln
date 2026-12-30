# Icon Kiln 工程记录

简体中文 · [English](DEVELOPMENT_LOG_EN.md) · [变更日志](../CHANGELOG.md)

每条记录都链接到实现提交，列出验证结果、待验范围和必要的迁移步骤。需要按原文件名和标题查找时，可查看[拆分前的变更日志](https://github.com/BlankC6874/icon-kiln/blob/5062a92731885c2980599a4667c7209533886764/CHANGELOG.md)。

<details>
<summary>拆分前的 PR 索引（#1–51）</summary>

早期几个 PR 引用的功能分支已删除。以下永久链接可直接打开当时的记录。 [#2](https://github.com/BlankC6874/icon-kiln/blob/84217e5932a8b6b00088bb5b5375a89f6435bba5/changelog.md#2026-12-08--自动检查-pr-的变更日志) · [#3](https://github.com/BlankC6874/icon-kiln/blob/c17eda1e70c509d54e5b302f5b04471fdb27b84c/changelog.md#2026-12-08--为网页预览配置-render-免费容器部署) · [#4](https://github.com/BlankC6874/icon-kiln/blob/75da2d1e418bf03e9a781254499476b1c56732cb/changelog.md#2026-12-08--将-png-制作流程迁移到离线原生-mac-应用)

| 首次包含该合并提交的版本 | PR |
| --- | --- |
| 1.0.6 发布后 | [#50](https://github.com/BlankC6874/icon-kiln/pull/50) [#51](https://github.com/BlankC6874/icon-kiln/pull/51) |
| 1.0.6 | [#49](https://github.com/BlankC6874/icon-kiln/pull/49) |
| 1.0.5 | [#47](https://github.com/BlankC6874/icon-kiln/pull/47) |
| 1.0.4 | [#40](https://github.com/BlankC6874/icon-kiln/pull/40) [#41](https://github.com/BlankC6874/icon-kiln/pull/41) [#42](https://github.com/BlankC6874/icon-kiln/pull/42) [#43](https://github.com/BlankC6874/icon-kiln/pull/43) [#44](https://github.com/BlankC6874/icon-kiln/pull/44) [#45](https://github.com/BlankC6874/icon-kiln/pull/45) [#46](https://github.com/BlankC6874/icon-kiln/pull/46) |
| 1.0.3 | [#36](https://github.com/BlankC6874/icon-kiln/pull/36) [#37](https://github.com/BlankC6874/icon-kiln/pull/37) [#38](https://github.com/BlankC6874/icon-kiln/pull/38) [#39](https://github.com/BlankC6874/icon-kiln/pull/39) |
| 1.0.2 | [#25](https://github.com/BlankC6874/icon-kiln/pull/25) [#26](https://github.com/BlankC6874/icon-kiln/pull/26) [#27](https://github.com/BlankC6874/icon-kiln/pull/27) [#28](https://github.com/BlankC6874/icon-kiln/pull/28) [#29](https://github.com/BlankC6874/icon-kiln/pull/29) [#30](https://github.com/BlankC6874/icon-kiln/pull/30) [#31](https://github.com/BlankC6874/icon-kiln/pull/31) [#32](https://github.com/BlankC6874/icon-kiln/pull/32) [#33](https://github.com/BlankC6874/icon-kiln/pull/33) [#34](https://github.com/BlankC6874/icon-kiln/pull/34) [#35](https://github.com/BlankC6874/icon-kiln/pull/35) |
| 1.0.1 | [#15](https://github.com/BlankC6874/icon-kiln/pull/15) [#16](https://github.com/BlankC6874/icon-kiln/pull/16) [#17](https://github.com/BlankC6874/icon-kiln/pull/17) [#18](https://github.com/BlankC6874/icon-kiln/pull/18) [#19](https://github.com/BlankC6874/icon-kiln/pull/19) [#20](https://github.com/BlankC6874/icon-kiln/pull/20) [#21](https://github.com/BlankC6874/icon-kiln/pull/21) [#22](https://github.com/BlankC6874/icon-kiln/pull/22) [#23](https://github.com/BlankC6874/icon-kiln/pull/23) [#24](https://github.com/BlankC6874/icon-kiln/pull/24) |
| 1.0.0 | [#1](https://github.com/BlankC6874/icon-kiln/pull/1) [#2](https://github.com/BlankC6874/icon-kiln/pull/2) [#3](https://github.com/BlankC6874/icon-kiln/pull/3) [#4](https://github.com/BlankC6874/icon-kiln/pull/4) [#5](https://github.com/BlankC6874/icon-kiln/pull/5) [#6](https://github.com/BlankC6874/icon-kiln/pull/6) [#7](https://github.com/BlankC6874/icon-kiln/pull/7) [#8](https://github.com/BlankC6874/icon-kiln/pull/8) [#9](https://github.com/BlankC6874/icon-kiln/pull/9) [#10](https://github.com/BlankC6874/icon-kiln/pull/10) [#11](https://github.com/BlankC6874/icon-kiln/pull/11) [#12](https://github.com/BlankC6874/icon-kiln/pull/12) [#13](https://github.com/BlankC6874/icon-kiln/pull/13) [#14](https://github.com/BlankC6874/icon-kiln/pull/14) |
| 已关闭，未合并 | [#48](https://github.com/BlankC6874/icon-kiln/pull/48) |

</details>

## 2026-12-30 · 移除重复的贡献指南入口 · [62d0d45](https://github.com/BlankC6874/icon-kiln/commit/62d0d452b02bb59f0455ae9d681d0c13d7752102)

### 工作内容

保留根目录的两份贡献指南和语言切换链接，移除[上次改动](#2026-12-30--说明如何从-fork-提交-pr-和检查双语工程记录--5d5f226)在首页、[文档目录](README.md)和构建指南中添加的入口。[仓库文件树](README.md#仓库结构)仍列出两个文件。

### 验证

在 macOS 27.3.1（arm64）、Node.js 26.15.1 上对照 `origin/main` 核对上述六份文档，链接目标和顺序一致。两版指南仍可互相跳转。`npm test` 的 33 项测试、`npm run check:readme`、`npm run check:docs`、`node Scripts/CheckChangelog.mjs --local` 和 `git diff --check` 均通过。

## 2026-12-30 · 说明如何从 fork 提交 PR 和检查双语工程记录 · [5d5f226](https://github.com/BlankC6874/icon-kiln/commit/5d5f226dc7cb97309f0b06e985fca6c6011c06c5)

### 工作内容

[贡献指南](../CONTRIBUTING.md)以修改使用指南为例，说明如何设置上游和 fork、选择测试、分开提交改动与工程记录，以及生成和预检 PR 描述中的双语链接。[首页](../README.md#从源码构建和检查)、[文档目录](README.md)和[构建指南](BUILDING.md#检查文档与日志)均提供入口。

### 验证

- 在 macOS 27.3.1（arm64）、Node.js 26.15.1 上全新克隆仓库并运行 `npm ci`。两版指南的命令和记录示例一致。`npm test` 的 33 项测试通过。`npm run check:readme` 覆盖 121 个跟踪文件，`npm run check:docs`、`node Scripts/CheckChangelog.mjs --local` 和 `git diff --check` 均通过。用 [PR #57](https://github.com/BlankC6874/icon-kiln/pull/57) 的描述和提交复核了两版链接。
- 以本地 Git 仓库模拟 fork，按示例先后提交两项文档改动。首项生成两条链接，`--draft` 预检通过。用模拟的 GitHub CLI 响应验证 `--pr`，保留原链接并补上新链接后，推送前后的提交均通过检查。漏掉英文链接、误用实现提交或提前替换原链接均被拒绝。未用外部账号创建跨仓 PR。

## 2026-12-30 · 复核 1.0.7 正式包并将验收目录推进到 1.0.8 · [ee85dca](https://github.com/BlankC6874/icon-kiln/commit/ee85dca6e33a7f4d6b54fda88985e7db294f2fef)

### 工作内容

[1.0.7 构建 17](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.7) 已发布。[验收目录脚本](../Scripts/NewTestRun.mjs)和[构建指南](BUILDING.md)改用 1.0.8 存放后续验收结果。应用版本和已有归档保持不变。

### 验证

- [PR #56](https://github.com/BlankC6874/icon-kiln/pull/56) 合并后，[主分支的 macOS 15 和 26 检查](https://github.com/BlankC6874/icon-kiln/actions/runs/52724117084)均通过。附注标签 `v1.0.7` 指向[合并提交 a5f91e1](https://github.com/BlankC6874/icon-kiln/commit/a5f91e1983ab45a87ae65e97635d621a76ac63b9)。在 macOS 27.3.1（arm64）、Xcode 27.3 上解压该提交的源码，运行 `swift test`、`npm test` 和 `bash Scripts/PackageMacOS.sh`，145 项 Swift 测试、33 项 Node 测试和打包校验均通过。
- 用解压后的正式包导出[双层 SVG](../Experiments/AppleIcon/Samples/)的三种 iOS 格式。`Scripts/CheckIOSExports.sh` 验证两种资源均能编译出 iPhone 和 iPad 的三种图标外观。独立 PNG 与默认图逐像素一致，切换预览风格不改变 PNG 或资源目录内容。旧项目的 128 px PNG 透明度采样为 0、0、128、255。
- 从 GitHub CLI 和公开下载链接分别取回四个附件，逐字节比对本地文件并复核 SHA-256。源码 ZIP 的 119 个文件与标签提交及 GitHub 自动生成的源码包一致。应用仅含 arm64，最低系统为 macOS 14，采用临时签名，未经 Apple 公证。临时目录内全新安装、从 1.0.6 构建 11 升级、回退后均通过签名和文件核对。
- 线上更新检查确认 1.0.6 构建 11 能发现 1.0.7，1.0.7 构建 12 和 16 能发现构建 17，构建 17 显示已是最新版本。运行 `node Scripts/NewTestRun.mjs archive-check`，新目录归入 `test-results-1.0.8`。未在 iPhone 和 iPad 主屏幕、macOS 14 和 26 实机或 1× 屏上验证，完整 VoiceOver 走查仍待完成。

### 兼容与迁移

同号测试版需[手动替换](../README.md#安装更新与回退)。1.0.6 按预期拒绝 v7，能打开在 1.0.7 中重置 iOS 设置后另存的兼容副本，渲染结果与原构图一致。

## 2026-12-30 · 更新 1.0.7 正式版下载与升级说明 · [69efb06](https://github.com/BlankC6874/icon-kiln/commit/69efb061ddb8375a1e7aad52ea3745c4ed4a5a85)

### 工作内容

[首页](../README.md)换用构建 17 的 [iOS 图标预览截图](Images/EditorZh.jpg)，附上示例 SVG、应用 ZIP 和校验文件的链接。[使用指南](USER_GUIDE.md#项目兼容与回退)说明 v7 项目如何另存为旧版可读的副本，[构建指南](BUILDING.md#构建-mac-应用)列出工具版本和验收范围。

### 验证

在 macOS 27.3.1（arm64）、Xcode 27.3 上，对照[构建 17 的验收记录](#2026-12-30--用-apple-工具预览-ios-资源目录的三种外观--0153611)核对截图、导出格式和预览风格。从干净源码运行 `swift test`，145 项通过。`npm test` 的 33 项测试、`npm run check:docs`、`npm run check:readme` 和 `git diff --check` 均通过。正式附件和线上更新提示待发布后复核。

### 兼容与迁移

同为 1.0.7 构建 17 的测试版需要手动替换。1.0.6 不能打开 v7。回退前在 1.0.7 中切回 macOS，按需点按「重置 iOS 设置」，再另存兼容副本。

## 2026-12-30 · 固定本地测试版的位置并清理旧副本 · [a8937c9](https://github.com/BlankC6874/icon-kiln/commit/a8937c9428558690467307bbaf6da5f182361566)

### 工作内容

[开发约定](../AGENTS.md#本地测试版)和[构建指南](BUILDING.md#构建-mac-应用)将本地测试版统一放在 `dist/macos/Icon Kiln.app`。每次开发完成后，用验收通过的应用、ZIP 和校验文件覆盖上一套。解压或临时构建的副本用完即清理，保留验收记录和正式发布归档。

### 验证

在 macOS 27.3.1（arm64）上，将 1.0.7 构建 17 的最终验收包与同号的早期测试包逐一核对。迁移前后 ZIP 的 SHA-256 一致，解压内容与固定位置的应用逐文件一致。`bash Scripts/CheckMacOSPackage.sh dist/macos` 通过。旧测试版正常退出后，运行 `open "dist/macos/Icon Kiln.app"`，确认只有一个实例，路径和构建号均正确。

清理后，`dist/` 和 `test-results/` 中只有固定位置保留名为 `Icon Kiln.app` 的应用。验收项目、已安装的正式版可执行文件和本地正式发布 ZIP 的校验值均未改变。此次沿用已验收的构建，未修改应用或打包脚本。

## 2026-12-30 · 用 Apple 工具预览 iOS 资源目录的三种外观 · [0153611](https://github.com/BlankC6874/icon-kiln/commit/015361189e1e53eafb7c49bc8c36950a508c6eca)

### 工作内容

此前选择 AppIcon.appiconset ZIP 后只能查看静态图片。[工作台](../Sources/IconKiln/IconKilnApp.swift)现在默认显示「液态玻璃」。在[图标外观](../Sources/IconKiln/IOSAppIconEditor.swift)中切换默认、深色或着色时，[渲染器](../Sources/IconKilnCore/AppleIconPreview.swift)将对应的 PNG 放入[临时单层图标](../Sources/IconKilnCore/LayeredExport.swift)，交给 Icon Composer 按所选系统版本渲染。亮度会改变对应的图片，预览色相只影响显示。「未处理原素材」可直接查看要导出的 PNG。默认图含透明像素时，单图和卡片标明「近似预览」，可继续调整图层。

[使用指南](USER_GUIDE.md#为-iphone-和-ipad-制作-appicon)区分了资源目录的单图层预览和分层设计的预览。本项另调整 7 条中文和 8 条英文，包括「系统版本」和「图标外观」。项目格式、已保存的设置和导出文件结构不变。

### 验证

在 arm64 macOS 27.3.1、Xcode 27.3、Swift 6.4.4、Node.js 26.15.1 上运行 `swift test`、`npm test` 和 `bash Scripts/PackageMacOS.sh`。构建 17 通过 145 项 Swift 测试、33 项 Node 测试和打包校验。按[验收步骤](BUILDING.md#ios-与-ipados-应用图标)运行 `bash Scripts/CheckIOSExports.sh`，两类图标均通过 iPhone 和 iPad 免签编译。128 px 旧项目的 Alpha 采样为 0、0、128、255。

用两层 SVG 在 2× 屏幕上核对三种格式、单图、多尺寸和模版卡片。将截图与独立运行 ictool 27.3（151）的输出统一到 Display P3 后，资源目录三种外观与 iOS 26、27 组成的六种组合都更接近对应版本。切换预览风格和色相后，两份 ZIP 中的三张图与清单逐字节相同。重开项目保留外观、色相和亮度。另复验透明度拦截、拖动、撤销及恢复渲染。iPhone 和 iPad 主屏幕、1× 显示器和完整 VoiceOver 仍待实测。

## 2026-12-30 · 按操作场景修订中英文界面和帮助 · [678b14e](https://github.com/BlankC6874/icon-kiln/commit/678b14e69adef7d98a1e477dd290ca15c5ba4608)

### 工作内容

按[命名约定](../AGENTS.md#界面命名与本地化)审读两种语言各 440 条资源。本项调整 [28 条中文](../Sources/IconKilnCore/Resources/zh-Hans.lproj/Localizable.strings)和 [99 条英文](../Sources/IconKilnCore/Resources/en.lproj/Localizable.strings)。明确了预设包含的 macOS 导出选项、替换素材后保留的图层参数、批量重试及旧版项目的处理步骤。英文自适应文档帮助入口改为 How macOS Creates Document Icons。同步[使用指南](USER_GUIDE.md)和[帮助搜索测试](../Tests/IconKilnTests/AppSettingsTests.swift)。

### 验证

在 macOS 27.3.1 上用 `plutil`、chinese-skill 和脚本核对双语资源，原键名和格式占位符保持一致。合并本轮 iOS 用语后，在解压的构建 17 中分别检查 1260 点和 650 点宽的窗口。每种语言的 8 个帮助主题共 42 条正文与打包资源一致，9 组关键词均能找到对应说明。另核对辅助功能标签，未逐项试听 VoiceOver。

## 2026-12-30 · 统一 iOS PNG 预览用语并明确双语命名规范 · [b92de74](https://github.com/BlankC6874/icon-kiln/commit/b92de74834b5f2e8333f31135e7d62e3a9eb578b)

### 工作内容

画布上方保留「预览视图」，英文改为 Preview。选择 iOS 的 PNG 格式后，在「预览风格」中切换「液态玻璃」和「未处理原素材」。后者显示将要导出的方形 PNG，保留图层编辑。同步更新[中文界面和帮助](../Sources/IconKilnCore/Resources/zh-Hans.lproj/Localizable.strings)与[使用指南](USER_GUIDE.md#为-iphone-和-ipad-制作-appicon)。

[命名约定](../AGENTS.md#界面命名与本地化)要求先核实操作和成品，再分别拟写中英文，在打包应用中核对控件、帮助和窄窗口。

### 验证

在 arm64 macOS 27.3.1、Xcode 27.3、Swift 6.4.4 和 Node.js 26.15.1 上运行 `swift test`、`npm test` 和 `bash Scripts/PackageMacOS.sh`。142 项 Swift 测试、33 项 Node 测试和打包校验通过。两种语言各 440 条资源的键名和占位符一致。

解压 1.0.7 构建 16，分别在 1260 点和 650 点宽的窗口中核对两种语言的预览控件。英文标签在窄窗口自动换行，选项完整可见。每种语言的 8 个帮助主题共 42 条正文均与资源一致，按新名称可搜到说明。首次自动化检查保存面板时中断。用新进程复验另存、切换预览和两次重开均通过，另存前后的项目数据一致。

在 2× 屏幕上对照 `ictool` 的 iOS 26 和 27 渲染，单张预览均为 1024 × 1024 像素。两种预览导出的 PNG 逐字节相同。`bash Scripts/CheckIOSExports.sh` 验证两种图标资源均通过 iPhone 和 iPad 编译。完整 VoiceOver、1× 屏和 iPhone、iPad 主屏幕待验。

## 2026-12-30 · 拆分工作台视图以兼容 Swift 6.1 类型检查 · [8cad115](https://github.com/BlankC6874/icon-kiln/commit/8cad115503bd9b54a118bb77f07b3ca8fd9db22c)

### 工作内容

在 [macOS 15 的检查](https://github.com/BlankC6874/icon-kiln/actions/runs/52708431211/job/163124443824)中，Xcode 16.4 的 Swift 6.1.2 编译器无法在时限内完成[工作台](../Sources/IconKiln/IconKilnApp.swift)的类型检查。分别构造左右面板、底栏、窗口操作、渲染任务和工具栏，保留原有布局和事件顺序。

### 验证

在 arm64 macOS 27.3.1、Xcode 27.3 和 Swift 6.4.4 上运行 `swift test` 和 `bash Scripts/PackageMacOS.sh`。142 项测试和归档校验通过。用解压后的应用重开 iOS PNG 项目，核对两代系统效果、单图、多尺寸和导出原图。两种预览下导出的 PNG 与拆分前逐字节一致。

本机没有 Xcode 16.4。Swift 6.1.2 的编译结果以 [macOS CI](../.github/workflows/macos.yml) 为准。

## 2026-12-30 · 在 iOS PNG 预览中切换系统效果与导出原图 · [5c78f48](https://github.com/BlankC6874/icon-kiln/commit/5c78f4801412fc3c793eb102c13555ae3a97656f)

### 工作内容

选择 iOS 的 PNG 格式时，[工作台](../Sources/IconKiln/IconKilnApp.swift)此前已请求 Apple 渲染，画布却一直显示静态原图。现在[预览内容](../Sources/IconKiln/IOSAppIconEditor.swift)默认选中「系统效果」，按 iOS 26 或 27 显示默认外观。选择「导出原图」可检查实际保存的图像。

单一尺寸、多尺寸和模版卡片同步切换。原图含透明像素时，底栏提示原因并禁用导出，仍可查看系统效果。[复验步骤](BUILDING.md#ios-与-ipados-应用图标)

### 验证

在 arm64 macOS 27.3.1、Xcode 27.3、Swift 6.4.4 和 Node.js 26.15.1 上运行 `swift test` 和 `npm test`，分别通过 142 和 33 项。用 `bash Scripts/PackageMacOS.sh` 打包并解压 1.0.7 构建 15，中英文各 440 个资源键和占位符一致。两种语言的帮助正文都与资源一致。

在 2× 屏幕上用重叠 SVG 检查两代设计。单图均为 1024 × 1024 像素，系统效果与独立运行 `ictool` 27.3 所得的对应世代图像最接近。两代的多尺寸示例有差异，导出原图相同。检查了窄窗口、透明度拦截、切换平台和格式、保存重开及撤销状态。

两种预览下导出的 PNG 逐字节一致。`bash Scripts/CheckIOSExports.sh` 确认 PNG 与资源目录默认图逐像素一致，分层图标和资源目录均通过 iPhone 与 iPad 免签编译。模拟器与真机主屏幕、完整 VoiceOver 朗读、1× 屏和 macOS 14、26 实机待验。

### 兼容与迁移

项目格式不变，原有 iOS 参数仍随项目保存。[预览内容](USER_GUIDE.md#检查外观和小尺寸效果)只在当前视图生效，不改变撤销记录或导出文件。切换平台、格式、设计世代或重开项目后恢复系统效果。

## 2026-12-30 · 移除图层去色开关并明确贴合范围 · [923009f](https://github.com/BlankC6874/icon-kiln/commit/923009f8c119866266d012636615dcb2225f8ef1)

### 工作内容

[图层面板](../Sources/IconKiln/IconKilnApp.swift)移除了去色开关。[贴合按钮](../Sources/IconKilnCore/Resources/zh-Hans.lproj/Localizable.strings)改为「使选中图层的图案贴合画框」。[帮助](../Sources/IconKiln/HelpTopic.swift)同步更新，iOS 导出说明按操作分段。[替换素材和构图预设](../Sources/IconKilnCore/IconProject.swift)不会再把旧图层的去色效果带给新图片。

### 验证

在 arm64 macOS 27.3.1、Xcode 27.3、Swift 6.4.4 和 Node.js 26.15.1 上运行 `swift test` 和 `npm test`，分别通过 141 和 33 项。用 `bash Scripts/PackageMacOS.sh` 打包并解压 1.0.7 构建 14。中英文资源各有 437 条，键名和占位符一致，简体中文译文通过 chinese-skill 界面检查。

在 2× 屏幕上将窗口缩至 650 × 590 点，中英文按钮均完整显示。用重叠 SVG 检查贴合和恢复，后层保持原样。两种语言的 8 个帮助主题各有 42 条正文与资源一致，能搜到新名称，两个旧名称均无匹配。完整 VoiceOver 朗读、1× 屏和 macOS 14、26 实机待验。

用两份只差去色设置的 v1 项目检查保存、重开、替换和撤销。6 张 128 px PNG 分别与预期逐像素一致。用 1.0.6 和构建 14 的读写模块交叉保存、重开，透明区域一致。`CheckNativePNG.mjs` 的 Alpha 采样为 0、0、128、255。`CheckClassicExports.mjs` 核对了项目重开的 PNG 和两种多尺寸输出。

### 兼容与迁移

项目版本规则不变。原来启用过去色的图层及其副本保留原有效果。要恢复原图颜色，可用「替换素材…」重新选择原文件。[旧项目操作说明](USER_GUIDE.md#项目兼容与回退)

## 2026-12-30 · 随项目恢复应用图标平台和 iOS 参数 · [dad2471](https://github.com/BlankC6874/icon-kiln/commit/dad2471be9e7f52838b004b2052355ee38053cbc)

### 工作内容

将 [iOS 选项](../Sources/IconKilnCore/IOSAppIcon.swift)纳入[项目](../Sources/IconKilnCore/IconProject.swift)和[编辑历史](../Sources/IconKiln/EditorSession.swift)。重新打开文件时恢复平台、格式、设计世代、外观、色相、当前预览资源和两项亮度。Mac 设置独立保留。切回 macOS 后可以[重置 iOS 设置](../Sources/IconKiln/IconKilnApp.swift)。更新[使用指南](USER_GUIDE.md#为-iphone-和-ipad-制作-appicon)及[构建与验收](BUILDING.md#项目互读与-png-实际尺寸)。

### 验证

在 arm64 macOS 27.3.1、Xcode 27.3、Swift 6.4.4 和 Node.js 26.15.1 上运行 `swift test` 和 `npm test`，分别通过 140 和 33 项。`bash Scripts/PackageMacOS.sh` 生成 1.0.7 构建 13。解压后保存 iOS 26 项目，退出后重开，色相 70%、深色亮度 −20%、着色亮度 +24% 及资源目录选择均已恢复。两次导出的三张 PNG 和清单逐字节一致。`bash Scripts/CheckIOSExports.sh` 验证两种资源均可为 iPhone 和 iPad 编译。使用 v1.0.6 标签源码和新版读写模块交叉检查，旧版拒绝两份 v7，兼容副本、旧版 v1 和 v6 的构图与基准相同。模拟器、移动设备与完整 VoiceOver 待验。

### 兼容与迁移

非默认 iOS 选项需要 v7，1.0.6 和 1.0.7 构建 12 可读 v1 至 v6。在 macOS 平台重置 iOS 设置后[另存兼容副本](USER_GUIDE.md#将项目交给-106-用户)。旧项目默认使用 macOS。构图预设不包含 iOS 选项。

## 2026-12-30 · 按当前平台的 PNG 尺寸显示单一尺寸预览 · [dfca31b](https://github.com/BlankC6874/icon-kiln/commit/dfca31baaf01024d4bac499764f9fed482b1523e)

### 工作内容

让[编辑器](../Sources/IconKiln/EditorSession.swift)依据当前平台的 PNG 尺寸和屏幕倍率计算预览框。[工作台](../Sources/IconKiln/IconKilnApp.swift)切换尺寸时检查缩略图缓存。同步[偏好说明](USER_GUIDE.md#检查实际像素和小尺寸图标)和[设计规范](DESIGN.md)。

### 验证

在 arm64 macOS 27.3.1、Xcode 27.3 上运行 `swift test --filter EditorSessionTests`，36 项通过。测试覆盖 1×、2×、全部模版、跨平台切换和拖动。解压构建 13 后，在 2× 屏幕的中英文界面测量 Mac 64、128、256、512 和 1024 px 五档。中文界面另测 iOS 1024 px，窄窗口保持原尺寸并可滚动。旧项目 128 px PNG 的 Alpha 采样为 0、0、128、255。物理 1× 屏幕待验。

## 2026-12-30 · 修复透明 SVG 去色时的色差并改进图层控件名称 · [33d899d](https://github.com/BlankC6874/icon-kiln/commit/33d899d4765ce60c425b1d601ac50ef88fc89c2c)

### 工作内容

在[图像处理](../Sources/IconKilnCore/Artwork.swift)和[分层导出](../Sources/IconKilnCore/LayeredExport.swift)之间区分实际去色和左上角无法取色两种情况。左上角透明或半透明时保留原本可直接导出的 SVG。在[图层说明](USER_GUIDE.md#编辑与预览)和帮助中使用「去除纯色背景」和「让图案贴合画框」，说明取色范围、等比缩放和原图保留规则。

### 验证

在 arm64 macOS 27.3.1、Xcode 27.3、ictool 27.3 (151) 上运行 `swift test --filter 'LayeredExportTests|testRemovingCornerColorKeepsOtherPixels'`，10 项通过。使用[重叠 SVG](../Experiments/AppleIcon/README.md)和默认蓝底，macOS 27 默认外观下，勾选前景去色曾使 1024 px 成品的 155,677 个像素发生变化。只将前景换成等效 PNG 可复现。修复后，两层开关的四种组合与原全关基准的像素差异均为零。另验不透明白色角点可清除图案内外的同色像素，半透明角点保持原样。此项颜色对照未覆盖其他系统版本。

## 2026-12-30 · 在工作台预览和导出 iPhone 与 iPad 图标 · [aaa84bb](https://github.com/BlankC6874/icon-kiln/commit/aaa84bb4f8680dd1cab7816f1c49d361c1d47677)

### 工作内容

在[应用图标工作台](../Sources/IconKiln/IconKilnApp.swift)增加[平台和导出选项](../Sources/IconKiln/IOSAppIconEditor.swift)及[五种场景预览](../Sources/IconKiln/IOSIconGallery.swift)。将焦点命令的观察范围限制在菜单，避免编辑器空闲时反复刷新。静态导出核对当前作品和透明度，分层包可独立导出。同步[使用指南](USER_GUIDE.md#为-iphone-和-ipad-制作-appicon)和[设计规范](DESIGN.md)，将[开发版](../macos/Info.plist)设为 1.0.7 构建 12。

### 验证

在 arm64 macOS 27.3.1、Xcode 27.3、Swift 6.4.4 和 Node.js 26.15.1 上，`swift test` 通过 132 项，`npm test` 通过 33 项。`bash Scripts/PackageMacOS.sh` 通过签名、架构和资源检查。解压后检查中英文界面、650 × 600 窗口、平台切换、拖动与 ⌘Z、透明像素拦截和 ⌘S。色相控件改用百分比后重新打包，复查中文窄窗口和三种导出。按[验收指南](BUILDING.md)运行 `CheckIOSExports.sh`，两种资源均通过 iPhone 和 iPad 编译，独立 PNG 与默认图逐像素相同。Mac 回归覆盖 `CheckNativePNG.mjs` 的 0、0、128、255，`CheckClassicExports.mjs` 的重开还原和十档对照，`CheckBatchExports.mjs` 的两项保留和一项重试，以及 `CheckLayeredExports.sh` 的六张渲染图和示例编译。完整 VoiceOver、1× 屏幕、macOS 14 和 26 实机、Composer 交互回读及移动设备外观待验。

### 兼容与迁移

项目仍按作品内容写 v1 至 v6。平台、iOS 预览和导出选项仅在当前编辑期间保留，不写入项目或构图预设。清除或重开后默认使用 macOS。拷贝图标和批量导出需切回 macOS。

## 2026-12-30 · 验证两种图标在 iPhone 和 iPad 工程中的编译结果 · [564df44](https://github.com/BlankC6874/icon-kiln/commit/564df44e4989f0643ed60a847756f9286eb015b4)

### 工作内容

新增 [Xcode 示例工程](../Experiments/AppleIcon/IOSProbe.xcodeproj/project.pbxproj)、[独立解码检查](../Scripts/CheckIOSExports.mjs)和[编译脚本](../Scripts/CheckIOSExports.sh)。按[验收步骤](BUILDING.md#ios-与-ipados-应用图标)将同一构图的分层包和资源目录分别放入工程副本，核对编译后的主图标声明和资源。

### 验证

在 arm64 macOS 27.3.1、Xcode 27.3、iPhoneOS 27.3 SDK 和 Node.js 26.15.1 上，以透明 Logo、满幅照片和重叠 SVG 分别运行 `bash Scripts/CheckIOSExports.sh "$run"`。六次免签构建均通过，iPhone 和 iPad 都包含主图标和三种外观。另有八组刻意损坏的样本均被拒绝。未验证模拟器、真机和 App Store 提交。

## 2026-12-30 · 区分 Apple 平台预览和 iOS 静态原图 · [bd2af2d](https://github.com/BlankC6874/icon-kiln/commit/bd2af2d3d0078de1f63b53e761607b9d82f0409a)

### 工作内容

为 [Apple 渲染器](../Sources/IconKilnCore/AppleIconPreview.swift)增加 iOS 26 和 27 的默认、深色、单色和着色预览。[静态编码器](../Sources/IconKilnCore/IOSAppIcon.swift)从可见图层生成不带系统蒙版的 1024 px 默认图、深色图和灰度着色图。两种亮度调整相互独立。[Mac 导出](../Sources/IconKilnCore/ClassicExport.swift)拒绝使用 iOS 渲染结果。

### 验证

在 arm64 macOS 27.3.1、Xcode 27.3 和 ictool 27.3 (151) 上，`swift test` 通过。用 [Apple 实验样本](../Experiments/AppleIcon/README.md)渲染 30 张图，pngjs 解码后每组十张图的像素两两不同。以 Alpha ≥ 128 测量，iOS 图标宽高均为 1024 px，Mac 为 824 px。图层透明度、默认图内部透明孔洞和灰度编码另由[单元测试](../Tests/IconKilnCoreTests/IOSAppIconTests.swift)覆盖。系统桌面外观待验。

## 2026-12-30 · 调整图标开发优先级并分隔双语声明 · [444fc7e](https://github.com/BlankC6874/icon-kiln/commit/444fc7e6216d1344b9e70f57bbb8565647c02b1c)

### 工作内容

在[贡献约定](../AGENTS.md)中将 iOS 和 iPadOS AppIcon 列为首要扩展，暂缓 Windows ICO。保留[第三方声明](../NOTICE.md)的中英文正文，删除语言标题，用分隔线区分两部分。

### 验证

在 macOS 27.3.1、Node.js 26.15.1 上运行 `npm run check:docs` 和 `git diff --check`，均通过。核对中文在前、英文在后，发布页返回 HTTP 200。此项未改变运行行为。

## 2026-12-29 · 恢复双语首页的安装包链接 · [7207617](https://github.com/BlankC6874/icon-kiln/commit/72076179c69f13c75f28e16372a3c730eddc7bb4)

### 工作内容

在[中文首页](../README.md)和[英文首页](../README_EN.md)的安装步骤中为应用 ZIP 补上 v1.0.6 的直接下载链接，保留对应的校验文件链接、校验命令及精简后的首页布局。应用版本与发布附件未改动。

### 验证

在 macOS 27.3.1 arm64、Node.js 26.15.1 上运行 `npm run check:docs` 和 `git diff --check`，均通过。从两处新增链接对应的 GitHub Release 下载应用 ZIP 和同版本 SHA-256 校验文件，执行 `shasum -a 256 -c icon-kiln-macos-arm64.zip.sha256`，结果为 `OK`。本次只修复文档链接，未重建或启动应用。

## 2026-12-29 · 将英文首页改名为 README_EN.md · [d73eaea](https://github.com/BlankC6874/icon-kiln/commit/d73eaea6a4b443acbef4d02bb0f82ece946c549e)

### 工作内容

[英文首页](../README_EN.md)与[英文变更日志](../CHANGELOG_EN.md)统一使用大写语言后缀。[迁移检查](../Scripts/Changelog.mjs)区分指向英文首页、[英文文档索引](README_EN.md)和[英文使用指南](USER_GUIDE_EN.md)的链接。

### 验证

在 macOS 27.3.1 arm64、Node.js 26.15.1 上，Git 确认改名前后文件内容一致。`npm test` 的 33 项测试通过，覆盖远端旧文件名和已迁移的章节锚点。`npm run check:readme` 和 `npm run check:docs` 均通过。

## 2026-12-29 · 将英文变更日志改名为 CHANGELOG_EN.md · [94d270a](https://github.com/BlankC6874/icon-kiln/commit/94d270a73ebbb170cf334423b5f0799f4f1cc1b9)

### 工作内容

[英文变更日志](../CHANGELOG_EN.md)的语言后缀改为大写。[命名约定](../AGENTS.md#文件与目录命名)、首页、文档索引、工程记录和[检查脚本](../Scripts/CheckChangelog.mjs)同步更新。更新 PR 时，脚本可以按远端旧提交中的实际文件名检查链接。

### 验证

在 macOS 27.3.1 arm64、Node.js 26.15.1 上运行 `npm test`，33 项测试通过，其中包括 22 项日志测试。`node Scripts/CheckChangelog.mjs --local` 和两份文件树检查均通过。Git 确认英文变更日志的内容未变。指向四个旧提交或标签的五处链接保留原文件名，逐项核对后均有效。

## 2026-12-29 · 删除双语首页的版本下载行 · [6e452a1](https://github.com/BlankC6874/icon-kiln/commit/6e452a106ed5a6da60cd339d8ed9602cd2d7dd44)

### 工作内容

[中文首页](../README.md)和[英文首页](../README_EN.md)删除了简介与工作台截图之间的版本下载和发布说明链接。安装步骤保留了校验文件链接和验证命令。

### 验证

在 macOS 27.3.1 arm64 上对比两份 README，确认各删除一行链接和一个空行。`npm run check:docs`、`npm run check:readme` 和 `git diff --check` 均通过。

## 2026-12-29 · 在持续集成中检查文档链接与图片 · [ede6ac5](https://github.com/BlankC6874/icon-kiln/commit/ede6ac5f4201fbf885eff1224178946255df9914)

### 工作内容

运行 `npm run check:docs` 可检查所有已跟踪 Markdown 的本地链接、图片和章节锚点。[检查脚本](../Scripts/CheckDocs.mjs)按 Git 中的路径区分大小写，支持中文锚点、重复标题和 HTML 的 `href`、`src` 属性。[文档工作流](../.github/workflows/readme-tree.yml)在 PR 和主分支上同时检查两份文件树及文档引用。外链仍需单独核对。

### 验证

在 macOS 27.3.1 arm64、Node.js 26.15.1 上运行 `npm test`，32 项测试全部通过。[引用检查用例](../Scripts/CheckDocs.test.mjs)覆盖旧路径、大小写错误、缺图、错误锚点和编码错误。追加本次工程记录前，`npm run check:docs` 核对了 16 份文档中的 1,047 处本地引用，`npm run check:readme` 确认两份文件树均覆盖 110 个跟踪文件。

## 2026-12-29 · 将文档迁入 Docs 并精简双语首页 · [322b960](https://github.com/BlankC6874/icon-kiln/commit/322b960fabeb3091185e1c40b38514ab0c5dc9b8)

### 工作内容

[项目首页](../README.md)和[英文首页](../README_EN.md)都从 337 行精简到 50 行。首页保留下载、校验、安装、文件夹图标示例、构建入口和特别鸣谢。[文档索引](README.md)汇集[使用指南](USER_GUIDE.md)、[构建与验收](BUILDING.md)、[设计规范](DESIGN.md)、工程记录和完整文件树。[命名约定](../AGENTS.md#文件与目录命名)说明 `Docs/` 内的文件名和中英文后缀。

[日志检查](../Scripts/Changelog.mjs)按迁移后的相对路径比对历史正文。[PR 链接检查](../Scripts/CheckChangelog.mjs)仍能识别指向旧提交中原文件的永久链接。

### 验证

在 macOS 27.3.1 arm64、Xcode 27.3 上，从该提交的干净归档运行 `swift test`、`bash Scripts/PackageMacOS.sh` 和 `bash Scripts/CheckMacOSPackage.sh dist/macos`。121 项测试通过，解压后核对了图标、双语资源、签名、项目关联、许可证和第三方声明。本次未重新走查图形界面。

迁移前两份工程记录各有 159 条。逐条对比确认，除了相对链接的目标，标题、顺序和正文均保留。两张截图与原文件逐字节一致，两份 Icon Composer 清单中的五个图层资源都能找到。按 Git 对象、GitHub API 和公开页面核对了原有的 248 个不同外链，另核对了首页新增的校验文件下载地址。未重新下载正式包。

## 2026-12-29 · 修订简体中文工作台、设置与帮助文案 · [20b211f](https://github.com/BlankC6874/icon-kiln/commit/20b211f733919e8b1c69dc42746377ca67fdd325)

### 工作内容

[简体中文界面](../Sources/IconKilnCore/Resources/zh-Hans.lproj/Localizable.strings)统一了工作台、批量面板和辅助功能提示中的控件名称。[设置](../Sources/IconKiln/AppSettings.swift)说明自动贴合只影响新导入的应用图标，按实际像素预览 PNG 只适用于三类模版的「单一尺寸」预览。[离线帮助](../Sources/IconKiln/HelpTopic.swift)补充了可检索的菜单名称，以及用 1.0.5 打开项目之前处理扩展名、自适应文档和锁定图层的步骤。[使用指南](USER_GUIDE.md#手动导出自适应文档图标106)列出新旧帮助入口。

### 验证

在 macOS 27.3.1 arm64、Xcode 27.3 上，用 chinese-skill 1.4.0 的 `chinese_lint.py --kind prose --style ui --fail-level warning` 检查单独提取的译文。418 条中修改 157 条，原有的 32 条提示均已消除。中英文资源键和占位符一致，原有快捷键均保留。`swift test` 的 121 项测试和 `bash Scripts/PackageMacOS.sh` 的归档校验通过。

从 ZIP 解压后分别以简体中文和英文启动，核对 650 点宽的工作台、批量面板、5 个设置选项卡和 8 个帮助主题。两种语言各 42 条 `help.*` 正文均与辅助功能文本一致。中文指南中 9 组搜索均找到对应内容。用临时文字层验证了 ⌘L 锁定、解锁、取消清除和「不保存并清除」。未逐项触发所有错误和恢复确认框，未完整听测 VoiceOver。

## 2026-12-29 · 在双语 README 中致谢 chinese-skill 和 Keep a Changelog · [95de740](https://github.com/BlankC6874/icon-kiln/commit/95de7407abcd5dcb7c215acaa2a62c4f5d8f4c91)

### 工作内容

[特别鸣谢](../README.md#特别鸣谢)和 [Credits](../README_EN.md#credits) 链接到 chinese-skill 仓库与 Keep a Changelog 官网，说明两者分别如何帮助审校简体中文界面和按版本整理[变更日志](../CHANGELOG.md)。两份 README 均将离线帮助主题数更正为 8 个。

### 验证

核对了 GitHub 仓库地址、Keep a Changelog 1.1.0 的中英文页面和[帮助菜单](../Sources/IconKiln/HelpGuide.swift)。在 Node.js 26.15.1 上运行 `npm run check:readme`，两份目录树均覆盖 102 个跟踪文件。新增中文段落通过 chinese-skill 的 README 检查，`git diff --check` 通过。

## 2026-12-29 · 在版本日志中链接正式包的验收结果 · [662cb69](https://github.com/BlankC6874/icon-kiln/commit/662cb69bb07d4c5cebb618343b89c8e4fd45f81a)

### 工作内容

在[变更日志](../CHANGELOG.md#106---2026-12-22)中，1.0.1 至 1.0.6 的「发布后复核」可直接打开正式包的验收记录。1.0.4 单独标明[构建 6 的复核范围](DEVELOPMENT_LOG.md#2026-12-17--核对-104-发布文件并推进验收归档--19eb6bb)。[贡献约定](../AGENTS.md#变更日志)和[日志检查](../Scripts/Changelog.mjs)要求两种语言链接到同一项复核。

### 验证

在 macOS 27.3.1 arm64、Node.js 26.15.1 上运行 `npm test`，24 项通过。[规则测试](../Scripts/CheckChangelog.test.mjs)确认遗漏一侧链接、复用同一链接、引用错误语言或不同记录时均会报错。用 `git merge-base --is-ancestor` 逐版核对复核提交与发布提交的关系，1.0.4 以构建 6 的提交为准。`node Scripts/CheckChangelog.mjs --local`、`npm run check:readme` 和 `git diff --check` 均通过。未找到 1.0.0 单独复核下载包的记录，保留首版安装与回退测试的链接。

## 2026-12-29 · 精简双语版本说明并写明手动更新条件 · [5cce90b](https://github.com/BlankC6874/icon-kiln/commit/5cce90b810d0bd339b76d4eb5176123d3bfd39bc)

### 工作内容

[中文变更日志](../CHANGELOG.md)和[英文变更日志](../CHANGELOG_EN.md)按用户操作说明七个版本的变化。1.0.4 分别说明构建 7 的旁白修复和构建 6 的更新方法。1.0.5 和 1.0.6 列出需要手动替换的测试版。1.0.1 的应用图标改动单列一项。

### 验证

在 macOS 27.3.1 arm64、Node.js 26.15.1 上运行 `node Scripts/CheckChangelog.mjs --local` 和 `git diff --check`，均通过。对照发布标签中的中英文界面文案，核对「启动时检查更新」「按实际像素预览 PNG」「自适应文档」等名称。中文措辞检查通过，两种语言的条目数均从 62 项增至 63 项，逐版分类和顺序一致。本次仅修订文档，未重新安装旧版。

## 2026-12-29 · 在本地和 CI 中校验两类双语日志 · [611e2ff](https://github.com/BlankC6874/icon-kiln/commit/611e2ff0ba76751ed828f2d363a8a3b272f58135)

### 工作内容

[日志规则](../Scripts/Changelog.mjs)分别检查版本变更和工程记录。[检查脚本](../Scripts/CheckChangelog.mjs)从 Git 标签读取构建号，核对两种语言的工程记录和 PR 链接。新建 PR 前可用 `--draft` 核对候选描述。[工作流](../.github/workflows/changelog.yml)还会在合并到主分支后检查四份日志。详见[贡献约定](../AGENTS.md#changelog-条目验收)和[本地检查步骤](../README.md#从源码构建和检查)。

### 验证

在 macOS 27.3.1 arm64、Node.js 26.15.1 上运行 `node --test Scripts/CheckChangelog.test.mjs`，17 项规则测试通过。`npm test` 共 23 项通过。`npm run check:readme` 确认两棵目录树覆盖 102 个文件，`node Scripts/CheckChangelog.mjs --local` 和 `git diff --check` 通过。

在隔离的 Git 副本中模拟首次迁移、后续维护和更新「未发布」区。`--draft` 和 PR 事件检查均接受完整的双语链接。删去英文链接、引用早于记录的提交、遗漏新增条目或改写历史正文时，检查均失败并报告文件和行号。翻译含义和实际发布日期仍需人工核对。

### 兼容与迁移

新 PR 的每项实现都要链接两份工程记录。只有维护工作时，「未发布」可以留空。更新已有 PR 时，继续先核对并更新描述，再推送提交。

## 2026-12-29 · 说明项目回退条件和同版本构建更新方法 · [f6831de](https://github.com/BlankC6874/icon-kiln/commit/f6831de3ac79971c6fc783156ec10e10794728bc)

### 工作内容

[变更日志](../CHANGELOG.md#106---2026-12-22)和[安装说明](../README.md#安装更新与回退)分别说明 v5 和 v6 项目如何另存为 1.0.5 可读的副本。[文件生命周期](../AGENTS.md#文件生命周期)补充扩展名标签对项目版本的影响。另说明恢复首次导入图标需要匹配的备份，列出从 1.0.4 构建 6 手动更新至构建 7 的步骤。

### 验证

在 macOS 27.3.1 arm64、Xcode 27.3、Swift 6.4.4 上运行 `swift test --filter 'IconProjectTests.test(DocumentExtensionNormalizationAndProjectRollback|LockRoundTripProtectsArtworkAndPreservesRenderedPixels|RejectsCorruptAdaptiveDocumentLabelsVersionsAndLayeredFormats)|AdaptiveExportTests'`，5 项通过。[项目测试](../Tests/IconKilnCoreTests/IconProjectTests.swift)确认有扩展名标签时切换模版仍写 v6，清空标签并切回普通文档后有锁定层写 v5，解锁后样本恢复为 v1。[导出测试](../Tests/IconKilnCoreTests/AdaptiveExportTests.swift)核对多尺寸布局和独立 PNG。本次未重新安装旧版。

## 2026-12-29 · 按版本整理变更日志并保留原始工程记录 · [a1d72d3](https://github.com/BlankC6874/icon-kiln/commit/a1d72d3f37f9b571b4a8175ff291427f1cf33fc8)

### 工作内容

[中文变更日志](../CHANGELOG.md)和[英文变更日志](../CHANGELOG_EN.md)按 1.0.0 至 1.0.6 的实际交付内容分组。版本号链接到与上一版的差异，首版链接到源码。每版附下载入口和工程记录。[中文工程记录](DEVELOPMENT_LOG.md)与[英文工程记录](DEVELOPMENT_LOG_EN.md)保留原文、实现提交和验收证据，页首可按版本查找历史 PR。

### 验证

2026-12-29 在 macOS 27.3.1 arm64、Node.js 26.15.1 上，对照 GitHub Releases 的发布日期和七个标签中的 `macos/Info.plist`，核对每种语言的 62 项变化。1.0.4 在 12 月 17 日首发构建 6，12 月 18 日更新为构建 7。用 `git show` 与 Markdown 解析结果对照[拆分前的日志](https://github.com/BlankC6874/icon-kiln/blob/5062a92731885c2980599a4667c7209533886764/CHANGELOG.md)，每种语言原有的 152 条记录逐字节一致，标题锚点全部保留。`npm run check:readme` 和 `git diff --check` 通过。

### 兼容与迁移

核对 51 个历史 PR 描述中的 308 处日志链接。305 处使用固定提交，均在对应文件中找到原锚点。另 3 处引用已删除的分支，页首索引提供 #2、#3、#4 的固定提交链接。已从 GitHub 读回这三个替代目标以及未合并的 #48 的两份记录，文件均与本地 Git 对象一致。旧 PR 描述保持原样。

## 2026-12-23 · 归档 1.0.5 和 1.0.6 发布验收并将测试目录推进到 1.0.7 · [869c9ab](https://github.com/BlankC6874/icon-kiln/commit/869c9ab44ab1e80ced2f9463ca360b43117b310d)

### 工作内容

[验收脚本](../Scripts/NewTestRun.mjs)将新结果写入 `test-results/test-results-1.0.7/`。[中文](../README.md#从源码构建和检查)和[英文](../README_EN.md#build-from-source)示例已同步。历史目录保留原名，应用仍为 1.0.6（构建 11）。

### 验证

2026-12-23 在 macOS 27.3.1 arm64、Node.js 26.15.0 上运行 `node Scripts/NewTestRun.mjs cycle-start`，新目录位于 1.0.7 下。`npm test` 的 15 项测试、`npm run check:readme` 和 `git diff --check` 均通过。

用 `gh release download` 重新下载 [1.0.5](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.5) 和 [1.0.6](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.6) 各四个附件，SHA-256 均匹配。两份源码 ZIP 的提交号与标签一致，分别有 91 和 99 个文件与对应提交逐字节相同。用各标签的[打包检查脚本](../Scripts/CheckMacOSPackage.sh)复核 arm64、最低系统 macOS 14、签名和资源，均通过。

两次发布的本机记录均来自 macOS 27.3。临时目录内的全新安装、从上一版升级和回退均通过，样本项目与备份未变。以下更新结果以各自发布当天为准。

- **2026-12-18 · 1.0.5（构建 8）**。[发布 CI](https://github.com/BlankC6874/icon-kiln/actions/runs/50250465920) 和 [#48 的验收记录](https://github.com/BlankC6874/icon-kiln/pull/48)对应本机 `release-build-8-nCYPWi`。1.0.4 构建 7 提示升级到 1.0.5。模拟 1.0.5 构建 7 时提示更新到构建 8，构建 8 显示已是最新版本。
- **2026-12-22 · 1.0.6（构建 11）**。[发布 CI](https://github.com/BlankC6874/icon-kiln/actions/runs/50998789886) 和 [#49](https://github.com/BlankC6874/icon-kiln/pull/49) 对应本机 `release-build-11-tEsFkk`。线上更新检查向 1.0.5 构建 8 提供 1.0.6，向 1.0.6 构建 9、10 提供构建 11，构建 11 显示已是最新版本。1.0.5 按预期拒绝 v5、v6 项目。清空扩展名、切回普通文档并解锁图层后另存副本，两版均能读取，渲染像素一致。

两次发布均通过 macOS 15 和 26 的自动测试及打包。macOS 14、26 实机交互、实体 1× 屏、完整旁白语音走查和第三方应用的图标显示仍待验。

## 2026-12-22 · 从变更日志直接查看提交差异 · [371e79e](https://github.com/BlankC6874/icon-kiln/commit/371e79e6303ae47fdcaefce4d9a2df126e01b1d9)

### 工作内容

点击中英文日志标题或正文中的短提交 ID，即可在 GitHub 查看该次提交改动的文件和具体差异。[日志检查](../Scripts/CheckChangelog.mjs)按[贡献约定](../AGENTS.md#changelog-条目验收)核对两版标题中的链接，确保它指向对应的完整提交。

### 验证

在 macOS 27.3、Node.js 26.15.0 上运行 `npm test`，15 项测试通过。逐一核对每版日志中 150 个历史标题和 6 处正文引用，链接均与 Git 记录一致，原有条目锚点保持不变。`npm run check:readme` 和 `git diff --check` 通过。

## 2026-12-22 · 更新 1.0.6 正式版下载与升级说明 · [d2a582c](https://github.com/BlankC6874/icon-kiln/commit/d2a582c4617d37e9c8a3d77ecee650a0b22b4a0b)

### 工作内容

[安装说明](../README.md#安装更新与回退)指向 1.0.6 构建 11，列出项目升级、回退和同构建测试包的替换方法。同步[英文说明](../README_EN.md#install-update-and-roll-back)和自适应文档的使用入口。

### 验证

在 macOS 27.3 上核对 [Info.plist](../macos/Info.plist) 和打包版本。14 项 Node 测试、双语 README 目录树及差异检查通过。新版下载与线上更新结果在发布后复核。

### 兼容与迁移

1.0.5 可以在「设置…」→「更新」中检查新版。1.0.6 构建 11 测试版与正式版同号，需要手动替换。若要用 1.0.5 继续编辑，先清空自适应文档的扩展名，切回普通文档，解锁所有图层并另存副本。

## 2026-12-22 · 手动导出自适应文档图标并说明使用限制 · [9764dcb](https://github.com/BlankC6874/icon-kiln/commit/9764dcb434dd3ad46257af96c0aa4628f09b1d30)

### 工作内容

在「文档」的「样式」中选择「自适应文档」并填写可选扩展名。[渲染器](../Sources/IconKilnCore/AdaptiveDocument.swift)在 16 和 32 点放大图案、隐藏文字，大图为文字留白。[导出](../Sources/IconKilnCore/ClassicExport.swift)和多尺寸预览共用十张图。工作台、保存面板、批量导出和[离线帮助](../Sources/IconKiln/HelpTopic.swift)解释接收应用选图、Finder 粘贴和文件关联的限制。详见[使用说明](USER_GUIDE.md#手动导出自适应文档图标106)。

### 验证

macOS 27.3、Apple Silicon、Xcode 27.3。121 项 Swift 测试和 14 项 Node 测试通过。解压构建 11，在 Finder 双击项目，核对中英文工作台、窄窗口和导出提示。ICNS 与 iconset ZIP 的十档图像逐像素一致。分别为项目副本设置 ICNS 和单张 PNG，NSWorkspace 读回时只有 ICNS 保留了两种版式。原生项目图标的 36 档读回和 10 档 Quick Look 对照通过。其他应用的取图行为、实体 1× 屏、macOS 14 和 26 及完整旁白流程待验。

### 兼容与迁移

选用自适应文档或保留扩展名标签时，项目保存为 v6。交给 1.0.5 前先清空标签，改选普通文档，解锁全部图层，再另存副本。原有 .iconkiln 的系统合成和打开方式保持不变。

## 2026-12-22 · 复查系统刷新后的项目文稿图标 · [cdeaf6a](https://github.com/BlankC6874/icon-kiln/commit/cdeaf6a735e52f22f3d1822c46350abc955eea8a)

### 工作内容

新增[项目图标检查](../Scripts/CheckProjectIcon.swift)。按[本机检查步骤](../README.md#从源码构建和检查)核对默认编辑器和首次取图，发现空白文稿或标准尺寸仍为旧图时限时复查。保留首帧、最终图和 Quick Look 对照。不改变应用的打开流程或图标声明。

### 验证

macOS 27.3 上，早期工具在系统更新图标前就结束。隔离类型复现了先前取过的白纸和静态文稿，重读后均更新，持续空白的反例按预期失败。两个新进程分别一次读取 36 档 `.iconkiln` 均有徽标，其中 10 档标准尺寸另与 Quick Look 对照通过。用同一取图程序对比 Preview 的 STL、Xcode 的 Swift 源文件和工程。其他系统版本及第三方附件界面待验。

## 2026-12-22 · 由 macOS 按显示尺寸合成项目文稿图标 · [5bacebe](https://github.com/BlankC6874/icon-kiln/commit/5bacebe221bf4c9d5bda7066cd672790b7a69770)

### 工作内容

1.0.6 构建 10 保留[项目文件类型和 Finder 编辑器](../macos/Info.plist)。macOS 按显示尺寸组合应用徽标、折角纸和扩展名。[打包脚本](../Scripts/PackageMacOS.sh)移除固定文稿图标，[包检查](../Scripts/CheckMacOSPackage.sh)防止旧图标声明或资源重新进入应用。[工作台](DESIGN.md#原生操作)的普通文档模版保持不变。

### 验证

在 macOS 27.3、Apple Silicon、Xcode 27.3 上运行 `swift test` 和 `npm test`，分别通过 110 项与 14 项。运行 `bash Scripts/PackageMacOS.sh`，解压应用后在 Finder 双击项目。冷启动恢复 128 px 旧项目，运行中复用原窗口并恢复 256 px 锁定图层。Finder 的 16、24、32 点图标隐藏文字，48、64、128 点显示 ICONKILN。Quick Look 也能按尺寸合成。独立命令行程序通过 `NSWorkspace.icon(forFile:)` 取图仍得到空白折角纸。其他应用、物理 1× 屏及 macOS 14、26 实机显示待验。

### 兼容与迁移

项目格式和标识不变，原项目无需重存。可按[从 Finder 打开项目的步骤](USER_GUIDE.md#保存项目与使用图标)选用新构建。

## 2026-12-21 · 预设保留应用图标的背景选择 · [c3dd906](https://github.com/BlankC6874/icon-kiln/commit/c3dd90687bf5d5a649a2af965be611ef4868d550)

### 工作内容

保存应用图标预设时，[构图设置](../Sources/IconKilnCore/IconProject.swift)记住当前显示的「无色」或「颜色」。这样从自动贴合的应用图标切换到 PNG 时，预设不会意外加上底色。

### 验证

在 macOS 27.3 上运行 `swift test --filter CompositionPresetsTests`，7 项通过。核对两个方向的互换，背景随预设，贴合范围和图片随目标图层。

## 2026-12-21 · 区分 1.0.6 测试包与正式版 · [219dfc6](https://github.com/BlankC6874/icon-kiln/commit/219dfc6fa6a3faf17b9ebeef6599abc9b4c0b6c2)

### 工作内容

[打包版本](../macos/Info.plist)为 1.0.6 构建 9。按[源码构建步骤](../README.md#从源码构建和检查)验收，下载链接仍提供 1.0.5。

### 验证

在 macOS 27.3、Apple Silicon、Xcode 27.3 上从干净源码运行 `swift test` 和 `bash Scripts/PackageMacOS.sh`。解压核对版本、arm64、签名、项目关联和两份图标各十档。最终整合版 110 项 Swift 测试和 14 项 Node 测试通过。macOS 14、26 实机、物理 1× 显示器和完整 VoiceOver 朗读待验。

### 兼容与迁移

本次仅提供测试包，未发布正式版。

## 2026-12-21 · 保存和套用本机构图预设 · [c63ebae](https://github.com/BlankC6874/icon-kiln/commit/c63ebae3f81f7d9da8e8d7acb3b6a60b0e7e4997)

### 工作内容

在「画布」旁打开[构图预设](../Sources/IconKiln/CompositionPresets.swift)并命名保存。按图层类型和顺序复用[构图参数](../Sources/IconKilnCore/IconProject.swift)，或在空画布保存通用画布设置。套用后按 ⌘Z 一次还原。删除预设须确认。

### 验证

在 macOS 27.3 解压应用中保存预设，重启后将照片构图套用到另一张标志图。核对模版、位置、128 px 尺寸、原始图片及撤销重做。图层顺序不匹配或预设需要修改锁定层时，提示原因并保留作品。

### 兼容与迁移

预设仅保存在这台 Mac 上，不含图片、文字内容、图层名称和应用图标备份。

## 2026-12-21 · 锁定图层并保护批量替换目标 · [c388e8f](https://github.com/BlankC6874/icon-kiln/commit/c388e8f78e82368f60f8ae9a5e98f428d6c67856)

### 工作内容

点击[图层锁](../Sources/IconKiln/IconKilnApp.swift)或按 ⌘L 切换锁定。锁定层保留在成品中，禁止修改、删除或跨层排序。[批量替换](../Sources/IconKilnCore/BatchExport.swift)跳过锁定图片，所有可见图片均锁定时提示先解锁。

### 验证

在 macOS 27.3 用 1.0.5 保存照片项目，在测试包重开、锁定、撤销、重做、保存和重开。锁定前后 PNG 逐字节一致。1.0.5 拒绝带锁项目，解锁另存后可读，导出 PNG 与原图一致。批量面板禁用了全部锁定时的选材入口。

### 兼容与迁移

有锁定图层时[项目](../Sources/IconKilnCore/IconProject.swift)写为 v5。旧项目默认解锁。回退到 1.0.5 前请解锁全部图层并另存副本，按内容写为 v1–v4。

## 2026-12-21 · 从文件菜单重开最近项目 · [b0744db](https://github.com/BlankC6874/icon-kiln/commit/b0744dbba6e36121e2bf452d217bf7d84c287c16)

### 工作内容

「文件」→「最近打开」在[本机列表](../Sources/IconKiln/RecentProjects.swift)中保留最近成功打开或保存的 10 份项目。同名时显示目录。沿用[未保存确认](../Sources/IconKiln/EditorSession.swift)，可清除菜单。

### 验证

在 macOS 27.3 上用解压应用切换两个项目。取消后保留复制的图层，撤销后正常切换，重启后菜单仍有记录。`swift test` 覆盖去重、同名、缺失和损坏文件、保存失败与清空列表。

### 兼容与迁移

仅记录本机项目路径。清除记录不删除文件。

## 2026-12-21 · 在 Finder 中显示导出成品 · [cc0a60d](https://github.com/BlankC6874/icon-kiln/commit/cc0a60d8f2eab31d332612b0950b99d7df5998bb)

### 工作内容

单项导出或[批量 ZIP](../Sources/IconKiln/BatchView.swift)保存成功后，点[底栏按钮](../Sources/IconKiln/IconKilnApp.swift)在 Finder 中选中成品。文件移走后提示原位置已不可用。

### 验证

在 macOS 27.3 的 650 点窗口导出 PNG，核对 Finder 实际选中该文件。移走文件后反馈位置不可用。批量重试时收起旧入口，保存后可在 Finder 选中新 ZIP。`swift test` 覆盖写入失败和编辑后过期的结果。

## 2026-12-21 · 按项目名和素材名建议保存文件名 · [e84d2de](https://github.com/BlankC6874/icon-kiln/commit/e84d2de33c2a524b401f56d867bd0da76c789c6d)

### 工作内容

[保存面板](../Sources/IconKiln/EditorSession.swift)优先采用项目名，新作品采用最底部可见图片层的名称。[命名规则](../Sources/IconKiln/ExportNames.swift)为 PNG 追加尺寸，为各类 ZIP 区分用途。文件名和保存位置可修改。

### 验证

在 macOS 27.3 打包应用中导入 `logo.png`，建议项目名为 `logo.iconkiln`。改存为 `studio.iconkiln` 后，128 px PNG 建议为 `studio-128.png`。`swift test` 覆盖五种导出格式、批量 ZIP、超长名称及路径分隔符。

## 2026-12-21 · 用普通文档模版制作项目图标 · [51fd96e](https://github.com/BlankC6874/icon-kiln/commit/51fd96e2e89d762ff2851f9b867cc0091f1045ce)

### 工作内容

在 Icon Kiln 里选择「文档」→「普通文档」，导入当前应用，以 100% 缩放导出[项目图标](https://github.com/BlankC6874/icon-kiln/blob/51fd96e2e89d762ff2851f9b867cc0091f1045ce/macos/IconKilnProject.icns)。白色折角纸上保留完整的应用图标。[打包脚本](../Scripts/PackageMacOS.sh)直接复制十档 ICNS。[制作步骤](https://github.com/BlankC6874/icon-kiln/blob/51fd96e2e89d762ff2851f9b867cc0091f1045ce/DESIGN.md#原生操作)可用于更新图稿。

### 验证

在 macOS 27.3、Apple Silicon、Xcode 27.3 上从干净源码运行 `swift test`，94 项通过。运行 `bash Scripts/PackageMacOS.sh` 后，解压应用、重开图标工程、再次导出，ICNS 与包内资源逐字节一致。独立解码后与 iconset 十档逐像素一致，1024 px 档与单独导出的 PNG 一致。

系统默认打开旧项目和新工程均成功。用独立测试文件类型首次注册同一份 ICNS，系统显示新图。本机 `.iconkiln` 仍显示早期测试图稿，缓存刷新与 macOS 14、26 实机显示待验。

### 兼容与迁移

项目格式与文件类型标识不变。使用包含新图标的应用包即可，现有项目无需重新保存。

## 2026-12-21 · 从 Finder 双击打开项目并显示窑炉文档图标 · [50bc53a](https://github.com/BlankC6874/icon-kiln/commit/50bc53a51b186b7a10a77540c83e88b3aa3c9e06)

### 工作内容

原来应用只声明了项目文件类型，Finder 无法直接交给工作台打开。现在[打包应用](../macos/Info.plist)注册为 `.iconkiln` 编辑器，双击一个项目可[启动或唤回工作台](../Sources/IconKiln/IconKilnApp.swift)。[项目读取](../Sources/IconKiln/EditorSession.swift)沿用保存、放弃和取消流程。项目使用专属的[折角纸窑炉图标](https://github.com/BlankC6874/icon-kiln/blob/50bc53a51b186b7a10a77540c83e88b3aa3c9e06/macos/project-icon.svg)。详见[打开步骤](USER_GUIDE.md#保存项目与使用图标)。

### 验证

在 macOS 27.3、Apple Silicon、Xcode 27.3 上从干净源码运行 `swift test`，94 项通过。`bash Scripts/PackageMacOS.sh` 通过签名、项目关联与两份图标各十档校验。解压后从 Finder 双击旧项目，冷启动与运行中均显示保存的图层。复验中英文、650 点窄窗口、最小化、关闭工作台后重开、保存后切换、取消、损坏文件后撤销和面板键盘焦点。透明度采样为 0、0、128、255，经典格式重开后 PNG 像素一致，ICNS 与 iconset 十档匹配。

Finder 显示窑炉图标，但本机缓存沿用了首轮测试图稿。最终 ICNS 已独立解码核对。Finder 刷新至最终图稿、macOS 14 和 26 实机及完整 VoiceOver 朗读待验。

### 兼容与迁移

项目格式不变，无需重存。使用包含此变更的应用包。若 Finder 仍选用其他程序，可在「显示简介」的「打开方式」中选择新版 Icon Kiln。

## 2026-12-18 · 更新 1.0.5 的下载与升级说明 · [432aa71](https://github.com/BlankC6874/icon-kiln/commit/432aa71d50912a7bb1d1d99677e01977582939fe)

### 工作内容

[中文说明](../README.md#安装更新与回退)和[英文说明](../README_EN.md#install-update-and-roll-back)指向 1.0.5（构建 8）的应用 ZIP、校验值与源码。说明如何从 1.0.4 检查更新，以及如何替换同构建号的测试版。

### 验证

在 macOS 27.3、Node 26.15.0 上对照[应用元数据](../macos/Info.plist)及[打包脚本](../Scripts/PackageMacOS.sh)核对版本号和文件名。`npm test` 的 14 项测试、`npm run check:readme` 与 `git diff --check` 通过。发布后需从 GitHub 下载四个附件复核。

### 兼容与迁移

沿用 v1–v4 项目格式。测试版和正式版均为构建 8，测试用户需手动下载正式包并退出旧进程后替换。

## 2026-12-18 · 统一 Icon Kiln 深色主题的琥珀黄强调色 · [f6d4f2b](https://github.com/BlankC6874/icon-kiln/commit/f6d4f2bf5590effc6a73ebf337543bbe20481310)

### 工作内容

「Icon Kiln」主题下，[窗口配色](../Sources/IconKiln/WindowAppearance.swift)在深色时统一使用 sRGB `#FFAE41`。分段选中项与「导出…」按钮沿用滑块、勾选标识和缩略图的琥珀黄。浅色主题与 macOS 原生配色保持原样。见[外观约定](DESIGN.md#原生操作)。

### 验证

macOS 27.3 arm64、Xcode 27.3 上从干净源码执行 `swift test`、`npm test`、`bash Scripts/PackageMacOS.sh`，93 项 Swift、14 项 Node 及打包校验通过。[外观断言](../Tests/IconKilnTests/AppSettingsTests.swift)覆盖跟随系统和手动模式的颜色。用解压应用的独立测试副本检查了外观页、单一尺寸与多尺寸、倍率、文件夹和应用图标分段、留白滑块和导出按钮，激活时选中项为琥珀黄底深色字。其他 macOS 版本的控件字色待实机检查。

## 2026-12-18 · 提高深色主题控件文字对比度 · [a560b7c](https://github.com/BlankC6874/icon-kiln/commit/a560b7cfe1ccaa16f73603158120ef8f8f3ce380)

### 工作内容

Icon Kiln 深色主题的普通按钮文字改用[琥珀色](../Sources/IconKiln/WindowAppearance.swift)。[导出按钮与分段选择器](../Sources/IconKiln/IconKilnApp.swift)和[多尺寸缩放选择器](../Sources/IconKiln/MultiSizePreview.swift)保留深橙色选中背景与白字。

### 验证

在 macOS 27.3 运行 `swift test --filter AppSettingsTests`，7 项通过。用深色测试副本核对设置、检查器和操作按钮。旁白开启时从缩放输入框按 Tab 到滑块，两处辅助功能值均为 120%。采听未能确认控件的实际朗读，完整语音走查待验。

## 2026-12-18 · 补全外观、粘贴和批量选择的离线帮助 · [ef600dd](https://github.com/BlankC6874/icon-kiln/commit/ef600dd3e3f6e5eb18a1506a2c42d97e6e775cfd)

### 工作内容

[中文帮助](../Sources/IconKilnCore/Resources/zh-Hans.lproj/Localizable.strings)和[英文帮助](../Sources/IconKilnCore/Resources/en.lproj/Localizable.strings)区分窗口主题与图标外观，补充图片粘贴和选材入口。[批量说明](USER_GUIDE.md#批量导出)标明「下一批」可用的时机。

### 验证

在 macOS 27.3 运行 `swift test --filter AppSettingsTests`，7 项通过。[搜索测试](../Tests/IconKilnTests/AppSettingsTests.swift)核对外观、⌘V、选择素材和 Option 返回的主题。第三方输入法待验。

## 2026-12-18 · 菜单切层前确认输入并在松手时复核吸附 · [dca52e3](https://github.com/BlankC6874/icon-kiln/commit/dca52e3b2b76122a0a7211a755e62e6b2ede4d46)

### 工作内容

[编辑菜单与拖动](../Sources/IconKiln/IconKilnApp.swift)在切层或居中前提交当前输入，忽略过期绑定。松手时再次读取 Option 状态。

### 验证

macOS 27.3 上在两层之间用菜单切换，26% 留在原层。输入 −14% 后从菜单完全居中，撤销恢复两轴。拖动结束时才按 Option，原图与文件夹均保留 2 点偏移。不同实体触控板待验。

## 2026-12-18 · 选择批量替换图层并浏览已完成项 · [90ebc97](https://github.com/BlankC6874/icon-kiln/commit/90ebc9737b07da17ada8d2aa0e292efac2b99bc6)

### 工作内容

[批量面板](../Sources/IconKiln/BatchView.swift)按行号和名称选择可见图片。每个[批量输入](../Sources/IconKilnCore/BatchExport.swift)固定图层标识。[放大预览](../Sources/IconKiln/BatchSession.swift)用左右键跳过未完成项。见[使用方法](USER_GUIDE.md#批量导出)。

### 验证

macOS 27.3 上 `swift test --filter Batch` 通过 13 项。三层同名图片中一层隐藏，改选第 2 行后，放大浏览、Esc、⌘W、保存提醒、损坏输入修复与重试通过。`node Scripts/CheckBatchExports.mjs "$run"` 确认保留两项、新增一项，并与手动替换同层的两份 256 px PNG 逐像素对照。另实测取消和重试 12 项。32 项满负载待验。

### 兼容与迁移

仍默认替换最底部可见图片，无可见图片时新增底层。更改「下一批」不影响重试，选择不写入项目。

## 2026-12-18 · 从剪贴板粘贴图片为新图层 · [3f43c81](https://github.com/BlankC6874/icon-kiln/commit/3f43c81409974179f84a8ec0c5620339160acb45)

### 工作内容

[工作台](../Sources/IconKiln/IconKilnApp.swift)仅在主动粘贴时读取图片，新增并选中一层。输入框优先处理文本。[导入](../Sources/IconKiln/EditorSession.swift)复用格式、字节、像素与项目限制，保留透明度。见[粘贴操作](USER_GUIDE.md#编辑与预览)。

### 验证

macOS 27.3 上 `swift test --filter EditorSessionTests` 通过 25 项，包括 PNG、JPEG、静态 SVG、TIFF、无效输入与过期结果。测试副本接入独立剪贴板，⌘V、撤销、重做、v1 保存重开通过，256 px 导出逐像素一致。文字、改名和数字框的粘贴目标均为 NSTextView，未向通用剪贴板写入。跨设备剪贴板待验。

### 兼容与迁移

[TIFF](../Sources/IconKilnCore/Artwork.swift) 转为 PNG 保存。沿用 v1–v4 版本选择，无需迁移。

## 2026-12-18 · 按模版素材框居中并在拖动时吸附 · [27f41a0](https://github.com/BlankC6874/icon-kiln/commit/27f41a0d5393ddaf0619d512a1e2985bf26161d3)

### 工作内容

[居中命令](../Sources/IconKiln/LayerDrag.swift)单独或同时归零两轴，保留缩放。[画布](../Sources/IconKiln/IconKilnApp.swift)从[渲染器](../Sources/IconKilnCore/Artwork.swift)取得素材框中心，按显示尺寸吸附，按住 Option 自由拖动。见[交互约定](DESIGN.md#原生操作)。

### 验证

macOS 27.3 上通过 `swift test --filter EditorSessionTests`。原图、文件夹和系统盘测试保留 120% 缩放，逐轴居中、微调、整次拖动撤销、窄窗实际像素预览及 Option 通过。独立解码 128 px PNG，移开时像素改变，吸附后与原位完全一致。物理 1× 屏待验。

## 2026-12-18 · 直接编辑五项百分比并单独重置 · [c215e71](https://github.com/BlankC6874/icon-kiln/commit/c215e71df94db78750f27d50b28b4fee8ae4074f)

### 工作内容

在[检查器](../Sources/IconKiln/IconKilnApp.swift)中点[百分比](../Sources/IconKiln/PercentageField.swift)输入整数，↑↓ 微调，回车或移开焦点确认，Esc 取消。双击只重置当前数值。原滑块和整体重置保留。见[编辑说明](USER_GUIDE.md#编辑与预览)。

### 验证

macOS 27.3 上通过 `swift test --filter EditorSessionTests`。实测 120% 缩放、−27% 和 21% 位置、72% 不透明度与 15% 留白。Tab、Esc、非法输入、400% 上限、双击、单次撤销和 650 点宽窗口通过。辅助功能值与显示一致。其他数字区域格式待验。

## 2026-12-18 · 独立选择窗口主题和明暗模式 · [102b9d8](https://github.com/BlankC6874/icon-kiln/commit/102b9d80ac86f4cd91f54308066bd64f8f0719c7)

### 工作内容

在[设置](../Sources/IconKiln/AppSettings.swift)的「外观」页选择原生或 Icon Kiln 主题，独立设置跟随系统、浅色或深色。[配色与预览](../Sources/IconKiln/WindowAppearance.swift)取自[应用图标](../macos/AppIcon.icon)，保留中性棋盘格。见[设置说明](USER_GUIDE.md#素材语言与帮助)。

### 验证

macOS 27.3 上通过 `swift test --filter AppSettingsTests`。中英文窗口检查了六种组合、650 点窄窗、批量面板和重启保留。修复从深色回到跟随系统时的背景残留并复验。系统定时切换待验。

### 兼容与迁移

默认原生并跟随系统。偏好不写入项目或历史，不改变图标外观、拷贝与导出。

## 2026-12-18 · 标明 1.0.5 构建 8 本机候选版本 · [0516358](https://github.com/BlankC6874/icon-kiln/commit/051635865271b9ee56a29ad11decbefe182c1f7d)

### 工作内容

[候选元数据](../macos/Info.plist)使用 1.0.5 构建 8。[中文说明](../README.md)和[英文说明](../README_EN.md)保留正式版 1.0.4 构建 7 下载入口。

### 验证

在 macOS 27.3 arm64、Xcode 27.3、Node 26.15.0 上，最终干净源码执行 `swift test`、`npm test`、`npm run check:readme`、`node --test Scripts/CheckChangelog.test.mjs` 和 `bash Scripts/PackageMacOS.sh`。93 项 Swift、14 项 Node、8 项日志样例、目录树、签名及资源检查通过。解压后导出旧项目，128 px Alpha 为 0、0、128、255。经典格式十档一致。macOS 14、26 实机与物理 1× 屏待验。

### 兼容与迁移

1.0.4 构建 7 与候选源码双向读写 v1–v4 项目通过，回读 256 px 图像一致。临时签名，未公证、未发布。

## 2026-12-18 · 检查更新时识别同一版本的新构建 · [1255ce4](https://github.com/BlankC6874/icon-kiln/commit/1255ce4f30c0696cc127c5597e4278a849a9e6cc)

### 工作内容

[更新检查](../Sources/IconKiln/AppSettings.swift)先比较版本号，版本相同再读取正式发布标签下的 [Info.plist](../macos/Info.plist)，核对应用标识和版本号，按数字比较构建号。发现更高构建时，「设置…」→「更新」和[工作台底栏](../Sources/IconKiln/IconKilnApp.swift)都显示目标版本、构建号和发布页入口。无法核实构建信息时可重试。见[操作说明](USER_GUIDE.md#素材语言与帮助)和[交互约定](DESIGN.md#原生操作)。

### 验证

在 macOS 27.3（arm64、Xcode 27.3）运行 `swift test`、`npm test`、`npm run check:readme`、`bash Scripts/PackageMacOS.sh` 和 `git diff --check`，84 项 Swift 测试、14 项 Node 测试和打包检查均通过。[更新测试](../Tests/IconKilnTests/AppSettingsTests.swift)覆盖跨版本优先级、构建 9 到 10、同号和旧构建、错误元数据、启动检查和断网重试。

解压后用新代码的临时副本模拟 1.0.4（构建 6），连接真实发布页。中文手动检查和英文启动检查都提示构建 7，最窄窗口的底栏及设置页均指向正确发布页。构建 7 副本显示已是最新。已检查辅助功能标签，旁白语音、物理 1× 屏及 macOS 14、26 实机待验。

### 兼容与迁移

已发布的 1.0.4 构建 6、7 仍只比较版本号。安装包含此改动的版本后才能收到同版本更新提示。启动检查仍默认关闭。后续同版重发时，正式标签与下载包的版本号及构建号须一致。

## 2026-12-18 · 将旁白修复纳入 1.0.4 构建 7 · [0990627](https://github.com/BlankC6874/icon-kiln/commit/099062705886f1ff956dafff124c57aa3f089a5c)

### 工作内容

将[应用构建号](../macos/Info.plist)从 6 提升到 7，版本号仍为 1.0.4。构建 7 包含[旁白百分比和预览修复](https://github.com/BlankC6874/icon-kiln/pull/45)。[安装说明](../README.md#安装更新与回退)补充了手动更新和核对构建号的步骤。

### 验证

在 macOS 27.3（arm64、Xcode 27.3）从干净的源码副本运行 `swift test` 和 `bash Scripts/PackageMacOS.sh`，81 项测试及打包检查通过。解压后打开 [v1 项目](../Tests/fixtures/alpha-bands-v1.iconkiln)，「设置…」→「更新」显示 1.0.4（构建 7）。辅助功能标签包含 PNG、128 px、缩放 100% 和居中 0%。应用源码与 2026-12-17 [中英文旁白走查](#2026-12-17--让旁白读准滑块百分比和图标预览--cb06b29)的提交一致。`npm test` 的 14 项测试、`npm run check:readme` 和 `git diff --check` 通过。物理 1× 屏及 macOS 14、26 实机待验。

### 兼容与迁移

[更新检查](../Sources/IconKiln/AppSettings.swift)只比较版本号。构建 6 用户需手动下载构建 7 及其新校验值。使用已拉取的 `v1.0.4` 标签时请核对提交，构建 6 对应 [`7c876f9`](https://github.com/BlankC6874/icon-kiln/commit/7c876f92b00fab76689d47480a39507407e2b1d8)。项目格式和导出设置保持不变。

## 2026-12-17 · 让旁白读准滑块百分比和图标预览 · [cb06b29](https://github.com/BlankC6874/icon-kiln/commit/cb06b29bf567b605e8b8b051a35f8efec8adfb2d)

### 工作内容

[工作台](../Sources/IconKiln/IconKilnApp.swift)的五个滑块与可见文字共用百分比读数。主预览将构图、格式和适用的尺寸或外观写入图像标签，[多尺寸预览](../Sources/IconKiln/MultiSizePreview.swift)逐张读出构图和像素尺寸。见[旁白走查步骤](DESIGN.md#工作台界面走查)和[百分比测试](../Tests/IconKilnTests/EditorSessionTests.swift)。

### 验证

2026-12-17 在 macOS 27.3 复测已发布的 1.0.4，缩放为 100% 和 120% 时旁白读成 23.1% 和 28.1%，水平居中读成 50%，主预览只读出图像名称。用 `bash Scripts/PackageMacOS.sh` 构建修复包并解压，开启系统旁白，在中英文界面用键盘走查。缩放读出 100% 和 120%，居中读出 0%，主预览读出 PNG 和 256 px，五档小图从 16 到 256 px 均可辨认。

图层显隐、复制和改名、透明裁边与恢复、撤销重做、项目重开、取消关闭及批量预览和重试通过。`node Scripts/CheckBatchExports.mjs` 确认重试保留前两项像素，新增一项。旁白开启时 `swift test` 通过 81 项。实测针对本次修复包，当时发布页仍提供 1.0.4（构建 6）。物理 1× 屏及 macOS 14、26 实机待验。

## 2026-12-17 · 无窗口时安全完成旁白批量处理 · [4d7979f](https://github.com/BlankC6874/icon-kiln/commit/4d7979f3bdc31742b1003735e9373befbadb6ab5)

### 工作内容

[批量会话](../Sources/IconKiln/BatchSession.swift)在完成任务时检查应用和焦点窗口是否存在。开启旁白但没有可接收通知的窗口时跳过播报，保留成品和状态文字。

### 验证

在 macOS 27.3 开启旁白后运行 `swift test`，无宿主应用的 [XCTest 批量测试](../Tests/IconKilnTests/BatchSessionTests.swift)曾因读取空的应用实例中断。修复后 3 项批量会话测试和完整的 81 项 Swift 测试通过。在解压的应用中听到 3 项完成 2 项的重试提示，修复输入后能听到 3 项全部完成。

## 2026-12-17 · 居中双语 README 标题与导航 · [ac549da](https://github.com/BlankC6874/icon-kiln/commit/ac549da97da99b641fc1b0112436d7bcf21768db)

### 工作内容

[中文 README](../README.md) 和[英文 README](../README_EN.md) 中的 Icon Kiln 标题、语言和变更日志导航与上方图标居中对齐。

### 验证

用 GitHub Markdown API 渲染两版页首，确认一级标题和导航均保留居中属性，文字与四个链接目标不变。逐行比对两版 README，只有第 3 和第 5 行有变化。`npm test` 的 14 项测试、`npm run check:readme` 和 `git diff --check` 均通过。

## 2026-12-17 · 核对 1.0.4 发布文件并推进验收归档 · [19eb6bb](https://github.com/BlankC6874/icon-kiln/commit/19eb6bb75162595eaf50e3b487c4ebe19765eecd)

### 工作内容

[验收目录脚本](../Scripts/NewTestRun.mjs)将后续运行归入 1.0.5。保留 1.0.4 的历史目录，应用版本仍为 1.0.4（构建 6）。

### 验证

[发布提交的 CI](https://github.com/BlankC6874/icon-kiln/actions/runs/50023808245)在 macOS 15 和 26 上通过测试和打包。标签 `v1.0.4` 当时指向 [`7c876f9`](https://github.com/BlankC6874/icon-kiln/commit/7c876f92b00fab76689d47480a39507407e2b1d8)。从 [1.0.4 发布页](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.4)重新下载四个附件，核对 SHA-256 和 arm64 应用临时签名，源码 ZIP 内 89 个文件与该提交逐字节一致。在 macOS 27.3 上验证安装、升级和回退，手动检查更新时 1.0.3 提示有 1.0.4 可用，1.0.4 显示已是最新版本。`node Scripts/NewTestRun.mjs cycle-start` 在 1.0.5 下创建新目录。`npm test`、`npm run check:readme` 和 `git diff --check` 通过。其他平台待验范围见[发布日志](https://github.com/BlankC6874/icon-kiln/blob/7c876f92b00fab76689d47480a39507407e2b1d8/CHANGELOG.md)。

## 2026-12-17 · 提高隐藏图层名称的对比度 · [ba429e4](https://github.com/BlankC6874/icon-kiln/commit/ba429e4a113b971a49afe6a6e487051facb5aba8)

### 工作内容

浅色窗口选中隐藏图层时，图层名称不易看清。[图层列表](../Sources/IconKiln/IconKilnApp.swift)现在始终使用系统正文颜色，保留带斜线的眼睛和辅助功能显隐状态。见[工作台约定](DESIGN.md#原生操作)。

### 验证

在 arm64 macOS 27.3、Xcode 27.3 上，`swift test` 80 项及 `bash Scripts/PackageMacOS.sh` 通过。用中英文解压应用在 650 点宽窗口切换显隐并撤销，选中行名称的对比度由约 3.78∶1 提高到至少 12.61∶1。独立 SwiftUI 测试窗口在深色、增强对比度和减少动态效果环境下检查了 18 张截图，36 个图层名称均达到 4.5∶1。未切换全局辅助功能设置或完整走查 VoiceOver。

## 2026-12-17 · 更新 1.0.4 下载与安装说明 · [78b2abc](https://github.com/BlankC6874/icon-kiln/commit/78b2abc64c619a45fe189a26cba516c6ff288043)

### 工作内容

[安装、更新与回退](../README.md#安装更新与回退)指向 1.0.4 的 Apple 芯片安装包，说明如何核对构建 6、保留旧项目和回退。同步[内置 Icon Composer 的使用说明](USER_GUIDE.md#分层应用图标)。

### 验证

在 arm64 macOS 27.3 上，对照[应用清单](../macos/Info.plist)和打包脚本核对版本、构建号与 ZIP 名。`npm run check:readme` 与 `git diff --check` 通过。正式下载和附件校验在发布后复核。

## 2026-12-17 · 保存前放大检查批量成品 · [a8c9856](https://github.com/BlankC6874/icon-kiln/commit/a8c9856bd2c5549bde200f302835366743eab778)

### 工作内容

[批量导出](USER_GUIDE.md#批量导出)的成功项显示成品缩略图。点按后按去重后的文件名核对大图，按 Esc 或 ⌘W 返回列表。[静态导出](../Sources/IconKilnCore/ClassicExport.swift)提供实际 PNG 或多尺寸图标中的 1024 px 档。两种分层 ZIP 在[列表和大图](../Sources/IconKiln/BatchView.swift)标明「近似预览」，无需 Apple 渲染。[批量队列](../Sources/IconKiln/BatchSession.swift)只保留最长边 96 px 的缩略图，按需读取当前批次的大图。应用图标的批量摘要也改为显示正确的模版类别。

### 验证

arm64 macOS 27.3、Xcode 27.3、Node.js 26.15.0。干净源码运行 `swift test` 80 项、`npm test` 14 项、`npm run check:readme`、`bash Scripts/PackageMacOS.sh` 通过。[五种格式测试](../Tests/IconKilnCoreTests/BatchExportTests.swift)检查成品与预览，另验缓存失败、取消、重试、换批同名、额度和保存保护。解压后用中英文面板核对缩略图、放大与关闭，修复损坏项后重试。`node Scripts/CheckBatchExports.mjs "$run"` 确认两个重名成品的像素保持不变，新增一项。另在 12 个应用图标中完成首项后取消，重试余下 11 项，12 份同源结果像素相同。未在 macOS 14 实机或完整 VoiceOver 流程中验证。

### 兼容与迁移

[预览缓存](../Sources/IconKilnCore/BatchExport.swift)位于成品目录外，不进入 ZIP。批量输入、命名、256 MiB 成品额度和未保存提醒保持不变，无需迁移。

## 2026-12-17 · 自动裁除透明空边并恢复原始范围 · [c6f3ddf](https://github.com/BlankC6874/icon-kiln/commit/c6f3ddf3e4ba235069f381bbd259d6938228b5d9)

### 工作内容

选中 PNG 或静态 SVG，点[自动裁除透明空边](USER_GUIDE.md#编辑与预览)按可见像素重新贴合，点「恢复原始范围」找回留白。[图像处理](../Sources/IconKilnCore/Artwork.swift)保留半透明边缘、内部透明孔洞和原始素材。替换已裁图层和批量输入时重新测量，应用图标保持独立的贴合规则。[分层素材](../Sources/IconKilnCore/LayeredExport.swift)保留原始输入与裁边记录。

### 验证

arm64 macOS 27.3、Xcode 27.3 上运行 `swift test`。[回归样本](../Tests/IconKilnCoreTests/IconProjectTests.swift)覆盖 Alpha 为 1 的边缘、单点、全透明、无空边、替换和应用快照。用解压应用将已裁 PNG 换成 SVG，重开项目与保存前的 PNG 逐像素相同，恢复 PNG 原范围后与初始成品相同。旧项目以 128 px 导出，`node Scripts/CheckNativePNG.mjs` 测得 Alpha 为 0、0、128、255。不同系统之间的 SVG 抗锯齿差异待验。

### 兼容与迁移

[项目](../Sources/IconKilnCore/IconProject.swift)仅在保留裁边或隐藏图层时需要 v4。显示全部图层、恢复原始范围后按其他功能选择 v1–v3。旧项目不自动裁边，无应用来源标记的旧快照按 PNG 处理。

## 2026-12-17 · 图层显隐、复制和双击重命名 · [60645ca](https://github.com/BlankC6874/icon-kiln/commit/60645ca1255c2bc6049d2199db85daf6e89bee91)

### 工作内容

在[图层列表](../Sources/IconKiln/IconKilnApp.swift)点眼睛切换显隐，按 ⌘D 复制，双击名称或按 ⇧⌘R 重命名。[撤销和重做](../Sources/IconKiln/EditorSession.swift)恢复对应选择。隐藏层仍在项目内，跳过预览、拷贝与所有导出，包括分层素材原图。批量替换最底部的可见图片层。见[操作说明](USER_GUIDE.md#编辑与预览)与[工作台约定](DESIGN.md#原生操作)。

### 验证

arm64 macOS 27.3、Xcode 27.3 上运行 `swift test`，解压应用后走查中英文、650 点窄窗、复制、改名、拖排、重置、显隐、撤销重做和重开。隐藏副本前后与重开后，256 px PNG 像素一致。经典导出十档通过 `node Scripts/CheckClassicExports.mjs`。两种分层 ZIP、六张 Apple 渲染图及编译通过 `bash Scripts/CheckLayeredExports.sh`。在 Composer 将前景填色从 Solid 改为 Automatic 并重开，编辑画布 1024 px，编译后系统图标在 1024 px 下主体为 824 px。未在 macOS 14、26 实机走查工作台。

### 兼容与迁移

[旧图层默认可见](../Sources/IconKilnCore/IconProject.swift)。隐藏层写 v4，仍保留应用图标首次备份。用 1.0.3 读写 v1、v2，用此前的 1.0.4 开发版 [`5baec16`](https://github.com/BlankC6874/icon-kiln/commit/5baec164ecbf35aacc7c1cd4f2a1afea31ad8c87) 读写 v3，新版往返后 256 px 图像一致。两个旧版本均拒绝含隐藏层或透明裁边的 v4 项目。

## 2026-12-17 · 恢复应用默认图标或首次导入的图标 · [82b9ddc](https://github.com/BlankC6874/icon-kiln/commit/82b9ddce9ee88adc592b524528a495cad326d03d)

### 工作内容

在「文件」→「恢复应用图标」中选择「恢复应用默认图标…」可移除 Finder 自定义图标，无需项目。「恢复导入时的图标…」使用[项目首次备份](../Sources/IconKilnCore/AppIconBackup.swift)的 1024 × 1024 PNG，包括导入时已有的自定义图标。替换或删光图层仍能保存并重开备份。两种操作均需[选择并确认目标应用](../Sources/IconKiln/EditorSession.swift)，[写入前复核身份和图标状态](../Sources/IconKiln/AppIconRestoration.swift)。见[使用说明](USER_GUIDE.md#保存项目与使用图标)与[界面设计](DESIGN.md#恢复应用图标)。

### 验证

arm64 macOS 27.3、Xcode 27.3 上，`swift test` 66 项、`npm test` 14 项、`npm run check:readme` 和 `bash Scripts/PackageMacOS.sh` 通过。用解压应用走查中英文、650 点窄窗、Esc 取消、回车防误写、拒绝不匹配目标及两种恢复。临时应用的导入快照恢复后，1024、256、32 px 回读均与导入时逐像素一致。恢复默认时自定义标志和资源分支均清除，系统重绘最大 RGB 差 5/255，透明度不变。测试应用的 Contents 哈希未变。旧项目 128 px PNG 的 Alpha 采样为 0、0、128、255。未向已安装应用写入，未完整走查 VoiceOver 或 macOS 14 实机。

### 兼容与迁移

含备份的[项目](../Sources/IconKilnCore/IconProject.swift)写 v3，需 1.0.4 或更新版本。1.0.3 与新版已互读 v1、v2 并核对构图，1.0.3 明确拒绝 v3。旧项目无法追溯没有记录的图标。分享项目也会分享已删除图层的备份。快照为静态图标。签名副本设置自定义图标后普通签名校验通过，严格校验因 Finder 元数据失败，恢复默认后重新通过。

## 2026-12-17 · 推送前核对已有 PR 的双语日志链接 · [7473e5a](https://github.com/BlankC6874/icon-kiln/commit/7473e5afe5ab80e2f6c7c66e1069607bd0b949ed)

### 工作内容

已有 PR 追加日志时，先推送会让检查读取缺少新链接的旧描述。[贡献约定](../AGENTS.md#changelog-条目验收)和[使用说明](../README.md#从源码构建和检查)现要求先保留原链接、补齐新链接，再推送。[日志脚本](../Scripts/CheckChangelog.mjs)用远端当前提交和本地 HEAD 分别核对候选描述，更新 PR 后读回 GitHub 上的描述复查。预检覆盖中英文锚点，原有 CI 仍按触发事件检查。

### 验证

在 arm64 macOS 27.3、Node.js 26.15.0 上运行 `npm test` 和 `npm run check:readme`，含[新增用例](../Scripts/CheckChangelog.test.mjs)的 14 项测试与两棵目录树检查均通过。用 PR #42 的三份提交和对应描述复跑八种组合。两轮中新提交搭配旧描述均在第 5 行报缺少链接，分别对应 [`41b9edf`](https://github.com/BlankC6874/icon-kiln/commit/41b9edf355a1a8147b21d20fa598b83e91f10e25) 和 [`182f4d4`](https://github.com/BlankC6874/icon-kiln/commit/182f4d45d97c2954d89a99ef5c07f8332193e945)。各轮保留原链接并补齐新链接后，前后提交均通过。预检依赖已登录的 GitHub CLI，直接运行 `git push` 会绕过本地预检。

## 2026-12-17 · 所有模版的多尺寸预览统一使用棋盘格 · [182f4d4](https://github.com/BlankC6874/icon-kiln/commit/182f4d45d97c2954d89a99ef5c07f8332193e945)

### 工作内容

文件夹、文档和存储介质的[多尺寸预览](../Sources/IconKiln/MultiSizePreview.swift)也改为固定显示棋盘格，移除浅色、深色和背景选择菜单。四类模版都保留 1×、2× 和 4× 倍率。文件夹的「换底色」、应用图标的「图标外观」和导出设置不变。同步更新应用内帮助、[使用说明](USER_GUIDE.md#编辑与预览)和[设计说明](DESIGN.md#预览和验收)。

### 验证

在 arm64 macOS 27.3、Xcode 27.3 上运行 `swift test`、`npm test` 和 `bash Scripts/PackageMacOS.sh`，55 项 Swift 测试、12 项 Node 测试和验包均通过。在解压应用中走查中英文界面、990 和 650 点宽窗口。四类模版均无预览背景菜单，1× 时五档预览均显示棋盘格。逐档核对三种倍率的尺寸，4× 时只采样窗口内可见的棋盘格。切换「换底色」和深色图标外观后，恢复原选项可还原预览。已检查辅助功能标签，未完整走查 VoiceOver。

## 2026-12-17 · 标明预览视图并统一应用图标的棋盘格背景 · [41b9edf](https://github.com/BlankC6874/icon-kiln/commit/41b9edf355a1a8147b21d20fa598b83e91f10e25)

### 工作内容

导入素材后，[预览视图](../Sources/IconKiln/IconKilnApp.swift)在左栏顶部提供「单一尺寸」和「多尺寸」。「单一尺寸」沿用原「编辑」视图的图层拖动操作。[应用图标多尺寸预览](../Sources/IconKiln/MultiSizePreview.swift)固定显示棋盘格，保留倍率选择。其他模版仍可选棋盘格、浅色或深色。切换模版时不覆盖已选的预览底色。同步更新[使用说明](USER_GUIDE.md#编辑与预览)和[设计说明](DESIGN.md#预览和验收)。

### 验证

在 arm64 macOS 27.3、Xcode 27.3 上运行 `swift test`，55 项通过。`bash Scripts/PackageMacOS.sh` 验包通过。在解压应用中打开双层项目并另行导入透明 PNG，走查中英文界面、650 点宽窗口和 1×、2×、4×。从浅色或深色切回应用图标，五档样本均与原棋盘格预览逐像素一致。切换前后导出的 1024 px PNG 逐字节相同。已核对辅助功能标签和键盘菜单操作，未完整走查 VoiceOver。

## 2026-12-17 · 统一四类模版的样式标签 · [990b5c3](https://github.com/BlankC6874/icon-kiln/commit/990b5c332d9bdebfcbf22d0972e32afed1fbf0c3)

### 工作内容

[画布](../Sources/IconKiln/IconKilnApp.swift)中，应用图标、文件夹、文档和存储介质共用「样式」标签。原有选项、分段控件和下拉菜单保持不变。[帮助](../Sources/IconKilnCore/Resources/zh-Hans.lproj/Localizable.strings)、[使用说明](../README.md#编辑与保存)和[设计说明](DESIGN.md#预览和验收)同步更新。

### 验证

在 arm64 macOS 27.3、Xcode 27.3 上运行 `swift test`，55 项通过。`bash Scripts/PackageMacOS.sh` 验包通过。解压后以简体中文和英文分别切换四类模版，在 990 × 810 和 650 × 560 点窗口中共核对 16 个界面，均显示「样式」或「Style」。分段选项与下拉菜单均能切换并切回，菜单支持方向键和回车。已核对辅助功能标签，未完整走查 VoiceOver。

## 2026-12-17 · 应用图标优先使用 Xcode 内置的 Icon Composer · [15f4278](https://github.com/BlankC6874/icon-kiln/commit/15f427895ffe4c8af68141c2e0c8abc9c76792ac)

### 工作内容

移走独立版 Icon Composer 后，即使 Xcode 自带可用版本，1.0.3 也无法生成新的 Apple 预览。[1.0.4（构建 6）](../macos/Info.plist)的[渲染入口](../Sources/IconKilnCore/AppleIconPreview.swift)先尝试当前选中的 Xcode，再检查标准位置的 Xcode 和独立版。版本探测失败、图像无效或工具超时会尝试下一个可用版本。每次尝试使用独立输出文件。

[分层验收](../Scripts/CheckLayeredExports.sh)和[外观实验](../Experiments/AppleIcon/Verify.sh)都通过[同一检查命令](../Scripts/CheckIconComposer/CheckIconComposer.swift)试渲染。更新了[使用说明](USER_GUIDE.md#分层应用图标)、[界面反馈](DESIGN.md#预览和验收)和[实验矩阵](../Experiments/AppleIcon/README.md#104-的-xcode-内置版回读)。

### 验证

在 arm64 macOS 27.3、Xcode 27.3、内置 Icon Composer 27.3 (151)、Node.js 26.15.0 上，干净构建的 `swift test` 55 项、`npm test` 12 项和 `bash Scripts/PackageMacOS.sh` 均通过。解压后走查中英文界面、键盘和窄窗口，26 与 27 样式的三种外观均完成 Apple 渲染。两份分层 ZIP、六张渲染和示例编译通过。三组实验样本的 18 张 PNG 与 2026-12-08 的 27.0 基准逐像素一致。

旧项目 128 px PNG 的 Alpha 为 0、0、128、255。独立解码核对 ICNS 和 iconset 十档边距及像素。重开、专用剪贴板和批量输出均与单项 PNG 一致。批量取消、修复重试和重名保留通过。用真实 27.3 工具模拟两版共存、仅有独立版和内置版损坏，均选中预期路径。

NSWorkspace 逐档独立读取与从大到小读取时，七档主体均与 Finder 图标一致。对同一临时应用从小到大读取时，1024 px 档最大 Alpha 为 34，1.0.2 的输出和系统 iconutil 对照文件也可复现。未确认原因。未重装独立版 27.0，未覆盖 macOS 14、26 真机、完整 VoiceOver 和 Dock 走查。

### 兼容与迁移

原有项目与导出格式无需迁移。有兼容的 Xcode 时无需单装 Icon Composer。仍支持「应用程序」中的独立版。直接运行工作台用 `swift run IconKiln`，检查本机渲染用 `swift run --quiet CheckIconComposer`。`ICTOOL` 只供验收命令指定路径。

## 2026-12-17 · 按改动范围查找开发与验收步骤 · [2b76775](https://github.com/BlankC6874/icon-kiln/commit/2b76775b9ebfd7ede38bc4119bd46149f374d9d3)

### 工作内容

[贡献者约定](../AGENTS.md#贡献者工作方式)将改动类型、复跑命令和通过条件放在同一张表中，补充了 Mac 应用图标导入和分层 ZIP 的验收入口，并区分日志工作流的自动检查与双语人工审阅。原有章节标题和首版里程碑保留。

### 验证

在 arm64 macOS 27.3、Node.js 26.15.0 上运行 `npm test`，12 项通过。`npm run check:readme` 确认两棵树覆盖全部 85 个跟踪文件，`git diff --check` 通过。用 Markdown 解析器核对 17 个原有标题，双语日志中原有的 32 处章节链接仍能定位。此次仅调整贡献者文档，未在本机复跑应用构建或图标导出。

## 2026-12-15 · 核对 1.0.3 发布文件并推进验收归档 · [ab6ffbf](https://github.com/BlankC6874/icon-kiln/commit/ab6ffbf9ba674f2f4ecdf8e0d4116fa123fbb87d)

### 工作内容

[验收目录脚本](../Scripts/NewTestRun.mjs)将后续测试归入 1.0.4。保留 1.0.3 的验收目录，应用版本仍为 1.0.3（构建 5）。

### 验证

[发布提交的 CI](https://github.com/BlankC6874/icon-kiln/actions/runs/49503669592)在 macOS 15 和 26 上通过测试和打包。标签 `v1.0.3` 指向 [`3852500`](https://github.com/BlankC6874/icon-kiln/commit/3852500df03c66f66106da039e4842df9d736ab0)。从 [1.0.3 发布页](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.3)重新下载四个附件，核对 SHA-256 和 arm64 应用临时签名。源码 ZIP 内的 85 个文件与该提交逐字节一致。在 macOS 27.3 上手动检查更新，1.0.2 提示有 1.0.3 可用，解压的 1.0.3 显示已是最新版本。运行 `node Scripts/NewTestRun.mjs cycle-start` 后新目录位于 `test-results-1.0.4` 下，旧目录保留。`npm test` 和 `npm run check:readme` 通过。

[1.0.3 归档日志](https://github.com/BlankC6874/icon-kiln/blob/v1.0.3/CHANGELOG.md)保留该版本的验收记录和待验环境。

## 2026-12-15 · 更新 1.0.3 版本号并说明如何核对升级 · [08094ab](https://github.com/BlankC6874/icon-kiln/commit/08094aba552cc679180958201e086d3709c88ee3)

### 工作内容

将[应用版本](../macos/Info.plist)设为 1.0.3（构建 5），更新[下载与安装说明](../README.md)。以前的测试包仍显示 1.0.2，替换磁盘上的应用后，已打开的窗口也会继续运行原版本。现在可在「设置… → 更新」核对正在运行的版本。

### 验证

在 Apple Silicon、macOS 27.3（26C62）、Xcode 27.2 上从干净源码运行 `swift test` 和 `bash Scripts/PackageMacOS.sh`，53 项测试与打包校验通过。解压后在更新页读到 1.0.3（构建 5）。在同一临时路径从已校验的 1.0.2 升级至 1.0.3，再回退至 1.0.2。三个阶段打开同一份 v1 色块项目，128 px PNG 逐字节相同，`node Scripts/CheckNativePNG.mjs` 读回 Alpha 为 0、0、128、255。macOS 14 和 26 实机待验。

### 兼容与迁移

升级前备份项目并按 ⌘Q 退出所有副本，再替换应用。v1/v2 项目无需迁移。仅提供 Apple Silicon 临时签名包，最低部署目标为 macOS 14，未经 Apple 公证。

## 2026-12-15 · 说清调色、图标外观和批量替换的作用范围 · [cbd5e6b](https://github.com/BlankC6874/icon-kiln/commit/cbd5e6ba24692824b316990c1196c9ab24f7d2cd)

### 工作内容

[工作台](../Sources/IconKiln/IconKilnApp.swift)用「换底色」「文件夹颜色」区分文件夹和图层调色。「移除与左上角相同的颜色」的提示说明图案内部也会受影响。「图标外观」说明拷贝和静态导出会沿用当前外观。[批量导出](../Sources/IconKiln/BatchView.swift)标出要替换的图层和图像数量。[设置](../Sources/IconKiln/AppSettings.swift)增加 128 px 预览示例和运行版本。同步更新两种语言的帮助、说明与截图。

### 验证

在 macOS 27.3 上用解压后的应用检查中英文 650 点宽的工作台、文件夹颜色、图标外观、批量导出和设置。批量 ICNS 显示 10 张图像。核对 300 个本地化键和格式占位符，两版一致。`swift test` 53 项、`npm test` 12 项、`npm run check:readme` 和打包校验通过。完整 VoiceOver 操作待验。

## 2026-12-15 · 将设置按用途分成四个选项卡 · [b4018d7](https://github.com/BlankC6874/icon-kiln/commit/b4018d7117ddb88282dd257e4575fff58519d32d)

### 工作内容

按 ⌘, 打开[设置窗口](../Sources/IconKiln/AppSettings.swift)，在「语言」「导入」「预览」「更新」之间切换。每页只显示相关选项和说明。原有语言、应用图标贴合和更新偏好继续生效。

### 验证

在 Apple Silicon、macOS 27.2.1、Xcode 27.2 下运行 `swift test` 和 `bash Scripts/PackageMacOS.sh`，53 项测试及打包校验通过。用解压的应用走查中英文四页。更改语言后切换页面再返回，「立即重启」仍可用，选回原语言后收起。手动检查更新后切换页面，返回时仍能看到检查结果。

## 2026-12-15 · 允许关闭 PNG 实际像素预览 · [8569e1d](https://github.com/BlankC6874/icon-kiln/commit/8569e1d106188ef00a590e6616814d56b7dbd4dc)

### 工作内容

[预览设置](../Sources/IconKiln/AppSettings.swift)中的「按实际像素预览 PNG」默认勾选。取消勾选后，[编辑画布](../Sources/IconKiln/IconKilnApp.swift)中用于文件夹、文档和存储介质的 PNG 预览立即随窗口缩放。本机记住选择，项目、撤销记录、导出尺寸和「多尺寸」视图保持不变。

### 验证

在 Apple Silicon、macOS 27.2.1 上运行 `swift test`，覆盖各模版、格式、尺寸和两种开关状态。在 2× 屏幕上用打包应用打开 128 px 项目。默认显示 128 个屏幕像素，关闭后在宽 910 和 650 点的窗口分别显示 814 和 554 个屏幕像素。重启后仍为关闭，重新勾选后恢复 128 个屏幕像素。1× 实屏待验。

## 2026-12-15 · 按所选像素尺寸固定三类模版的 PNG 预览 · [89f2c85](https://github.com/BlankC6874/icon-kiln/commit/89f2c854d1fe4f0d2509b8070edc866de21ed6c0)

### 工作内容

文件夹、文档和存储介质的 PNG 编辑预览过去会随窗口缩放。现在[编辑器](../Sources/IconKiln/EditorSession.swift)按所选尺寸和屏幕倍率计算显示边长，[画布](../Sources/IconKiln/IconKilnApp.swift)按实际像素居中显示。窗口放不下时可以滚动查看，拖动图层仍按完整画布换算位置。应用图标、其他格式和「多尺寸」保持原有显示方式。项目与导出文件无需迁移。

### 验证

在 Apple Silicon、macOS 27.2.1、Xcode 27.2 下运行 `swift test`，53 项通过，覆盖 1×、2× 的尺寸换算。`bash Scripts/PackageMacOS.sh` 打包校验通过。在 2× 屏幕上用解压后的应用打开三层项目，窗口宽度分别为 650 和 1120 点时，三个模版的 128 px 预览均实测为 128 × 128 个屏幕像素。另核对文件夹的其余四档、分隔线调整、1024 px 图标的滚动、图层拖动和撤销。两种窗口宽度下导出的 256 px PNG 逐字节一致。1× 实屏待验。

## 2026-12-15 · 区分工作台和批量导出的 Finder 指引 · [f46f52d](https://github.com/BlankC6874/icon-kiln/commit/f46f52d9beef21773b6a09eb0c69c3cf9111f483)

### 工作内容

[工作台和批量面板](../Sources/IconKiln/IconKilnApp.swift)与[帮助指南](../Sources/IconKiln/HelpTopic.swift)共用操作步骤。工作台从「拷贝图标」开始，批量面板保留使用已导出 PNG 和应用图标 ZIP 的说明。窄窗口可分三行显示拷贝提示。

### 验证

在 Apple Silicon、macOS 27.2.1、Xcode 27.2 下运行 `swift test` 和 `bash Scripts/PackageMacOS.sh`，52 项测试与打包校验通过。用英文版在 650 点宽的窗口按 ⇧⌘C，提示完整显示到 ⌘V。分别点开两个问号按钮，只有批量面板提示从 ZIP 提取 PNG。

## 2026-12-15 · 重置选中图层的位置与缩放 · [ce50544](https://github.com/BlankC6874/icon-kiln/commit/ce505441e2a7bd6f6be4f2c29573ab57b8587ea0)

### 工作内容

在[检查器或「编辑」菜单](../Sources/IconKiln/IconKilnApp.swift)点「重置位置与缩放」，将选中层居中并恢复到 100% 缩放。[编辑器](../Sources/IconKiln/EditorSession.swift)保留裁切、着色、透明度和其他图层，一次撤销即可恢复。

### 验证

在 Apple Silicon、macOS 27.2.1 上运行 `swift test`，图片和文字层的重置、重复操作和撤销重做测试通过。在解压的应用中将三层项目的前景从缩放 70%、位置 10% 和 −10% 重置为 100%、0、0，不透明度仍为 80%。撤销和重做各一次，数值与预期一致。

## 2026-12-15 · 拖动图层调整前后顺序 · [1dc82e9](https://github.com/BlankC6874/icon-kiln/commit/1dc82e9149de3f243425a42c3b8dd47cbf4eb75e)

### 工作内容

在[图层列表](../Sources/IconKiln/IconKilnApp.swift)将一层拖到目标行并松开，让它占据该行原来的位置。保留「上移」「下移」。[拖放](../Sources/IconKiln/LayerDrag.swift)只在应用内传递标识和版本号，[编辑器](../Sources/IconKiln/EditorSession.swift)忽略其他项目或过期操作。

### 验证

在 Apple Silicon、macOS 27.2.1 上运行 `swift test` 和 `bash Scripts/PackageMacOS.sh`，检查通过。在解压的应用里把底层照片拖到两张 SVG 前面，撤销、重做，再拖回底层。顺序与预期一致，拖动中按 Esc 保留原顺序，「上移」「下移」仍可操作。

## 2026-12-15 · 替换图片素材并保留原构图 · [2ac4ec6](https://github.com/BlankC6874/icon-kiln/commit/2ac4ec639370db77c2a75b3ac6e02b5ea84147fe)

### 工作内容

在[图片层属性或「文件」菜单](../Sources/IconKiln/IconKilnApp.swift)选择「替换素材…」。[图层](../Sources/IconKilnCore/IconProject.swift)与[批量导出](../Sources/IconKilnCore/BatchExport.swift)共用替换逻辑，保留顺序和编辑参数，按新素材更新名称及应用图标贴合范围。

### 验证

在 Apple Silicon、macOS 27.2.1 上运行 `swift test`，覆盖 16 层项目、损坏输入、过期操作和版本选择。用解压的应用取消一次替换，再将透明色块换成照片，水平位置保留 1/1024。撤销、重做并保存项目，重开后用 Pillow 解码，前后两张 128 px PNG 的 RGBA 一致。

### 兼容与迁移

沿用 v1/v2。替换最后一个贴合层后，若没有其他 v2 功能可存为 v1。明确选择「无色」时仍存为 v2。无需迁移。

## 2026-12-15 · 按实际导出尺寸检查小图标 · [04b8e2e](https://github.com/BlankC6874/icon-kiln/commit/04b8e2e1e7f19d986f3df631de8a5e862cc7a5e1)

### 工作内容

在[画布](../Sources/IconKiln/IconKilnApp.swift)切到[多尺寸预览](../Sources/IconKiln/MultiSizePreview.swift)，对照 16、32、64、128、256 px 静态成品。棋盘格、浅色和深色底以及 1×、2×、4× 倍率仅用于预览。应用图标等待当前 Apple 渲染。

### 验证

在 Apple Silicon、macOS 27.2.1 上运行 `swift test`，八种样式的五档图像均与解压的 iconset 成员逐字节一致。应用图标单元测试使用构造的渲染样本。实机另用 ictool 27.0 (129) 检查默认与深色外观。在窄窗口更改预览底色和倍率后，`node Scripts/CheckNativePNG.mjs` 核对旧版项目导出的 128 px PNG，Alpha 为 0、0、128、255。

## 2026-12-15 · 直接拷贝 1024 px 图标供 Finder 使用 · [f6e05a6](https://github.com/BlankC6874/icon-kiln/commit/f6e05a68eaa40de9c215e5a5c45711d523d4b5f1)

### 工作内容

点击[工作台](../Sources/IconKiln/IconKilnApp.swift)的「拷贝图标」或按 ⇧⌘C，按当前外观拷贝 1024 px 成品。[编辑器](../Sources/IconKiln/EditorSession.swift)保留 PNG 设置，拷贝过程中若作品或剪贴板已更新则放弃过期结果。用户在 Finder「显示简介」里选择目标并粘贴。

### 验证

在 Apple Silicon、macOS 27.2.1 上运行 `swift test`，独立剪贴板测试覆盖 64 px PNG、过期操作及缺少 Apple 渲染的情况。在解压的应用里打开旧版 128 px 透明色块项目，拷贝并粘贴到临时文件夹，回读 1024 px 图像保留透明、半透明及不透明区域。另核对应用图标的 1024 px 拷贝，主体为 824 px，四边各留 100 px。

## 2026-12-14 · 常规测试与正式包统一面向 Apple Silicon · [bdd1b13](https://github.com/BlankC6874/icon-kiln/commit/bdd1b138cb46903a1b388e7711c04b08895c2354)

### 工作内容

[macOS 工作流](../.github/workflows/macos.yml)在 macOS 15 和 26 上确认 arm64 架构，分别运行全部 Swift 测试并校验应用包。[安装指南](../README.md)和[开发约定](../AGENTS.md)同步说明支持范围。1.0.2 当时的构建环境与排障记录保留在正式版归档中。

### 验证

在 Apple Silicon、macOS 27.2.1、Xcode 27.2 下，从干净源码运行 `swift test`，43 项通过。运行 `bash Scripts/PackageMacOS.sh`，arm64 应用包、签名和随包资源均通过校验。可执行文件的最低部署目标仍为 macOS 14。`npm run check:readme` 通过两版目录树检查。

### 兼容与迁移

现有应用和项目无需迁移。macOS 26、27 两种图标样式以及从已有 Mac 应用导入图标的功能保持不变。

## 2026-12-14 · 核对 1.0.2 发布文件并推进验收归档 · [51fa130](https://github.com/BlankC6874/icon-kiln/commit/51fa130a87aee5850cf0eb52e9b859900077a45c)

### 工作内容

[验收目录脚本](../Scripts/NewTestRun.mjs)现在将后续记录放入 1.0.3 目录。应用版本仍为 1.0.2（构建 4）。

### 验证

[发布提交的 CI](https://github.com/BlankC6874/icon-kiln/actions/runs/49267977971)在 macOS 15 和 26 的托管环境通过测试和打包。重新下载 [1.0.2 正式版](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.2)的四个附件，核对摘要和签名，源码包的 83 个文件与发布提交逐字节一致。实机上 1.0.1 检查更新时提示 1.0.2 可用，解压的 1.0.2 显示已是最新版。运行 `node Scripts/NewTestRun.mjs cycle-start` 后新目录位于 1.0.3 下，旧目录保留原路径。

[1.0.2 归档日志](https://github.com/BlankC6874/icon-kiln/blob/v1.0.2/CHANGELOG.md)保留了该版本发布时的构建环境与排障记录。

## 2026-12-14 · 发布 1.0.2 的版本与升级说明 · [bd75f39](https://github.com/BlankC6874/icon-kiln/commit/bd75f3947f0936d6d14a2299c2feb10e65076b84)

### 工作内容

将[应用版本](../macos/Info.plist)推进到 1.0.2（构建 4），同步[下载与回退步骤](../README.md)、[项目格式约定](../AGENTS.md)和[编辑器反馈](DESIGN.md)。[Apple 图标实验](../Experiments/AppleIcon/README.md)记录无色背景、单色对比度和 Icon Composer 回读结果。

### 验证

在 Apple Silicon、macOS 27.2.1、Xcode 27.2 上，从干净源码运行 `swift test` 和 `bash Scripts/PackageMacOS.sh`，43 项测试通过。解压后核对版本、arm64 架构、签名、图标、双语资源及许可。运行 `npm test` 通过 12 项，`npm run check:readme` 通过。

使用正式应用标识在同一测试路径安装 1.0.1、升级到 1.0.2，再换回 1.0.1。三次从旧版透明色块和系统盘项目导出的 PNG 分别逐字节一致。128 px 色块的 Alpha 采样为 0、0、128、255。

从打包应用导入照片并添加文字，撤销、重做后保存、清除并重开，PNG 与保存前逐像素一致，ICNS 和 iconset 十个档位一致。另将应用导入为图层并手动导出三种静态格式，1024 px 档的图标主体为 824 px。16 层 4000 × 4000 图片可渲染，超出图层、像素或字节上限的输入被拒绝。

Icon Composer 改色后保存重开，三层原始素材及无色背景保留，Xcode 编译通过，Finder 与运行实例图标一致。

### 兼容与迁移

升级前备份项目。使用新特性的 v2 项目需要 1.0.2 或更新版本。正式包为 arm64，临时签名，未经 Apple 公证。最低部署目标为 macOS 14。macOS 14 和 26 实机待验。

## 2026-12-14 · 为预览补充可朗读描述并加强选中标记 · [4414533](https://github.com/BlankC6874/icon-kiln/commit/4414533d3ce4c24e8376251b92034991888ac3d7)

### 工作内容

[主预览](../Sources/IconKiln/IconKilnApp.swift)提供图像角色、模版、格式、适用的尺寸或外观信息。VoiceOver 开启时，保存状态和渲染错误可触发播报。增强对比度下为选中的[模版](../Sources/IconKiln/TemplateBrowser.swift)和图层加上轮廓。

### 验证

在 macOS 27.2.1 的 700 × 536 窗口拖入带孔图标，辅助功能树显示预览为图像，包含应用模版、ZIP 格式与默认外观。检查水平滚动条、背景选择、撤销和重做。中英文系统帮助菜单和帮助窗口均可搜索素材建议，⌘W 关闭帮助后返回编辑器。另在离屏环境对照浅色、深色和增强对比度，选中文字与背景的实色取样对比度至少 10.08∶1，增强模式的轮廓至少 13.45∶1。VoiceOver 实际语音待验。

## 2026-12-14 · 验证更新偏好和断网后的重试 · [b1d7e1d](https://github.com/BlankC6874/icon-kiln/commit/b1d7e1d830ee8d8d0a313d9d794c72df387327eb)

### 工作内容

为[更新检查](../Sources/IconKiln/AppSettings.swift)加入[离线回归测试](../Tests/IconKilnTests/AppSettingsTests.swift)，覆盖默认手动检查、启动时自动检查和正式版识别。

### 验证

在 Apple Silicon、macOS 27.2.1 上运行 `swift test --filter AppSettingsTests`，两项通过。模拟断网后重试，1.0.2 能识别 1.0.10 为新版。默认启动不发请求，开启自动检查后每次启动只查一次。预发布版、错误地址和无效响应均不会触发升级提示。

## 2026-12-14 · 快速编辑后拦截过期的导出命令 · [7d74a61](https://github.com/BlankC6874/icon-kiln/commit/7d74a619e4c1e0cd9be70db0de83737eef0ae097)

### 工作内容

[导出命令](../Sources/IconKiln/IconKilnApp.swift)记录当前画布版本。[编辑器](../Sources/IconKiln/EditorSession.swift)在打开保存面板前核对版本和预览状态，防止快捷键在快速切换尺寸或外观后导出上一张图。

### 验证

在 Apple Silicon、macOS 27.2.1 上运行 [EditorSessionTests](../Tests/IconKilnTests/EditorSessionTests.swift)。连续调整 60 次尺寸和留白，穿插 20 组撤销和重做，最终预览与直接渲染的 128 px PNG 逐字节一致。切到深色后旧 ICNS 命令失效，当前命令等 Apple 渲染完成后才可用。两种分层 ZIP 仍可导出。

## 2026-12-14 · 关闭窗口、退出和切换项目时保护未保存作品 · [18f9b5a](https://github.com/BlankC6874/icon-kiln/commit/18f9b5a32c33bf88bcf4ab179e817fd2d1f03c0c)

### 工作内容

[主窗口](../Sources/IconKiln/IconKilnApp.swift)在关闭、退出和打开另一项目时提供保存、放弃或取消。[编辑器](../Sources/IconKiln/EditorSession.swift)仅在新项目读取成功后重置撤销历史。退出前须先处理打开的批量或文字面板。

### 验证

在 Apple Silicon、macOS 27.2.1 的打包应用中检查关闭按钮、⌘W、⌘Q 和拖入另一项目。取消后原画布保留，明确放弃后可打开新项目，撤销不会回到旧项目。保存并退出后可重新打开作品。[会话测试](../Tests/IconKilnTests/EditorSessionTests.swift)另确认写入失败或目标项目不存在时原画布保留，过期的确认操作也不会覆盖新编辑。

## 2026-12-14 · 区分 Icon Composer 不兼容和渲染失败 · [63d8215](https://github.com/BlankC6874/icon-kiln/commit/63d821564bbec59eb6468ace42a79e7e6a871e83)

### 工作内容

[Apple 预览](../Sources/IconKilnCore/AppleIconPreview.swift)分别提示工具缺失或不兼容、渲染失败和超时。版本查询与渲染共用 20 秒限时。应用图标的静态导出需要有效的 Apple 渲染，两种分层 ZIP 可独立保存。

### 验证

在 Apple Silicon、macOS 27.2.1 上运行 [LayeredExportTests](../Tests/IconKilnCoreTests/LayeredExportTests.swift)，三项通过。用测试工具模拟缺失、版本异常、渲染进程报错、无效图片、超时和取消。失败后 PNG、ICNS 和 iconset 未覆盖已有文件，两种分层 ZIP 可解压并读取清单。重试成功后导出的 PNG 与预览一致。

## 2026-12-14 · 导入近方形应用图标时保留孔洞和半透明区域 · [3645680](https://github.com/BlankC6874/icon-kiln/commit/364568016bd49e0e949bab6abc36112cfdb6772c)

### 工作内容

[应用图标导入器](../Sources/IconKilnCore/Artwork.swift)结合轮廓内的透明间隙、宽高比和不透明度识别近方形素材，避免 Finder 的底板填满孔洞。标准圆角图标继续沿用 Finder 外观。

### 验证

在 Apple Silicon、macOS 27.2.1 上用[编译后的资源目录样本](../Tests/IconKilnCoreTests/IconProjectTests.swift)分别开启和关闭贴合。接近方形、带孔、窄形和半透明样本保留相同原图。44 × 44 px 孔洞中心透明度通道为 0，40% 不透明度样本为 102，宽度为 768 px 的窄图未被补成正方形。

### 兼容与迁移

已保存的项目保留导入时的快照。若旧图层带有系统底板，可重新导入原应用并替换该图层。

## 2026-12-14 · 批量导出时保护重名、取消和重试前的成品 · [dc067e3](https://github.com/BlankC6874/icon-kiln/commit/dc067e3ea7d49120983fab69074da8ec0b2ebeee)

### 工作内容

[批量命名](../Sources/IconKilnCore/BatchExport.swift)会为文件系统视为同名的 Unicode 名称追加序号。[队列](../Sources/IconKiln/BatchSession.swift)仅将完成渲染、通过额度检查且未取消的文件移入 ZIP 目录，失败或重试不会覆盖已有成品。

### 验证

在 Apple Silicon、macOS 27.2.1 上运行 `swift test --filter Batch`，七项通过。[独立检查](../Scripts/CheckBatchExports.mjs)确认同名 PNG 和 SVG 的 256 px 成品在修复第三项并重试后逐像素不变。混合 PNG、JPEG、SVG 和应用的 32 项队列在完成五项后取消，重试后 32 项全部成功，前五项逐字节不变。

八种样式共导出 52 件成品。用 iconutil、pngjs 和 sips 核对 160 对 ICNS 和 iconset 档位，透明度及统一色彩空间后的预乘颜色一致。

## 2026-12-14 · 按项目所需功能选择文件版本，避免回退时改变构图 · [50d6fb9](https://github.com/BlankC6874/icon-kiln/commit/50d6fb9911240bf2ba4ea3fc99a7fa553af92c27)

### 工作内容

[项目读写](../Sources/IconKilnCore/IconProject.swift)对依赖 DMG 样式、新盘面定位、应用图标贴合或明确选择「无色」的项目使用格式版本 2。其余项目保留格式版本 1。

### 验证

在 Apple Silicon、macOS 27.2.1 上运行[项目测试](../Tests/IconKilnCoreTests/IconProjectTests.swift)，并用 1.0.1 和新版源码交叉读取项目。旧版的普通文档、文件夹、系统盘、可移动介质和应用图标项目经新版保存后，旧版回读的 256 px 渲染结果一致。修复前旧版会改变四个样本的构图或背景。修复后旧版拒绝打开使用新功能的六个样本。

### 兼容与迁移

1.0.2 可直接打开旧项目。格式版本 2 需要 1.0.2 或更新版本。升级前请保留项目备份，回退到 1.0.1 时打开升级前的副本。

## 2026-12-14 · 文件夹着色保留系统轮廓和投影浓度 · [eb7b880](https://github.com/BlankC6874/icon-kiln/commit/eb7b880a22aff3588cd3dc17d7e3e9369f93dae3)

### 工作内容

选择「文件夹」→「着色」时，颜色叠加会让原本半透明的边缘和阴影变厚。现在[先着色再按系统原图恢复透明度](../Sources/IconKilnCore/TemplateArtwork.swift)。文件夹上的图案位置和不透明区域的着色效果保持不变。

### 验证

在 Apple Silicon、macOS 27.2.1 上独立解码静态成品。1024 px 着色文件夹与系统底图的透明度差异从 99,645 个像素降为 0。三种文件夹、两种文档和两种存储介质样式在七个尺寸下均与各自系统底图的透明度一致，放大图层并偏移后仍保持外轮廓。另核对九种旧样式，导出未受影响。

[回归测试](../Tests/IconKilnCoreTests/IconProjectTests.swift)覆盖着色文件夹的透明度和应用图标各档主体边距。`swift test` 通过 34 项，`npm test` 通过 12 项，`npm run check:readme` 和两份本地化文件的 `plutil -lint` 均通过。macOS 14 和 26 实机待验。

## 2026-12-14 · 应用图标静态导出匹配 Finder 的外边距 · [284c9f7](https://github.com/BlankC6874/icon-kiln/commit/284c9f7c2e1fc897e3a8e1b4e9a34da7c02bbee5)

### 工作内容

以前把 ictool 铺满画布的渲染图直接写入 PNG、ICNS 和 iconset，导致图标在 Finder 中比系统应用大一圈。现在[按每档像素尺寸对齐图标主体](../Sources/IconKilnCore/AppleIconPreview.swift)，1024 px 档的主体为 824 × 824 px，四边各留 100 px。预览、单项与批量导出共用相同的边距。[画布拖动](../Sources/IconKiln/IconKilnApp.swift)按可见主体换算偏移。分层 ZIP 继续保存满幅设计，方便在 Icon Composer 和 Xcode 中使用。

### 验证

在 Apple Silicon、macOS 27.2.1 的打包应用中，拖入两款应用并从格式菜单选择 ICNS、PNG 和 iconset ZIP。修复前 ICNS 的十个槽位全部满幅。修复后用 iconutil 独立解码，在 16、32、64、128、256、512、1024 px 下测得主体边长分别为 14、26、52、104、206、412、824 px，与 Finder 和计算器的图标一致。将图标应用到临时文件夹，复核 16–512 px 的实际显示范围。在 422 点画布拖动 44 × 34 点，图案在两倍屏上移动 88 × 68 像素，撤销后预览恢复。

用现有应用和多图层作品检查 26、27 两代的三种外观，核对 60 张 PNG、120 对 ICNS 与 iconset 成员以及 24 个分层 ZIP。用 Xcode 27.2 编译导出的 .icon，样例应用七档主体与 Finder 一致。macOS 14 和 26 实机待验。

### 兼容与迁移

原有项目的图层、缩放和边缘留白不变。重新导出即可获得系统外边距。若曾手动缩小图案来补偿外观，可按预览重新调整。

## 2026-12-14 · 导入资源目录中的异形应用图标时保留透明区域 · [28710be](https://github.com/BlankC6874/icon-kiln/commit/28710bed91982f47c675cf0aea8c13f128d6b838)

### 工作内容

部分 Mac 应用同时提供独立图标和命名资源。过去导入时直接取 Finder 外观，把系统添加的灰色底板一起存进图层。现在[导入器](../Sources/IconKilnCore/Artwork.swift)按命名图像的透明轮廓识别圆形等异形图标，保留图案本身的灰色、阴影和透明孔洞。标准圆角图标沿用 Finder 外观，Finder 自定义图标仍优先。新增[真实资源目录回归测试](../Tests/IconKilnCoreTests/IconProjectTests.swift)和[应用导入验收步骤](../AGENTS.md)。

### 验证

在 Apple Silicon、macOS 27.2.1 上，用打包应用拖入和从打开面板导入同一圆形图标。1024 px 原图中有 24,255 个全透明像素曾被存成不透明灰色，修复后为 0，项目图层和原图逐像素一致。贴合范围为 900 × 900，文件夹徽标露出原有蓝色。复核 12 个应用样本，包含独立 ICNS、现代圆角图标和 Finder 自定义图标。两种分层 ZIP 的前景一致。ictool 的 26、27 两代三种外观均可渲染，27 默认渲染与应用导出的 PNG 逐字节一致，actool 编译通过。

用本地验证程序遍历 8 种样式和两种贴合设置，导出 52 份成品。通过 iconutil、pngjs 和 sips 核对 160 对 ICNS 与 iconset 档位的尺寸、透明度和统一色彩空间后的预乘颜色。`swift test` 通过 32 项，`npm test` 通过 12 项，`npm run check:readme` 通过。macOS 14 和 26 实机待验。

### 兼容与迁移

旧项目保留已保存的像素。若图层已有灰底，重新导入应用并确认新图层后移除旧层。应用图标的 Apple 预览和静态导出仍可能显示系统底板，可在分层 ZIP 的前景中检查透明区域。

## 2026-12-14 · 修复窄栏中预览外观和背景标签被遮挡的问题 · [9a03cd9](https://github.com/BlankC6874/icon-kiln/commit/9a03cd9fb76881fadd3859a380196b5ec5976454)

### 工作内容

[应用图标画布](../Sources/IconKiln/IconKilnApp.swift)将悬停提示绑定到分段按钮。检查器较窄时，标签显示在上方，背景色块与选项保持同行。

### 验证

在 Apple Silicon、macOS 27.2.1 上打开中英文打包应用，分别检查 940 × 690 和 700 × 536 点窗口。将检查器收至 248 点后，标签和按钮不再重叠。点击切换两种背景和三种预览外观，悬停可见说明。再次拖入样本导出的 1024 px PNG 与调整布局前逐字节一致。

## 2026-12-14 · 新导入的 Mac 应用图标默认贴合边框 · [9b5b56c](https://github.com/BlankC6874/icon-kiln/commit/9b5b56c1a6621c45c9ed11ed6d4c1d9ee575e151)

### 工作内容

把 Mac 应用拖进「应用图标」画布，图标主体会[排除透明外边距和浅投影后等比居中](../Sources/IconKilnCore/Artwork.swift)，背景默认为「无色」。先导入再切换模版也能贴合。选「设置…」→「导入」可关闭默认勾选的[自动贴合应用图标](../Sources/IconKiln/AppSettings.swift)。打开面板和[批量导入](../Sources/IconKilnCore/BatchExport.swift)沿用同一设置。其他模版继续使用完整快照。

### 验证

在 Apple Silicon、macOS 27.2.1 上从解压的应用拖入两个 .app。1024 px 快照的主体分别为 824 和 768 px，贴合后图层均铺至 1024 px。保存重开后 PNG 逐字节一致。关闭贴合后在新画布导入、打开旧项目、切换到文件夹模版，三项 PNG 分别与改动前一致。英文版关闭开关，重启中文版仍为关闭。实测普通 PNG 和手选底色不受影响。

用 iconutil 和 pngjs 核对 ICNS 与 iconset 的十个尺寸档位。两个旧式小图档位在统一到 sRGB 后的预乘颜色和透明度一致，其余八个档位 RGBA 完全相同。运行 `node Scripts/CheckNativePNG.mjs` 核对旧项目的 128 px PNG，透明度采样为 0、0、128、255。`swift test` 通过 30 项，含半透明偏心图标、异常快照与批量替换。`npm test` 通过 12 项。macOS 14 和 26 实机待验。

### 兼容与迁移

[项目](../Sources/IconKilnCore/IconProject.swift)保留完整 PNG 和贴合范围。开关只影响后续导入。旧图层不自动裁边，想让旧图标贴合，可在开启选项后重新导入。

## 2026-12-14 · 应用图标可选择无色背景 · [76fd00e](https://github.com/BlankC6874/icon-kiln/commit/76fd00ea4c8b01c3cb30f7a95b46686f0be29ef7)

### 工作内容

在[画布](../Sources/IconKiln/IconKilnApp.swift)中将「背景」切到「无色」，或选「颜色」再点色块设置底色。选择可撤销、重做并随项目保存。无色时，[应用图标 ZIP 和分层素材 ZIP](../Sources/IconKilnCore/LayeredExport.swift)都省略自定义背景色，Apple 渲染仍可能显示系统底板。

### 验证

在 Apple Silicon、macOS 27.2.1 上切换背景并撤销、重做。检查两份 ZIP，切到无色后 `icon.json` 和 `layers.json` 均省略背景填色，切回颜色后均有渐变参数。用 Icon Composer 的 ictool 27.0 (129) 在 26、27 两代分别渲染默认、深色和单色。27 默认图与应用导出的 1024 px PNG 逐字节一致。Xcode 27.2 的 actool 成功编译导出的 `.icon`。两代渲染均在同一台 Mac 上完成。

### 兼容与迁移

旧项目保留原有底色。静态原图模版的透明背景选项仍单独保存。

## 2026-12-14 · 在帮助菜单中加入导入素材建议 · [04a7550](https://github.com/BlankC6874/icon-kiln/commit/04a7550592823bc442d3a070615f8f0b688b9ad2)

### 工作内容

打开「帮助」→「导入素材建议」，可[对照同一相机标志的三种原图效果](../Sources/IconKiln/FolderLayoutExamples.swift)，看出白底和过宽的透明空边为什么会影响徽标。[五条选材建议](../Sources/IconKiln/HelpTopic.swift)还介绍了怎样为文件夹封面、文档、盘面和应用图标挑选素材，以及如何用 64 px PNG 检查小尺寸辨识度。

### 验证

在 Apple Silicon、macOS 27.2.1 上从解压的应用分别打开中英文帮助菜单。系统帮助搜索和指南窗口搜索「透明 PNG」或「transparent PNG」均能定位到 Logo 建议。点击「阅读完整主题」恢复三张示例和五段正文。在 640 × 422 点窗口滚动至最后一段，切回首次制作主题后还能看到原有三种文件夹构图。检查辅助功能树中三个示例的名称和说明。运行 `swift test` 通过 26 项，`npm test` 通过 12 项。两份本地化文件、README 目录树和测试包签名均通过检查。macOS 14 和 26 实机待验。

## 2026-12-14 · 更新两版工作台截图中的存储介质卡片 · [0d3f3c9](https://github.com/BlankC6874/icon-kiln/commit/0d3f3c97bd8949e58cdd161d59ce571d306258a1)

### 工作内容

[中文 README](../README.md) 和[英文 README](../README_EN.md) 的工作台截图现在用系统盘展示存储介质的默认样式。

### 验证

用打包应用在两种语言下打开相同的陶碗照片项目，核对两张 2040 × 1300 截图中的四个模版、文件夹封面和默认盘面。两版目录树检查通过。

## 2026-12-14 · 在窄栏显示完整的样式名称 · [92cbe15](https://github.com/BlankC6874/icon-kiln/commit/92cbe1576d834402ef6793d637d0fb95143fc013)

### 工作内容

[检查器](../Sources/IconKiln/IconKilnApp.swift)根据当前宽度排列文档样式和介质样式。空间充足时标签和菜单同行，空间不足时将标签移到菜单上方。

### 验证

在英文版打包应用中，将检查器缩至 248 点宽。原先截断的 DMG Installer 和 Removable Media 均能完整显示。检查较宽窗口时，标签和菜单同行。复核应用图标的默认、深色和单色，三种外观均能选中。运行 `npm test` 通过 12 项，`npm run check:readme` 和两份本地化文件的 `plutil -lint` 均通过。

## 2026-12-14 · 将系统盘和可移动介质的素材上移至盘面中心 · [e9bf811](https://github.com/BlankC6874/icon-kiln/commit/e9bf81123df197483bb258e16d8de9ba3a9863f8)

### 工作内容

[存储介质的素材框](../Sources/IconKilnCore/TemplateArtwork.swift)按驱动器正面居中，扣除盘体底部的厚边。在 1024 × 1024 画布上，374 × 374 的素材框上移 47 px。修改框的位置会同时移动裁切范围，用户仍可在预览中拖动图层。

### 验证

实测两张 Finder 原图的盘面上沿距顶 73 px，底部接缝距顶 843–844 px。在打包应用中对同一张方形 SVG 分别导出两种 1024 px PNG，独立解码确认素材中心从 (512, 505) 移至 (512, 458)。将新旧素材框按这段距离对齐后，框内像素完全相同。两个框覆盖范围以外的底图像素也完全相同。保存、清除和重开后再次导出，PNG 逐字节一致。运行 `swift test` 通过 26 项，含手动偏移、裁切与留白的旧项目回归用例。

### 兼容与迁移

[项目读取逻辑](../Sources/IconKilnCore/IconProject.swift)保留旧磁盘作品的原始素材框。打开 1.0.1 保存的系统盘和可移动介质项目，导出的两份 512 px PNG 分别与旧版逐字节一致。新作品按盘面中心构图。

## 2026-12-14 · 将 DMG 安装包放入文档样式 · [3a04fee](https://github.com/BlankC6874/icon-kiln/commit/3a04fee213e7075f93853a2e6b3ff02447d8d0f4)

### 工作内容

[文档](../Sources/IconKilnCore/SystemIcon.swift)可选普通文档和 DMG 安装包。存储介质可选系统盘和可移动介质。两张卡片默认显示普通文档和系统盘。[工作台](../Sources/IconKiln/EditorSession.swift)在同一画布内分别记住每个类别的选择。批量摘要与双语帮助同步更新。

### 验证

在 Apple Silicon、macOS 27.2.1 上从解压后的应用核对空画布、导入照片、切换类别、撤销、重做和清除。用 [CheckClassicExports.mjs](../Scripts/CheckClassicExports.mjs) 复核 DMG 作品重开前后的 256 px PNG 和 ICNS、iconset 的十个槽位。批量 PNG 与单张导出逐像素一致。用 [CheckNativePNG.mjs](../Scripts/CheckNativePNG.mjs) 核对 128 px 透明度样本。macOS 14 和 26 实机待验。

### 兼容与迁移

打开此前保存的 DMG 项目，会自动选中「文档」下的「DMG 安装包」。重新导出的 256 px PNG 与原输出逐字节一致。

## 2026-12-10 · 在一行内横向浏览模版 · [07286b2](https://github.com/BlankC6874/icon-kiln/commit/07286b21be90a899b335de681784713a5a977d91)

### 工作内容

[模版栏](../Sources/IconKiln/TemplateBrowser.swift)将四张卡片放在同一行。检查器较窄时可用触控板横滑或拖动原生水平滚动条。打开项目或撤销操作使选中类别发生变化时，对应卡片会滚入可见区域。[中文 README](../README.md#编辑与保存)附有更新后的工作台截图。

### 验证

在 macOS 27.2.1、Apple Silicon 上，从解压后的应用将窗口宽度设为 650 点。实测 228 点宽的模版滚动区可横滑至两端，也能拖动滑块露出「存储介质」。系统采用自动显示时，滑块在停止滚动后淡出。以「始终显示滚动条」启动测试进程后，静止时滑块可见，可直接拖动。打开旧系统盘项目、撤销回存储介质均能露出选中的卡片。1080 点宽窗可同时看到四张卡片。介质菜单支持方向键和回车。启用系统键盘导航后的 Tab 卡片遍历待验。

## 2026-12-10 · 在存储介质中选择 DMG 安装包、系统盘和可移动介质 · [4e407a4](https://github.com/BlankC6874/icon-kiln/commit/4e407a4a9aa9fb922f06e413648544c64634e732)

### 工作内容

选「存储介质」，在「画布」的[介质样式](../Sources/IconKiln/IconKilnApp.swift)中选择底图。卡片默认显示 [Finder 对 .dmg 文件使用的图标](../Sources/IconKilnCore/SystemIcon.swift)。其余两种样式沿用原盘面。切换样式会同步更新卡片、预览和静态成品，同一画布切换类别后会记住选择。批量面板显示将应用的具体样式。[编辑与保存](../README.md#编辑与保存)

### 验证

在 macOS 27.2.1、Apple Silicon 上用 hdiutil 创建普通 DMG 文件，其 Finder 图标与模版使用的 1024 px 原图逐字节一致。从解压的应用分别核对三种空画布，导入同一张照片后得到三种构图。清除后卡片恢复默认图。将修改后的 DMG 作品存为项目，再打开后导出的 256 px PNG 像素完全一致。单项与批量 PNG 像素一致。用 [CheckClassicExports.mjs](../Scripts/CheckClassicExports.mjs) 核对 ICNS 与 iconset 的十个尺寸槽位，用 [CheckNativePNG.mjs](../Scripts/CheckNativePNG.mjs) 核对旧项目的 128 px 透明度。全部 25 项 Swift 测试通过。macOS 14 和 26 实机待验。

### 兼容与迁移

1.0.1 保存的系统盘和可移动介质项目，打开后会在「存储介质」下选中原样式。两份双图层旧项目导出的 512 px PNG 分别与 1.0.1 逐字节一致。使用「DMG 安装包」保存的项目需要支持该样式的版本打开。

## 2026-12-10 · 每项改动完成后先做本地提交 · [5ed4206](https://github.com/BlankC6874/icon-kiln/commit/5ed4206505a723fa6b8b73f335b8a57695c31d46)

### 工作内容

[本地 Git 提交约定](../AGENTS.md#本地-git-提交)要求每项独立改动完成并验证后先在本地提交，再继续下一项。同一会话的全部改动完成并通过本地验收后，再统一推送并创建 PR。

### 验证

检查本分支的提交历史，Git 规范、存储样式和横向模版栏分别有独立的本地提交。两份变更日志引用各自的实现提交。

## 2026-12-10 · 将预览外观移回画布并对齐底部渲染说明 · [f35b8c9](https://github.com/BlankC6874/icon-kiln/commit/f35b8c995c3926eb8deecf8e8238476bcd0b9566)

### 工作内容

选中「应用图标」并添加图层后，在右侧[画布](../Sources/IconKiln/IconKilnApp.swift)的「样式」与「背景」之间切换默认、深色和单色。检查器较窄时，三个选项排在完整标签的下一行。左栏底部显示 Apple 渲染状态，与文件夹的 Finder 说明对齐。设置对静态导出与分层图标的影响可在悬停提示和[使用说明](USER_GUIDE.md#分层应用图标)中查看。

### 验证

在打包应用中用同一个双图层作品切换三种外观，三次 Apple 渲染结果均有区别。实测应用图标与文件夹的底部说明处于同一高度。触发一次渲染超时，点击底部「重试」后恢复预览，方框位置与大小一致。在 248 点宽的英文检查器中，完整标题独占一行，三个选项均可点选。较宽时标签与选项同排。辅助功能树中可定位名为 Preview Appearance 的单选组及其三个选项。

## 2026-12-10 · 允许拖动工作台分隔线至窗口中线 · [f35b8c9](https://github.com/BlankC6874/icon-kiln/commit/f35b8c995c3926eb8deecf8e8238476bcd0b9566)

### 工作内容

[工作台](../Sources/IconKiln/IconKilnApp.swift)按窗口当前宽度限制原生分隔线。向左可将检查器扩到半个窗口，向右仍可给预览留出更多空间。拖动分隔线时方框跟随左栏中心，边长保持一致。

### 验证

在 macOS 27.2.1 arm64 的解压应用中，以 650、864、1080 点宽的窗口拖动分隔线越过中线。三次均停在宽度的一半，分别为 325、432、540 点。反向拖到右端后各自到达 401、615、831 点，预览与同一窗口在中线时等大。

## 2026-12-10 · 切换模版时保持预览框居中等大 · [f35b8c9](https://github.com/BlankC6874/icon-kiln/commit/f35b8c995c3926eb8deecf8e8238476bcd0b9566)

### 工作内容

[主预览](../Sources/IconKiln/IconKilnApp.swift)以整个左栏的中心定位。渲染状态、重试按钮及文件夹说明使用独立的底部空间。切换模版或外观时，方框继续使用同一块空间。两版 README 更新为当前工作台实拍图。[设计约定](DESIGN.md#原生操作)

### 验证

用同一张陶碗照片在 864 × 536 点的 1.0.1 窗口切换模版，文档、文件夹和应用图标的预览边长分别为 374、339、309 点。新包中的四种模版均为 370 点，中心与左栏中心重合。窄窗和宽窗也分别测得四种模版均为 278 和 493 点。切换默认、深色、单色后可继续拖动画布内的图层。实机为 macOS 27.2.1 arm64，macOS 14 和 26 实机待验。

## 2026-12-10 · 模版栏直接展示四种常用模版 · [f35b8c9](https://github.com/BlankC6874/icon-kiln/commit/f35b8c995c3926eb8deecf8e8238476bcd0b9566)

### 工作内容

[模版选择器](../Sources/IconKiln/TemplateBrowser.swift)显示应用图标、文件夹、文档和可移动介质。卡片随分栏宽度换行，移除原先的固定高度与独立滚动条。停止生成系统盘卡片缩略图，中英文入门帮助同步更新。

### 验证

从打包应用检查四个模版按钮与辅助功能树，窄栏仍可直接选择全部卡片。打开 1.0.1 保存的双图层系统盘项目，导出的 512 px PNG 与旧版输出逐字节一致。完整 `swift test` 通过 23 项，`npm test` 通过 12 项，两份本地化文件通过 `plutil -lint`。

### 兼容与迁移

[项目模版标识](../Sources/IconKilnCore/SystemIcon.swift)继续识别旧的 `systemDisk` 构图。这类项目可直接打开、编辑和导出，无需转换。

## 2026-12-09 · 移除经典导出器中闲置的扩展名与枚举遍历接口 · [742f544](https://github.com/BlankC6874/icon-kiln/commit/742f5448a71748bb55232fc0b39c024e8047b66a)

### 工作内容

[经典导出器](../Sources/IconKilnCore/ClassicExport.swift)移除未使用的 `suffix` 属性和 `CaseIterable` 遵循。编辑器保存面板和批量文件命名继续从[导出格式](../Sources/IconKilnCore/ExportFormat.swift)读取扩展名。

### 验证

在 macOS 27.2.1 arm64 运行 `swift test`，23 项通过。从实际打包的应用打开旧项目并导出 128 px PNG，与 1.0.1 发行验收基线逐字节一致，透明度采样为 0、0、128、255。导入照片、添加文字、撤销和重做，保存项目并重新打开。`Scripts/CheckClassicExports.mjs` 独立解码确认重开前后 256 px PNG 像素一致，ICNS 和 iconset ZIP 的十个槽位名称、尺寸和像素全部匹配。

## 2026-12-09 · 在设计说明中区分图层排序与画布内移动 · [742f544](https://github.com/BlankC6874/icon-kiln/commit/742f5448a71748bb55232fc0b39c024e8047b66a)

### 工作内容

[工作台设计说明](DESIGN.md#原生操作)明确「上移」「下移」用于调整图层前后顺序，在画布内拖动用于调整选中图层的位置。后续若引入拖动排序，应保留这两个键盘可操作的按钮。

### 验证

对照[工作台](../Sources/IconKiln/IconKilnApp.swift)的图层按钮、画布拖动手势和[图层移动逻辑](../Sources/IconKiln/EditorSession.swift)，确认按钮交换相邻图层，画布拖动更新所选图层的坐标。`git diff --check` 通过。

## 2026-12-09 · 统一 GitHub Release 标题与双语正文格式 · [9d0fa2b](https://github.com/BlankC6874/icon-kiln/commit/9d0fa2b9cf8b8555b79900ee7ad51de1ef4a8621)

### 工作内容

[发布规范](../AGENTS.md#github-release-发布规范)规定 Release 标题只含软件名称和版本号。正文以“发布说明/Release Notes”为标题，中文在前，分隔线后直接进入英文。

### 验证

用仓库的 Markdown 解析器检查示例，得到一个二级标题、中文段落、一条水平分隔线和英文段落。示例 Release 标题为 `Icon Kiln 1.0.2`。

## 2026-12-09 · 将新验收记录归入 1.0.2 · [90735a5](https://github.com/BlankC6874/icon-kiln/commit/90735a52d87dda19588693dd2ef6d87a6ce65383)

### 工作内容

1.0.1 正式发布后，[目录脚本](../Scripts/NewTestRun.mjs)为接下来的开发验收在 `test-results/test-results-1.0.2/` 下创建独立目录。1.0.1 的安装包、截图和升级回退记录仍保存在原版本目录。

### 验证

在 macOS 27.2.1 运行 `node Scripts/NewTestRun.mjs cycle-start`，新目录位于 `test-results-1.0.2`。检查 1.0.1 归档中的发行 ZIP 和公开下载副本，两者 SHA-256 一致。

## 2026-12-09 · 清除前保存画布并保留可撤销的改动 · [d8b0ce8](https://github.com/BlankC6874/icon-kiln/commit/d8b0ce8f1ce3a79d7ef5eccc9dfa808370650f8e)

### 工作内容

点「清除画布」时，若当前内容与上次打开或保存的项目不同，[工作台](../Sources/IconKiln/IconKilnApp.swift)提供「保存项目并清除…」「直接清除」和「取消」。保存成功后才清空画布与撤销历史。撤销回已保存状态时可以直接清除。导出 PNG 或其他成品仍可继续编辑当前项目。

### 验证

在 macOS 27.2.1 arm64 的解压应用中将文件夹封面改为徽标，分别取消清除和取消保存面板，图层与构图均保留。保存并清除后重开写出的项目，实际恢复徽标和原图。未修改的重开项目可直接清除。有改动时选择直接清除，画布恢复为空。[会话测试](../Tests/IconKilnTests/EditorSessionTests.swift)另覆盖写入失败、保存时又编辑，以及撤销和重做跨过保存点。

## 2026-12-09 · 批量前核对尺寸与替换图层，离开前保存新增成品 · [d8b0ce8](https://github.com/BlankC6874/icon-kiln/commit/d8b0ce8f1ce3a79d7ef5eccc9dfa808370650f8e)

### 工作内容

[批量导出](../Sources/IconKiln/BatchView.swift)列出模板与文件夹构图、PNG 尺寸或多尺寸槽位、将被每份输入替换的图像层。仅有文字时会说明输入将作为新底层。部分成功即可保存 ZIP，重试新增成功项后，关闭或换一批会再次提示保存。[保存状态](../Sources/IconKiln/BatchSession.swift)在 ZIP 写入成功后更新。

### 验证

在 macOS 27.2.1 arm64 的解压应用中选择两个有效样本与一张损坏图片，分别用 ⌘W、Esc、关闭和选择新批次触发提示。取消后保留原队列，保存部分成品后可继续换批。修好输入再重试，成功数从 2/3 变为 3/3，再次提示保存。运行 `node Scripts/CheckBatchExports.mjs` 独立解码两个 ZIP，前两张逐像素一致，新增第三张图，三张均为 256 × 256 且边角透明。[会话测试](../Tests/IconKilnTests/BatchSessionTests.swift)覆盖写入失败、重试仍失败和更新已保存 ZIP。

## 2026-12-09 · 用三层窑炉设计更新应用图标 · [d8b0ce8](https://github.com/BlankC6874/icon-kiln/commit/d8b0ce8f1ce3a79d7ef5eccc9dfa808370650f8e)

### 工作内容

[可编辑的 Icon Composer 工程](../macos/AppIcon.icon)将窑拱、炉火和釉面方砖分成三个原创矢量图层。用 macOS 27 或更新的 SDK [打包](../Scripts/PackageMacOS.sh)时编译分层资源，各版本都包含同一 Apple 渲染作品的十槽位 ICNS。[经典图标原图](../macos/app-icon.png)也用于两版 README。

### 验证

在 macOS 27.2.1 arm64、Xcode 27.2 和 Icon Composer 27.0 (129) 下打开并保存工程，分别渲染 26/27 世代的默认、深色、单色组合，检查 16、32、48 和 64 px 缩略图。解压应用由 NSWorkspace 回读后显示新的窑炉。[验包脚本](../Scripts/CheckMacOSPackage.sh)核对签名、十个 ICNS 槽位与编译资源中的三种外观。macOS 14 和 26 实机待验。

## 2026-12-09 · 以实机截图和下载指引整理 1.0.1 发布首页 · [d8b0ce8](https://github.com/BlankC6874/icon-kiln/commit/d8b0ce8f1ce3a79d7ef5eccc9dfa808370650f8e)

### 工作内容

[中文首页](../README.md)和[英文首页](../README_EN.md)提供 Apple Silicon 包与源码入口，以陶碗照片做文件夹封面的真实工作台截图说明三种构图，列出成品与项目的保存方式。安装、首次打开、更新与回退说明集中在下载入口下方，开发者可展开完整验收步骤与文件树。更新[贡献约定](../AGENTS.md)和[设计说明](DESIGN.md)，将正式应用标为 1.0.1（构建 3）。

### 验证

在 macOS 27.2.1 arm64 核对中英文工作台标签、封面截图及两份指南的步骤。完整 `swift test` 通过 23 项，`npm test` 通过 12 项，`npm run check:readme` 核对 82 个 Git 文件。用 Xcode 27.2 从隔离源码运行 `bash Scripts/PackageMacOS.sh`，解压核对版本、架构、签名、许可与图标资源。

### 兼容与迁移

1.0.1 保留已有项目格式。更新前可保存项目并保留 1.0.0 的 ZIP 与项目备份，退出后替换应用。发行包为 arm64、临时签名、未经 Apple 公证。

## 2026-12-09 · 在帮助菜单按操作搜索离线图标制作指南 · [fbf64fb](https://github.com/BlankC6874/icon-kiln/commit/fbf64fb7b3d2df73e0a4e915b41b94957cf9af3c)

### 工作内容

打开「帮助 → Icon Kiln 帮助」可阅读六个[操作主题](../Sources/IconKiln/HelpTopic.swift)。首次制作时，用[同一张风景图](../Sources/IconKiln/FolderLayoutExamples.swift)对照文件夹徽标、着色和封面，再跟随步骤导出 PNG 和保存可续作的项目。其他主题讲解图层与裁切、格式与尺寸、分层应用图标、批量制作及在 Finder 中更换图标。菜单顶部的[系统搜索](../Sources/IconKiln/HelpMenuSearch.swift)和指南侧栏都可按标题或步骤正文查找，点击结果直接显示匹配的步骤。「阅读完整主题」恢复上下文。

### 验证

在 macOS 27.2.1 arm64 的旧版解压应用中，点击帮助会提示「未找到“Icon Kiln”的帮助」。运行 `bash Scripts/PackageMacOS.sh` 后分别以中英文启动新包的解压副本，六个菜单入口都打开同一帮助窗口内的对应主题。系统帮助菜单搜索「左上角纯色」与 “top-left pixel” 均可打开去背景步骤。搜索“1024”后选择「显示所有帮助主题」，指南列出三个相关主题。首页的三张图分别呈现不同构图，辅助功能树能读到每幅图的标签与说明。用上下方向键切换左侧主题，正文随之更新。`swift test` 通过 19 项，`npm test` 通过 12 项。macOS 14 和 26 实机及 VoiceOver 语音朗读待验。

## 2026-12-09 · 关闭帮助窗口后回到当前作品 · [fbf64fb](https://github.com/BlankC6874/icon-kiln/commit/fbf64fb7b3d2df73e0a4e915b41b94957cf9af3c)

### 工作内容

[「文件」菜单](../Sources/IconKiln/IconKilnApp.swift)提供「关闭窗口」（⌘W）。在独立的帮助窗口查阅操作时，编辑器的导出、删除图层等命令置灰。关闭帮助即可回到画布。

### 验证

在 macOS 27.2.1 arm64 的解压应用中打开旧透明色块项目。分别用「文件 → 关闭窗口」和 ⌘W 关闭帮助，回到工作台后仍选中原图层，PNG 尺寸仍为 128 px。重开帮助可再次搜索。⌘W 同样可关闭设置窗口并返回原画布。

## 2026-12-09 · 按导出格式显示图标的实际像素尺寸 · [cc093b0](https://github.com/BlankC6874/icon-kiln/commit/cc093b0ed00f4634ea2c24fa6a5f8a2718015b77)

### 工作内容

所有模版的 PNG 主预览和导出都使用所选尺寸。切到 ICNS 或 iconset ZIP 时，工作台显示最大槽位的 1024 像素图像，保存面板分别建议 `icon.icns` 和 `iconset.zip`。应用图标的小尺寸 PNG 预览从当前 Apple 渲染图缩放，切换尺寸时复用母图。两种分层 ZIP 使用完整的 1024 × 1024 画布。切回 PNG 恢复上次选择的尺寸。见[工作台预览](../Sources/IconKiln/IconKilnApp.swift)和[导出尺寸规则](../Sources/IconKilnCore/ExportFormat.swift)。

### 验证

在 macOS 27.2.1 arm64 的旧版打包应用中，用同一张照片在文件夹模板先后选择 64 和 1024 像素 PNG，各切到 ICNS。两次预览的清晰度不同，导出的 ICNS 文件逐字节相同。用修复后的解压应用对文件夹和应用图标重复操作。对比画布中同一块 496 × 384 像素区域，两档 PNG 的细节不同，两次 ICNS 预览逐像素一致，且与 1024 像素 PNG 的预览一致。

对当前和旧项目可用的 16 种构图分别从 64 和 512 像素 PNG 切换格式，比较修复前后各 100 份单项导出。用 `iconutil` 和 Pillow 解码，所有 PNG 和多尺寸图像的像素逐项一致。修复后 15 种非应用构图的 ICNS 和 iconset 预览均与其 1024 像素槽位逐像素一致。两种分层 ZIP 的素材与清单一致。另核对六种当前静态构图的 36 份批量成品，各档与对应的单项导出相同。`swift test` 通过 19 项。macOS 14 和 26 实机待验。

### 兼容与迁移

现有项目会继续读取已保存的 PNG 尺寸。此前导出的 ICNS、iconset 和分层素材可继续使用。

## 2026-12-09 · 导出应用图标当前外观的 ICNS、PNG 和 iconset · [38587e2](https://github.com/BlankC6874/icon-kiln/commit/38587e2eb2e9f594c2caef3eefc7672fd0b7088e)

### 工作内容

[静态导出](../Sources/IconKilnCore/ClassicExport.swift)按当前样式和外观使用同一张 1024 像素 Apple 渲染图，ICNS 和 iconset 包含十个标准尺寸槽位。编辑器在当前渲染就绪后开放静态导出。[批量导出](../Sources/IconKilnCore/BatchExport.swift)按相同设置逐项渲染。

### 验证

在 macOS 27.2.1 arm64 的解压应用中打开旧透明样本项目，导出 macOS 27 默认、27 深色和 26 单色 ICNS。用 `iconutil -c iconset` 拆包，三份最大尺寸 PNG 的 SHA-256 分别与 ictool 27.0 (129) 从导出的 .icon 独立渲染的结果一致。深色 ICNS 与 iconset 的十个槽位尺寸和 Alpha 一致，两枚传统小尺寸图像经 sRGB 转换后的预乘通道误差小于一级。128 像素 PNG 与相应槽位逐像素一致。26 单色的单项与批量 ICNS 文件相同。macOS 14 和 26 实机待验。

## 2026-12-09 · 切换导出格式时保留当前模版 · [38587e2](https://github.com/BlankC6874/icon-kiln/commit/38587e2eb2e9f594c2caef3eefc7672fd0b7088e)

### 工作内容

[工作台](../Sources/IconKiln/IconKilnApp.swift)按当前模版列出导出格式。五种模版共用静态格式，应用图标另提供可编辑图标 ZIP 和分层素材 ZIP。

### 验证

在打包应用中逐一选中文件夹、文档、系统盘和可移动介质，来回切换 PNG 和 ICNS 后各自保持选中。重新打开已保存的应用图标项目，恢复 macOS 26、单色和 ICNS。`swift test` 通过 17 项，`npm test` 通过 12 项。

### 兼容与迁移

[项目读取](../Sources/IconKilnCore/IconProject.swift)根据旧项目的分层导出格式恢复应用图标模版。新版记录模版、格式、样式与预览外观。使用本版或更新版本重新打开新保存的应用图标项目。

## 2026-12-09 · 语言设置组内右对齐重启按钮 · [743159f](https://github.com/BlankC6874/icon-kiln/commit/743159f043949ac6f5eb7a81e2ad4c340fe4bec1)

### 工作内容

[语言设置](../Sources/IconKiln/AppSettings.swift)将语言选择、说明和按需显示的「立即重启」放在同一组。重启按钮与更新组的「立即检查」右对齐。

### 验证

在 macOS 27.2.1 的 arm64 解压应用中通过 ⌘, 打开设置，分别从中文切换到英文、从英文切换到中文。两种界面均在同一圆角组内显示三行，两枚按钮的右边缘对齐。重启进入英文后，语言组恢复为两行。

## 2026-12-09 · 在语言设置中立即重启并继续编辑项目 · [7fd065f](https://github.com/BlankC6874/icon-kiln/commit/7fd065f5f766d70a7680ce76227c47ba82f3d534)

### 工作内容

[设置窗口](../Sources/IconKiln/AppSettings.swift)在语言选择与启动时不同时显示「立即重启」。有画布内容或编辑记录时，可取消、保存并重启或放弃当前画布。选择保存后，[编辑器](../Sources/IconKiln/EditorSession.swift)用新语言重新打开保存的项目。

### 验证

在 macOS 27.2.1 arm64 解压后的应用中打开 v1 透明样本项目。选回原语言后按钮收起，关闭再打开设置仍能看到待执行的重启。取消一次后选择「保存并重启…」，中文工作台恢复图层；导出 128 × 128 PNG，独立检测的 Alpha 为 0、0、128、255。清空画布后直接重启回英文，重启按钮收起。macOS 14 和 26 实机待验。

## 2026-12-09 · 设备模版英文名称改为 External Drive · [c9e57b5](https://github.com/BlankC6874/icon-kiln/commit/c9e57b5a43c995785ab24ee32e1fef5c84006b52)

### 工作内容

橙色设备卡片的[英文名称](../Sources/IconKilnCore/Resources/en.lproj/Localizable.strings)改为 External Drive。

### 验证

在 macOS 27.2.1 的 arm64 解压应用中检查中英文模版浏览器，卡片分别显示「可移动介质」和 External Drive。

## 2026-12-09 · 简化设置窗口标题 · [c9e57b5](https://github.com/BlankC6874/icon-kiln/commit/c9e57b5a43c995785ab24ee32e1fef5c84006b52)

### 工作内容

[设置窗口](../Sources/IconKiln/AppSettings.swift)使用标题「设置」或 Settings。

### 验证

分别以简体中文和英文启动同一打包应用，按 ⌘, 核对窗口标题为「设置」和 Settings。

## 2026-12-09 · 为工作台与系统菜单增加中英文设置 · [feded1f](https://github.com/BlankC6874/icon-kiln/commit/feded1f73578d4bc07562b9522db4c5f2cc35aa1)

### 工作内容

[语言设置](../Sources/IconKiln/AppSettings.swift)位于「Icon Kiln → 设置…」（⌘,），支持跟随系统、简体中文和英文。重新打开应用后，系统菜单、文件面板、工作台、批量界面及操作提示使用所选语言。[打包脚本](../Scripts/PackageMacOS.sh)将两套译文放入应用资源。

### 验证

在 macOS 27.2.1 arm64 解压后的应用中核对中文系统菜单、应用名称菜单和设置。从设置选择 English 后重新打开，核对英文工作台、文件菜单、批量面板、应用图标导出格式，以及 ⌘, 打开的英文设置。恢复跟随系统后，中文系统菜单重新出现。原生 16 项测试和 Node 12 项测试通过。macOS 14 和 26 实机待验。

### 兼容与迁移

项目包保留原有的导出格式标识及用户图层名称。用英文界面打开仓库中的 v1 项目并导出，独立检查得到 128 × 128 PNG，四处 Alpha 采样分别为 0、0、128、255。

## 2026-12-09 · 在设置中手动或启动时检查正式更新 · [feded1f](https://github.com/BlankC6874/icon-kiln/commit/feded1f73578d4bc07562b9522db4c5f2cc35aa1)

### 工作内容

[更新设置](../Sources/IconKiln/AppSettings.swift)列出已安装版本。「立即检查」查询项目最新正式 Release，用户也可以开启启动时检查。检测到新版时，设置与编辑器提供发布页链接，由用户决定下载。

### 验证

在打包应用中点击检查，显示已安装的 1.0.0 为最新版本。使用独立的本机测试副本将安装版本设为 0.9.9，启用启动检查后，工作台和设置均显示 v1.0.0 的官方发布页链接。

### 兼容与迁移

启动时检查默认关闭。编辑与导出仍支持离线使用。

## 2026-12-09 · 在文件菜单管理图层、保存与导出 · [240ec8e](https://github.com/BlankC6874/icon-kiln/commit/240ec8ecb2f548ab4b323225c057e7fa344fcc52)

### 工作内容

[文件菜单](../Sources/IconKiln/IconKilnApp.swift)提供添加图层（⌘O）、添加文字图层（⌥⌘N）、删除所选图层（⌘⌫）、保存项目（⇧⌘S）、导出（⌘S）与批量导出（⇧⌘B）。菜单和检查器共用可撤销的删除操作。

### 验证

在 macOS 27.2.1 arm64 打包应用中核对空画布的删除、保存和单项导出均置灰。从菜单导入 PNG，用快捷键添加文字、删除并撤销，文字输入框内的 ⌘⌫ 保留画布图层。在批量面板用 ⌘O 打开选择面板。独立读取保存的项目确认包含两层，导出的 PNG 解码为 256 × 256 RGBA。macOS 14 和 26 实机待验。

## 2026-12-09 · 将图层选择与微调移入编辑菜单 · [240ec8e](https://github.com/BlankC6874/icon-kiln/commit/240ec8ecb2f548ab4b323225c057e7fa344fcc52)

### 工作内容

[编辑菜单](../Sources/IconKiln/IconKilnApp.swift)在系统剪贴板命令后列出上一层、下一层和左右微调。原有的 ⌥⌘ 方向键组合继续可用。

### 验证

在解压后的应用中从 Edit 菜单点选「向右微调」，核对四项命令均位于该菜单。用 ⌥⌘↑ 从底层图片选到上方的文字层，菜单栏中已移除独立的「图层」菜单。

## 2026-12-09 · 移除应用图标卡片的常驻渲染说明 · [c9f0973](https://github.com/BlankC6874/icon-kiln/commit/c9f0973654de8d7116dcccd7cc57970fd3e99f91)

### 工作内容

预览就绪后，[应用图标卡片](../Sources/IconKiln/IconKilnApp.swift)只显示模版名称。更新和失败仍在卡片上提示，画布下方继续显示渲染工具与样式。

### 验证

在 macOS 27.2.1 的 arm64 打包应用中导入透明 PNG，确认渲染完成后卡片只显示「应用图标」。通过「图层」菜单向右、向左各微调一次，分别导出并独立解码图层。右移后素材移动一个画布像素，左移后像素与初始图层一致。

## 2026-12-09 · 将撤销与重做移至标题前并重排右侧操作 · [5697421](https://github.com/BlankC6874/icon-kiln/commit/569742136ef7a948f47462aaa67f3fedc121d4b9)

### 工作内容

[编辑器顶栏](../Sources/IconKiln/IconKilnApp.swift)将撤销与重做药丸放在窗口控制钮与标题之间。右端依次为打开（有图层时为添加图层）、批量导出和保存项目。

### 验证

在 macOS 27.2.1 arm64 从解压的应用导入 PNG，点按药丸撤销和重做。核对 650 点宽窗口的标题位置、按钮顺序和导入按钮改名。macOS 14 和 26 实机待验。

## 2026-12-09 · 精简应用图标的渲染说明 · [5697421](https://github.com/BlankC6874/icon-kiln/commit/569742136ef7a948f47462aaa67f3fedc121d4b9)

### 工作内容

[预览画布](../Sources/IconKiln/IconKilnApp.swift)移除状态行的小图和重复的外观名称。状态行显示 Apple 渲染工具版本和 macOS 样式，外观由分段控件标明。

### 验证

从解压后的应用选择 macOS 26 样式与单色外观，核对状态行显示 ictool 27.0 (129) 与 macOS 26，单色按钮选中。应用导出的图标 ZIP 通过完整性检查。

## 2026-12-09 · 将撤销与重做合为一枚药丸 · [049b68b](https://github.com/BlankC6874/icon-kiln/commit/049b68b07a66b31f60efa76e91506663beafcd50)

### 工作内容

[工具栏](../Sources/IconKiln/IconKilnApp.swift)的两个箭头共享一块玻璃底板，仍可分别点按。

### 验证

在 macOS 27.2.1 arm64 解压后的应用中导入 PNG。左侧箭头撤销导入，右侧箭头恢复图层，截图确认两个箭头之间有分隔线、外侧共用连续底板。macOS 14 和 26 实机待验。

## 2026-12-09 · 根据画布图层切换导入按钮文字 · [049b68b](https://github.com/BlankC6874/icon-kiln/commit/049b68b07a66b31f60efa76e91506663beafcd50)

### 工作内容

[导入按钮](../Sources/IconKiln/IconKilnApp.swift)在空画布显示「打开…」，有图层时显示「添加图层…」。

### 验证

从打包应用打开透明 PNG，再撤销、重做导入并清除画布，核对按钮名称随画布状态更新。

## 2026-12-09 · 在导出底栏提供 Finder 图标使用说明 · [049b68b](https://github.com/BlankC6874/icon-kiln/commit/049b68b07a66b31f60efa76e91506663beafcd50)

### 工作内容

[编辑器](../Sources/IconKiln/IconKilnApp.swift)与[批量导出面板](../Sources/IconKiln/BatchView.swift)左下角提供问号，说明如何用导出图像替换应用、文件和文件夹的图标。

### 验证

从两个面板点开问号并核对步骤。编辑器导出的样本 PNG 独立解码为 256 × 256 RGBA。

## 2026-12-09 · 对齐五种模版的空画布预览 · [bac03c9](https://github.com/BlankC6874/icon-kiln/commit/bac03c9ba74fceaa3b3818fb13e4f44119716509)

### 工作内容

切换[空画布模版](../Sources/IconKiln/IconKilnApp.swift)时，导入按钮和拖放说明保持在同一位置。应用图标原图等比放大，以补偿系统素材的透明边距。应用图标画布有图层时才显示「预览外观」，删除最后一层后收起。

### 验证

在 macOS 27.2.1 的 Apple Silicon Mac 上，从解压后的应用逐一选择五种模版。五张同尺寸截图中的导入按钮与说明区域逐像素一致。导入透明 PNG 后出现三种外观，删除最后一层后控件消失。导出的应用图标 ZIP 通过完整性检查，独立解码的图层为 1024 × 1024 RGBA。macOS 14 和 26 实机待验。

## 2026-12-09 · 将画布控件改名为样式、背景和边缘留白 · [261c44e](https://github.com/BlankC6874/icon-kiln/commit/261c44eb87c664c82354788b8786480f6e1a0407)

### 工作内容

[画布检查器](../Sources/IconKiln/IconKilnApp.swift)使用「样式」「背景」和「边缘留白（适用所有图层）」。中英文 README 同步更新操作名称。

### 验证

从解压的 arm64 应用选择「应用图标」，核对三个标签及辅助功能名称。在 650 点宽窗口内，留白的完整括注和百分比均可见。打包校验与双语 README 结构检查通过。

## 2026-12-09 · 在留白与缩放滑块后标明作用范围 · [1dd065e](https://github.com/BlankC6874/icon-kiln/commit/1dd065e0053c5d09bbed5690e29f3da5437b5929)

### 工作内容

[检查器](../Sources/IconKiln/IconKilnApp.swift)显示「留白（适用所有图层）」与「缩放（仅适用当前选中图层）」。辅助功能标签使用同样的文字。

### 验证

在 arm64 macOS 27.2.1 的解压应用中导入 FMOD Studio.app。650 点宽的窗口完整显示括注和百分比。将留白调至 10%、选中图层缩放调至 80% 后导出应用图标 ZIP，归档检查通过，前景 PNG 为 1024 × 1024。

## 2026-12-09 · 将预览外观放到画布下方并解释导出行为 · [c93db6d](https://github.com/BlankC6874/icon-kiln/commit/c93db6d979b70992e26693b3e43e52520d22ceaa)

### 工作内容

应用图标的[预览外观选择器](../Sources/IconKiln/IconKilnApp.swift)位于主预览下方。指针移入时显示说明，指出默认与深色共用一份导出设计。辅助功能提供相同文字。

### 验证

在 arm64 macOS 27.2.1 解压包内导入 FMOD Studio.app，确认窄窗口中提示全文可见，移开后收起。在默认和深色下各导出一个 ZIP，解压后 icon.json 和前景 PNG 分别逐字节一致。独立解码的前景为 1024 × 1024，含透明通道。

## 2026-12-09 · 编辑期间保留上一张 Apple 渲染图 · [c93db6d](https://github.com/BlankC6874/icon-kiln/commit/c93db6d979b70992e26693b3e43e52520d22ceaa)

### 工作内容

[工作台](../Sources/IconKiln/IconKilnApp.swift)自动请求 Apple 渲染，画布与[模版卡片](../Sources/IconKiln/TemplateBrowser.swift)在更新期间显示上次成功的图像，提示正在更新。首次渲染等待时显示进度，失败时给出原因与重试入口。

### 验证

在同一解压包中把深色 FMOD 图标留白从 0% 调到 10%。在画布中心 528 × 528 像素范围内，更新中与编辑前逐像素相同，完成后有 179,874 个像素发生变化。独立实例限制 ictool 执行后显示预览不可用、工具要求和重试按钮，导出仍可用。16 个 Swift 测试与 12 个脚本测试通过。本次实机走查使用 macOS 27.2.1。

## 2026-12-09 · 将初次使用者能理解控件用途列入界面验收 · [c93db6d](https://github.com/BlankC6874/icon-kiln/commit/c93db6d979b70992e26693b3e43e52520d22ceaa)

### 工作内容

[开发规范](../AGENTS.md)和[工作台设计](DESIGN.md)要求控件靠近其影响的内容，并区分预览设置和导出设置。中英文 README 同步说明应用图标的操作路径。

### 验证

对照打包应用中的控件名称、位置和导出结果核对两版说明。README 结构检查和 git diff --check 通过。

## 2026-12-09 · 在置灰的裁切选项旁显示悬停说明 · [f75bc40](https://github.com/BlankC6874/icon-kiln/commit/f75bc40ac4464eaefbe463ec195ecbccdf3e1a00)

### 工作内容

[检查器](../Sources/IconKiln/IconKilnApp.swift)在整行跟踪指针，复选框本身保持禁用。指针进入时在检查器内靠近选项的位置显示原因，移出时收起文字。控件继续为辅助功能提供相同的说明。

### 验证

在 arm64 macOS 27.2.1 从解压后的应用导入 REAPER.app，在应用图标模版中确认复选框置灰。16 个 Swift 测试、12 个脚本测试和双语 README 结构检查通过。XCTest 在启用系统 UI 自动化时超时，尚待确认真实指针移入和移出时的可见效果。

## 2026-12-09 · 导入传统应用图标时保留原有透明边缘 · [d5fd4a6](https://github.com/BlankC6874/icon-kiln/commit/d5fd4a6da3bf673bc92c9362780678fb7243b810)

### 工作内容

[应用图标导入](../Sources/IconKilnCore/Artwork.swift)从所选应用声明的传统图标文件读取最大可用像素尺寸，等比绘入透明图层。REAPER 等应用由系统额外绘制的灰色底板不再进入素材。Finder 自定义图标优先，使用命名资源目录图标或缺少可读独立图标的应用沿用 Finder 外观。

### 验证

在 arm64 macOS 27.2.1 从解压的应用打开 REAPER.app，保存项目，导出文件夹 PNG 和应用图标 ZIP。独立解码后，1024 × 1024 图层的 (145, 785) 在 Finder 快照中为不透明灰色 (190, 190, 190)，在导入图层和 ZIP 前景中均为全透明。ZIP 前景与导入图层像素一致，重开项目后导出的文件夹 PNG 也与首次一致。带自定义图标的样本逐像素匹配先前的自定义图标。16 个 Swift 测试通过，包括透明边缘与半透明灰色图案的回归测试。本次实机验收使用 macOS 27.2.1。

### 兼容与迁移

旧项目保留保存时的像素。要更新已有的灰底图层，请重新导入原应用，调整新图层后移除旧图层。

## 2026-12-09 · 素材与画框宽高比相同时置灰「填满并裁切」 · [1246bf6](https://github.com/BlankC6874/icon-kiln/commit/1246bf6eed345d0b15989ce024ba75b06886ba66)

### 工作内容

[图层检查器](../Sources/IconKiln/IconKilnApp.swift)在图像与模版画框同宽高比时置灰裁切选项，并提供悬停和辅助功能说明。切换到宽高比不同的画框时恢复该图层之前的选择。[渲染器](../Sources/IconKilnCore/Artwork.swift)按素材转正后的原始宽高比计算构图，避免缩略图取整影响裁切判定。

### 验证

在 arm64 macOS 27.2.1 从解压的应用导入 REAPER.app。应用图标模版中复选框置灰，辅助功能树报告了宽高比相同的原因。换到文档模版后可勾选，往返切换后恢复勾选。打开横向色块项目并分别导出两张 128 × 128 PNG，独立解码后有 11,712 个像素不同。15 个 Swift 测试通过，覆盖带方向标记的 JPEG 和接近方形的 SVG。此次未单独捕获系统悬停浮窗。

## 2026-12-09 · 导入 Mac 应用当前的 Finder 图标 · [7e6c5ba](https://github.com/BlankC6874/icon-kiln/commit/7e6c5bae213f50701aad2edb3ee8b4e235262953)

### 工作内容

从打开面板或画布拖放选取 `.app`，[素材导入](../Sources/IconKilnCore/IconProject.swift)把 Finder 为该应用显示的图标读成一张 1024 × 1024 PNG 图层，随项目保存。[批量面板](../Sources/IconKiln/BatchSession.swift)也可选择应用。编辑后的成品仍通过原有格式和保存面板导出。

### 验证

在 arm64 macOS 27.2.1 从解压的应用通过打开面板导入带自定义图标的测试应用。独立解码项目内的 PNG，与设置的图标逐像素相同。编辑、重开并导出后，测试应用的文件内容、FinderInfo 和资源叉指纹与导入前相同。`node Scripts/CheckClassicExports.mjs <验收目录>` 确认恢复后的 PNG 与全部十个多尺寸成员一致。批量导入 Finder.app，归档中的 Finder.png 解码为 256 × 256。13 个 Swift 测试通过，含无效应用目录的拒绝用例。本次未单独手动走查跨窗口拖放。

## 2026-12-09 · 将右栏标题缩短为「模版」 · [7e6c5ba](https://github.com/BlankC6874/icon-kiln/commit/7e6c5bae213f50701aad2edb3ee8b4e235262953)

### 工作内容

[模版面板](../Sources/IconKiln/TemplateBrowser.swift)使用两字标题。两版 README 同步更新操作名称。

### 验证

在本次解压启动的应用中核对空画布与导入后的工作台，右栏均显示「模版」。

## 2026-12-09 · 在空画布展示五种 macOS 系统原图 · [b39f9c6](https://github.com/BlankC6874/icon-kiln/commit/b39f9c64ef347b5357853c25e070d8fa28b5e254)

### 工作内容

[模板浏览器](../Sources/IconKiln/TemplateBrowser.swift)从[本机系统图标](../Sources/IconKilnCore/SystemIcon.swift)展示应用图标、文件夹、文档、系统盘和可移动介质。选中后可在主画布查看原图，导入后用当前图层预览。文件夹只有一张卡，构图在徽标、着色和封面之间切换。「原图」和手绘样式移出目录。

### 验证

在 arm64 macOS 27.2.1 上运行 `swift test`，12 个测试通过。从 `bash Scripts/PackageMacOS.sh` 生成的 ZIP 解压启动，目视核对空画布的五张原图，包括银色系统盘与橙色可移动介质。导入照片，保存六种不同的 256 px 静态构图；切换应用图标的 Apple 渲染与近似预览。清除后恢复系统原图。`CheckClassicExports.mjs` 核对重开项目后的 PNG 与十个 ICNS、iconset 尺寸。`CheckNativePNG.mjs` 核对旧项目的透明度采样。macOS 14 和 26 实机待验。

### 兼容与迁移

新项目默认选中系统文件夹。已有项目保留保存时的模板与图层，可用[旧版项目样本](../Tests/fixtures/alpha-bands-v1.iconkiln)复核原图构图。

## 2026-12-09 · 在模板浏览器中比较当前作品 · [2d5b519](https://github.com/BlankC6874/icon-kiln/commit/2d5b519f564bbd7dd3c99a52b452a61c43440e1c)

### 工作内容

[模板浏览器](../Sources/IconKiln/TemplateBrowser.swift)用当前图层生成可滚动的缩略图。选择应用图标进入分层导出，选择静态模板返回经典格式。版本 1 项目可保存所选模板和导出格式。

### 验证

在 arm64 macOS 27.2.1 运行 `swift test`，11 个测试通过。用 `bash Scripts/PackageMacOS.sh` 打包，解压 ZIP 后在应用中打开满幅照片，逐张选择卡片并导出。清除再打开着色徽标项目，PNG 像素与保存前一致。打开 M2 归档项目，导出的 PNG 与历史成品像素一致。

### 兼容与迁移

原有四款模板保留各自的构图。未记录格式的旧项目打开时使用 PNG；使用新模板的项目需在新版继续编辑。

## 2026-12-09 · 比较两个世代的 Liquid Glass 应用图标 · [2d5b519](https://github.com/BlankC6874/icon-kiln/commit/2d5b519f564bbd7dd3c99a52b452a61c43440e1c)

### 工作内容

[Apple 预览](../Sources/IconKilnCore/AppleIconPreview.swift)与[分层导出](../Sources/IconKilnCore/LayeredExport.swift)共用作品生成逻辑。兼容的本机 Icon Composer 可为当前作品生成 macOS 26 和 27 的默认、深色和单色图。画布注明工具版本并显示 32 点小图。关闭或无法使用工具时显示近似构图。

### 验证

从解压的应用中查看全部六种组合，画布显示 ictool 27.0 (129)、对应世代与外观。关闭再开启 Apple 渲染，画布和模板卡同时更新标识。用后景和前景 SVG 编辑前景填色并导出两份 ZIP，运行 `bash Scripts/CheckLayeredExports.sh <验收目录>`，六张 Apple 渲染和 Xcode 编译通过。macOS 26 的 Finder 与 Dock 实机表现仍待验证。

## 2026-12-09 · 增加 Finder 文件夹及文档、设备和照片模板 · [2d5b519](https://github.com/BlankC6874/icon-kiln/commit/2d5b519f564bbd7dd3c99a52b452a61c43440e1c)

### 工作内容

[模板绘制](../Sources/IconKilnCore/TemplateArtwork.swift)使用当前系统文件夹底图，提供原色徽标、着色徽标、文件夹封面，以及外置驱动器、U 盘、SD 卡和照片堆栈。[满版文档](../Sources/IconKilnCore/Artwork.swift)保留折角并裁切画面。文件夹预览和静态导出共用同一次合成规则。

### 验证

从打包应用导出三种 Finder 文件夹、两种文档、三种存储设备及照片堆栈。独立解码得到九份不同的 256 × 256 PNG，角点均透明。在 macOS 27.2.1 的 Finder 图标视图中核对三个测试文件夹上的实际徽标和封面。`node Scripts/CheckClassicExports.mjs <验收目录>` 核实 PNG 还原结果，以及 ICNS 和 iconset 中十个尺寸的名称、透明度与像素。

## 2026-12-09 · 在 CI 检查双语 README 结构树 · [1456b4c](https://github.com/BlankC6874/icon-kiln/commit/1456b4c93bcbc136275a898e723145b2e26a96d0)

### 工作内容

[readme-tree 工作流](../.github/workflows/readme-tree.yml)在面向 main 的 PR 和 main 推送上运行。[检查脚本](../Scripts/CheckReadmeTree.mjs)将两棵树中的完整路径与 Git 索引逐项比对，核对父目录、大小写、重复项、资源说明和 `#` 的显示列。出错时标注 README 与行号。新增文件加入索引后，可在本地运行 `npm run check:readme`。

### 验证

在 macOS 27.2.1 的干净检出中运行 `npm ci`、`npm test` 和 `npm run check:readme`。12 组测试通过，两版均覆盖 60 个跟踪文件及其父目录。在临时副本中暂存一个树中遗漏的文件，改错目录大小写、移除一行说明，并将英文树一处 `#` 从第 45 列移到第 46 列。检查返回非零状态，分别报告缺失路径和出错行。

## 2026-12-08 · 对齐 README 结构树的资源说明 · [8a929d7](https://github.com/BlankC6874/icon-kiln/commit/8a929d77e3fffc27e43deb60a8cc2258ba318a98)

### 工作内容

[中文结构树](README.md#仓库结构)和[英文结构树](README_EN.md#repository-structure)的资源说明统一右移，各层级的 `#` 在同一列起始。[维护约定](../AGENTS.md#文档随行为更新)说明新增路径时如何保持对齐。

### 验证

逐行比对两版各 76 行的路径和说明文字。所有 `#` 均在第 45 列，与最长路径行相隔 6 个空格。`git diff --check` 通过。

## 2026-12-08 · 在变更标题末尾标注实现提交 · [1880a18](https://github.com/BlankC6874/icon-kiln/commit/1880a18668c960949da5c469b7703d82f7b6e261)

### 工作内容

中英文日志的每个改动标题末尾以「 · 」分隔提交 ID。按 Git 历史为原有 21 对条目补齐 ID，同一改动的翻译引用相同提交。[标题规范](../AGENTS.md#changelog-条目验收)说明如何在实现提交后登记；[PR 检查](../Scripts/CheckChangelog.mjs)核对两版标题的日期、ID 和提交是否可从功能分支追溯。

### 验证

按 Git 历史逐项核对原有 21 个标题和对应改动。`npm test` 六组样例通过，覆盖历史标题补录、两种语言的日期或 ID 不一致、遗漏 ID 和无法追溯的提交。

### 兼容与迁移

标题新增后缀后，PR 描述和指向当前日志的章节书签应使用带提交 ID 的新锚点。链接到旧提交的历史条目仍使用该提交中的标题。

## 2026-12-08 · 在 README 结构树逐项说明仓库资源 · [90c942b](https://github.com/BlankC6874/icon-kiln/commit/90c942be211a2d54a6fff9f2aed4fb1fa9f84f60)

### 工作内容

[中文结构树](README.md#仓库结构)和[英文结构树](README_EN.md#repository-structure)按实际层级列出源码、工具、样本、测试、工程清单和文档，每行说明该资源的用途。[文档维护规范](../AGENTS.md#文档随行为更新)要求路径或职责变更时同步更新两棵树。

### 验证

分别从两份 README 的树形缩进还原完整路径，与 `git ls-files` 和所有父目录逐项比对。每棵树均覆盖 57 个文件、18 个子目录及仓库根目录，每行都有资源说明。

## 2026-12-08 · 简化 AppleIcon 示例工程目录 · [98b6061](https://github.com/BlankC6874/icon-kiln/commit/98b606162eae7e978a88dbf8f67ac66040de1cf0)

### 工作内容

[示例源码](../Experiments/AppleIcon/IconProbe/IconProbe.swift)和 [Xcode 工程](../Experiments/AppleIcon/IconProbe.xcodeproj)直接并列放在 AppleIcon 下。[生成器](../Experiments/AppleIcon/Generate.ts)和[分层导出检查](../Scripts/CheckLayeredExports.sh)分别复制这两项，组成可独立编译的工程。样本、参照目录和实验脚本的名称见[复跑说明](../Experiments/AppleIcon/README.md#复跑)。

### 验证

Apple Silicon、macOS 27.2.1、Xcode 27.2。运行 `node Experiments/AppleIcon/Generate.ts`，再用 `bash Experiments/AppleIcon/Verify.sh "$run"` 验证输出目录。三个样本各自编译成功，18 张参照图通过独立解码。分层导出检查另验证了六张渲染图并编译示例。干净源码通过 10 项 Swift 测试和 4 项 npm 测试，打包应用通过签名检查，解压后正常启动。

### 兼容与迁移

本地命令和书签中移除工程路径的 `probe/` 前缀，并使用 `Reference/`、`Samples/`、`CheckRenders.mjs`、`Generate.ts` 和 `Verify.sh`。原有验收目录可直接传给新的验证脚本。

## 2026-12-08 · 实验目录改为 Experiments/AppleIcon · [1cb0f2f](https://github.com/BlankC6874/icon-kiln/commit/1cb0f2f6bbe4f6624406c25e620fabc491d84ad5)

### 工作内容

[Apple 图标实验](../Experiments/AppleIcon/README.md)迁至 `Experiments/AppleIcon/`。[命名规范](../AGENTS.md#文件与目录命名)将 PascalCase 约定限定在这两级目录。打包脚本、分层导出检查、原生测试和素材说明均指向新位置。

### 验证

在 Apple Silicon、macOS 27.2.1 上核对 Git 中 16 个文件在实验目录内的相对路径。按实验说明运行生成器和验证脚本，三套示例工程均编译成功，18 张 PNG 通过独立解码。分层导出检查也通过六张渲染图与示例编译。干净源码通过 10 项 Swift 测试和 4 项 npm 测试，打包验签后从解压目录启动了应用。

### 兼容与迁移

本地命令或书签中的 `experiments/apple-icon/` 前缀改为 `Experiments/AppleIcon/` 即可。例如生成命令为 `node Experiments/AppleIcon/generate.ts`。

## 2026-12-08 · Scripts 目录与文件采用 PascalCase · [1d7c516](https://github.com/BlankC6874/icon-kiln/commit/1d7c5162485c14a9936280659bc43c0558694e60)

### 工作内容

[脚本目录](../Scripts/)及其文件名主体统一使用 PascalCase，保留扩展名和 `.test.mjs` 测试后缀。[命名规范](../AGENTS.md#文件与目录命名)记录了这条规则。npm、GitHub Actions、Apple 图标实验和[构建说明](../README.md#从源码构建和检查)均使用新路径。

### 验证

在 Apple Silicon、macOS 27.2.1 上从 Git 索引导出干净源码，逐字核对九个脚本的路径。运行 `npm test` 和 `swift test`，分别通过 4 项和 10 项测试。`bash Scripts/PackageMacOS.sh` 成功打包、验签，解压后启动应用。用新路径复核历史留样，透明 PNG、经典格式和批量检查通过，分层图标完成六张 Apple 渲染和 Xcode 编译。实验生成器也在版本目录中生成了三份样本包。

### 兼容与迁移

自行维护的命令、书签或自动化需要更新目录名与文件名，例如将 `bash scripts/package-macos.sh` 改为 `bash Scripts/PackageMacOS.sh`。历史验收记录中的命令保留当时的拼写。

## 2026-12-08 · 顶栏玻璃按钮显示操作名称 · [f7ae30e](https://github.com/BlankC6874/icon-kiln/commit/f7ae30e37e522ccd7b33eacb02a82459469dd7bb)

### 工作内容

[工作台顶栏](../Sources/IconKiln/IconKilnApp.swift)的五个按钮各自显示图标和下方文字。[打包脚本](../Scripts/PackageMacOS.sh)将构建 SDK 版本写入可执行文件，让支持 Liquid Glass 的系统绘制玻璃按钮。最低部署目标为 macOS 14。

### 验证

Apple Silicon、macOS 27.2.1、Xcode 27.2。干净源码运行 `swift test` 通过 10 项测试，运行 `bash scripts/package-macos.sh` 后从 ZIP 解压启动。`vtool -show-build` 读得 SDK 27.2、最低系统 14.0。在 650 点宽窗口看见五个按钮及下方文字。点击「打开…」导入透明色块，撤销后画布为空，重做恢复图层。「批量导出…」打开队列，「保存项目…」写出项目。应用导出的 PNG 经[独立解码](../Scripts/CheckNativePNG.mjs)核对为 128 × 128，Alpha 采样为 0、0、128、255。macOS 14 和 26 实机待验。

## 2026-12-08 · 本地验收结果按发布版本归档 · [f7ae30e](https://github.com/BlankC6874/icon-kiln/commit/f7ae30e37e522ccd7b33eacb02a82459469dd7bb)

### 工作内容

[验收目录脚本](../Scripts/NewTestRun.mjs)在同一目标版本下为每次运行创建独立目录。[Apple 图标实验](../Experiments/AppleIcon/README.md#复跑)使用相同入口。[归档约定](../AGENTS.md#本地验收归档)说明正式发布后何时推进目录版本。

### 验证

本机 10 个历史运行目录移入 `test-results/test-results-1.0.0/`，逐项核对目录移动前后的文件系统标识一致。运行 `node scripts/new-test-run.mjs toolbar` 和 `node experiments/apple-icon/generate.ts`，两次结果均进入 `test-results-1.0.1/`。核对三个样本的 ZIP 可完整读取，且包内清单与解压后的清单一致。

### 兼容与迁移

查找旧验收记录时，在原运行目录名前加 `test-results/test-results-1.0.0/`。重跑旧命令时相应替换输入路径。

## 2026-12-08 · 准备首个 Apple Silicon 正式安装包 · [afe7871](https://github.com/BlankC6874/icon-kiln/commit/afe78714a2d64f7d85f9a74b25e44d2bae7c6df0)

### 工作内容

[打包脚本](../Scripts/PackageMacOS.sh)生成 1.0.0 的 arm64 ZIP 和 SHA-256 文件。应用随附 [GPL-3.0-only](../LICENSE) 与[素材归属](../NOTICE.md)。[安装说明](../README.md#安装更新与回退)覆盖来源核对、未公证提示、升级和回退。

### 验证

macOS 27.2.1、Xcode 27.2、Apple Silicon。干净源码通过 10 项 Swift 测试和 4 项日志测试。独立解压核对架构、版本、签名、资源和许可证。在隔离安装位置实测 1.0.0 首装、回退到 0.3.0 测试版、再升级到 1.0.0，分别从应用打开同一 M2 项目并导出，三个 PNG 与历史留样逐字节一致。签名为 ad hoc，Gatekeeper 的 spctl 评估为 rejected。macOS 14 和 26 实机及其他机器上的首次放行待验。

## 2026-12-08 · 批量导出与单项重试 · [001c494](https://github.com/BlankC6874/icon-kiln/commit/001c4940ed9f36f75391525e9093c7175c2165d5)

### 工作内容

[批量窗口](../Sources/IconKiln/BatchView.swift)将同一画布用于多张素材，按项显示结果，支持取消、重试与保存成功项。[操作与复核](USER_GUIDE.md#批量导出)包括限额、重名处理和键盘操作。

### 验证

Apple Silicon、macOS 27.2.1 的解压应用中，两个同名素材与一个坏文件得到 2/3 成功。原地修复重试后 3/3 完成，[独立解码](../Scripts/CheckBatchExports.mjs)验证三张 256 px PNG 与前两项的像素稳定性。取消 19 项 ICNS 时保留 4 项成功。窄窗口中用快捷键选层、微调并保存，重开项目恢复图层。实际开启旁白走查结果列表并恢复原设置；已核对辅助功能树中的文件、错误和动作，未录制或核对语音内容。10 项原生测试通过。

## 2026-12-08 · 导出可编辑分层应用图标 · [df1c14a](https://github.com/BlankC6874/icon-kiln/commit/df1c14a7ebd13f39234a7a20ae7d565d8753d34b)

### 工作内容

[原生编辑器](../Sources/IconKiln/IconKilnApp.swift)支持独立图层与背景填色、可编辑图标包和附原图的分层素材包。[使用与验收](USER_GUIDE.md#分层应用图标)列出复跑步骤。

### 验证

Apple Silicon、macOS 27.2.1、Xcode 27.2。从解压应用导入两张 SVG、为前景着色并保存两份 ZIP。独立检查顺序、素材、原图和 26/27 的 Default、Dark、Mono 渲染。Composer 将前景从 Solid 改为 Automatic，保存重开后编译通过；27 Default 交叠点 RGB 从 (61,135,241) 变为 (218,149,104)，后层采样保持 (66,122,121)。8 项 Swift 测试通过。

### 兼容与迁移

已从窗口打开 M2 v1 项目，导出的 PNG 与 M2 留样逐字节相同。128 px 透明度基线为 0、0、128、255。macOS 26 实机待验。

## 2026-12-08 · 增加原生工作台界面走查清单 · [4b17c4b](https://github.com/BlankC6874/icon-kiln/commit/4b17c4b71c450caf74d3d6b29b26dd514ad5ef1c)

### 工作内容

- [工作台界面走查](DESIGN.md#工作台界面走查)给出了检查导出反馈、键盘焦点、深浅色对比度和窄窗口布局的方法，供后续界面改动按需复核。

### 验证

- 在本地检出中核对两版日志的章节链接和设计清单的上游出处，并运行 `git diff --check`。本次仅更新设计文档，应用交互留到对应界面改动时走查。

## 2026-12-08 · 在原生工作台编辑图层并导出经典图标 · [81d3734](https://github.com/BlankC6874/icon-kiln/commit/81d373470806c3e86406e7b2a85e24f0a0796238)

### 工作内容

- [M2 工作台](../Sources/IconKiln/IconKilnApp.swift)支持导入 PNG、JPEG、静态 SVG，使用原图、底板、文件夹和文档模板，编辑图像与文字图层并撤销或重做。[便携项目](../Sources/IconKilnCore/IconProject.swift)在单个 v1 文件中保存原始素材和参数。
- [经典格式导出](../Sources/IconKilnCore/ClassicExport.swift)使用同一构图生成 PNG、十个标准 iconset 成员和 ICNS。16、32 像素的普通倍率 ICNS 使用独立透明掩码，以保留半透明边缘。[操作与复跑步骤](../README.md#从源码构建和检查)包含 Finder 手动使用方法和文件限制。

### 验证

- Apple Silicon，macOS 27.2.1。从干净源码运行 `swift test`（7 项通过）和 `bash scripts/package-macos.sh`，在签名校验通过的解压应用中导入 JPEG，选择文件夹模板、添加文字、撤销、重做并导出。保存项目、清除后重开，模板与图层均恢复。
- 运行 [经典格式独立检查](../Scripts/CheckClassicExports.mjs)，编辑前后的 PNG 像素发生变化，重开项目的 256 × 256 PNG 与保存前 RGBA 完全相同；用 iconutil 反解 ICNS、unzip 读取 ZIP、pngjs 解码，两套十张图的文件名、尺寸和像素逐一匹配。通过窗口导入静态 SVG 并导出；透明 PNG 的 128 × 128 基线 Alpha 为 0、0、128、255。`npm test` 通过 4 项。

### 兼容与迁移

- 旧 PNG 可在「原图」模板直接打开和导出。⌘S 继续导出成品，⇧⌘S 保存可编辑项目。测试包仅保存在本机，最低目标 macOS 14 实机仍待验。

## 2026-12-08 · 固定中英文变更日志文件名 · [c109f85](https://github.com/BlankC6874/icon-kiln/commit/c109f858722146141de1ba8f46814bbb3756048c)

### 工作内容

- 在[命名约定](../AGENTS.md#文件与目录命名)中固定使用 `CHANGELOG.md` 和 `CHANGELOG_en.md`，更新两版 README、语言切换链接和 [PR 检查脚本](../Scripts/CheckChangelog.mjs)。

### 验证

- 核对 Git 中的文件名与文档相对链接的大小写。`npm test` 通过，覆盖了 PR 链接误用旧文件名的情况。

## 2026-12-08 · 统一原生工程路径与本机测试包名称 · [1ea7f40](https://github.com/BlankC6874/icon-kiln/commit/1ea7f40691d904407d2a59bbc78b2a6ef44f8a0b)

### 工作内容

- [测试目录](../Tests)采用 SwiftPM 默认布局，打包资源放入 [macos](../macos)，[M1 示例源码](../Experiments/AppleIcon/IconProbe/IconProbe.swift)与 Xcode target 同名。[命名规范](../AGENTS.md#文件与目录命名)按用途为目录、源码、资源、文档和产物指定写法。
- [打包脚本](../Scripts/PackageMacOS.sh)生成小写 ZIP 名；现有本机测试包仅改名，两次原生验收的文件分别归入 `test-results/native-001/` 和 `test-results/native-002/`。

### 验证

- 在 Apple Silicon Mac 上从干净源码运行 `swift test`（2 项通过）与 `bash scripts/package-macos.sh`，解压新 ZIP、检查签名并启动其中的应用。`npm test` 的 4 项检查通过。
- 用 `node experiments/apple-icon/generate.ts` 生成三套工程，再用 `bash experiments/apple-icon/verify.sh "$run"` 编译，独立解码全部 18 张参照图。

### 兼容与迁移

- 打包命令相同，读取 ZIP 的脚本需使用新路径 `dist/macos/icon-kiln-macos-<arch>.zip`。先前生成的 M1 工程仍可用当前验证脚本复查。

## 2026-12-08 · 提供英文文档并采用双语贡献规范 · [d06faf4](https://github.com/BlankC6874/icon-kiln/commit/d06faf4d5f7190dcd5e186e14517dd1bcd6addaa)

### 工作内容

- 增加[英文使用说明](../README_EN.md)和[英文变更日志](../CHANGELOG_EN.md)，补齐已有八条历史记录，并在仓库 About 的中文简介后追加英文。[贡献规范](../AGENTS.md#文档随行为更新)要求同步维护两种文档，提交、PR 和合并消息均使用中英双语。

### 验证

- 从 GitHub 读回双语简介，逐条对照两份日志的日期、章节和验收结果，检查文档相对链接和章节锚点。`npm test` 的四项规则测试及 `git diff --check` 通过。本次只更新文档及仓库简介。

## 2026-12-08 · 更新仓库简介并清理本地网页产物 · [bac90f9](https://github.com/BlankC6874/icon-kiln/commit/bac90f99a7215386d211221426b77cfa0ea7564f)

### 工作内容

- GitHub About 与 [README](../README.md) 对齐，说明 SwiftUI 应用可在 Mac 上离线处理 PNG。移除旧网页构建、浏览器测试产物和 [Playwright 报告的忽略规则](../.gitignore)，按[当前锁文件](../package-lock.json)重装开发依赖。

### 验证

- 通过 GitHub 读回简介及主题。`npm ls --all` 显示依赖与锁文件一致，`npm test` 的四项检查通过。
- 清理时误删了本地原生测试产物，已用同一份源码的干净构建副本恢复 ZIP 和应用，签名校验通过。从解压后的应用重新导出样本，独立解码得到 128 × 128 像素，四处 Alpha 为 0、0、128、255。

## 2026-12-08 · 清理旧网页部署配置 · [7253180](https://github.com/BlankC6874/icon-kiln/commit/72531804ca6c6ea25134ae06ec6cdad3ca96de80)

### 工作内容

- 从 [README 的迁移说明](USER_GUIDE.md#从-web-原型迁移)移除 Render 配置入口，删除已合并的部署分支和空的 GitHub production 环境。旧配置及容器验收记录可在 [PR #3](https://github.com/BlankC6874/icon-kiln/pull/3) 查阅。

### 验证

- 用 `git ls-remote --heads origin` 和 GitHub API 确认旧部署分支已删除，仓库的环境和部署记录均为零。`gh workflow list --all` 仅列出 Changelog 和 macOS app。

## 2026-12-08 · 将 PNG 制作流程迁移到离线原生 Mac 应用 · [75da2d1](https://github.com/BlankC6874/icon-kiln/commit/75da2d1e418bf03e9a781254499476b1c56732cb)

### 工作内容

- 新增 [SwiftUI 工作台](../Sources/IconKiln/IconKilnApp.swift)、[本地 PNG 处理](../Sources/IconKilnCore/PNGIcon.swift)和[打包脚本](../Scripts/PackageMacOS.sh)。通过系统面板选择 PNG，调整方形尺寸、预览并导出。保留 M1 样本和兼容矩阵。
- [开发路线](../AGENTS.md#实施顺序)改为原生 M0–M5。移除 Web 运行入口和 Render 发布工作流，首个试用包只在本机保存。全部阶段验收后发布正式 GitHub Release。

### 验证

- Apple Silicon、macOS 27.2.1、Xcode 27.2：运行 `swift test` 与 `bash scripts/package-macos.sh`。解压本机 ZIP，启动其中的应用，经面板导入 256 × 128 PNG 并导出 128 × 128 成品。pngjs 核对四个 Alpha 采样为 0、0、128、255；清除后导出按钮禁用。最终 ZIP 的应用拒绝伪装 PNG，重新选择有效输入后可正常导出，原图字节保持一致。干净源码副本也通过原生测试和打包。最低目标 macOS 14 实机待验。

### 兼容与迁移

- 原图可直接导入。旧 HTTP 会话和临时链接随 Web 路线退役；历史行为及复现命令保存在[迁移前的仓库版本](https://github.com/BlankC6874/icon-kiln/tree/db7827c9bc3e92b0c035c2f2840bde216d41b52e)。当前本机 ZIP 使用临时签名，正式分发验收留到 M5。

## 2026-12-08 · 为网页预览配置 Render 免费容器部署 · [c17eda1](https://github.com/BlankC6874/icon-kiln/commit/c17eda1e70c509d54e5b302f5b04471fdb27b84c)

### 工作内容

- [Render Blueprint](https://github.com/BlankC6874/icon-kiln/blob/db7827c9bc3e92b0c035c2f2840bde216d41b52e/render.yaml)定义单实例免费 Web Service。[发布工作流](https://github.com/BlankC6874/icon-kiln/blob/db7827c9bc3e92b0c035c2f2840bde216d41b52e/.github/workflows/render.yml)校验容器和已发布版本，成功后在 GitHub Deployments 提供访问入口。[维护说明](https://github.com/BlankC6874/icon-kiln/blob/db7827c9bc3e92b0c035c2f2840bde216d41b52e/README.md#在线访问与部署)包括首次连接、免费预算及回滚。

### 验证

- 在 macOS 上运行 `PLAYWRIGHT_CHANNEL=chrome npm test`，网页上传、下载、透明度、删除、隔离及非法文件检查 2/2 通过。[Linux 容器验收](https://github.com/BlankC6874/icon-kiln/actions/runs/48009167469)通过同一套浏览器测试。512 MiB、0.5 核限制下，满幅 1024 像素样本用 CPU 0.169 秒，期间容器累计峰值 42.2 MiB；两张并发共用 CPU 0.186 秒，累计峰值 53.9 MiB。当时仅完成容器验收，未上线公网实例。

### 兼容与迁移

- 当时的 Web 原型新增了只读 `/api/health`。随原生应用迁移，这套部署配置已退役。

## 2026-12-08 · 验证三组可编辑图标的生成、回读和编译 · [3b0c127](https://github.com/BlankC6874/icon-kiln/commit/3b0c127f5de5fac842bf848058b3087b4c0cda5a)

### 工作内容

- 增加 [M1 兼容性实验](../Experiments/AppleIcon/README.md)，记录原生基准、原创素材、解压后的示例工程、Apple 渲染对照图和待验范围。从 [README](BUILDING.md#m1-分层图标实验) 可进入复跑步骤。

### 验证

- 在 macOS 27.2.1 上运行 `node experiments/apple-icon/generate.ts` 和 `bash experiments/apple-icon/verify.sh "$run"`（run 为生成器输出目录）。三份 ZIP 均经 Icon Composer 27.0 回读、Xcode 27.2 编译，18 张 256 × 256 参照图通过独立解码检查。
- 分层副本前景改色并保存、重开、编译成功。27 Default 交叠处由橙色变蓝，后层采样保持原值。已观察原始示例的 Finder 图标并启动应用。Dock 实际外观、macOS 26 实机和自定义外观覆盖待验。
- 同机运行 `PLAYWRIGHT_CHANNEL=chrome npm test -- --output=test-results/m0-browser`，M0 网页回归 2/2 通过。文档相对文件链接均可解析，`git diff --check` 通过。

## 2026-12-08 · 自动检查 PR 的变更日志 · [84217e5](https://github.com/BlankC6874/icon-kiln/commit/84217e5932a8b6b00088bb5b5375a89f6435bba5)

### 工作内容

- [工作流](../.github/workflows/changelog.yml)在 PR 更新时运行[格式检查](../Scripts/CheckChangelog.mjs)，核对顶部新条目的日期、章节顺序和正文、工作内容中的仓库路径，以及 PR 描述指向该条目的链接。错误定位到 changelog 行号。

### 验证

- 在 macOS 上运行 `node --test scripts/check-changelog.test.mjs`，四组样例通过，覆盖正常条目、错误日期、非顶部新增、空章节、无效文件和指向旧版本的 PR 链接。
- 在 [PR #2 的负例运行](https://github.com/BlankC6874/icon-kiln/actions/runs/48007637465)移除 PR 描述里的条目链接后，GitHub 将合并状态标为 BLOCKED，并在 changelog 第 3 行给出缺少的锚点。

## 2026-12-08 · 发布 PNG 缩放基线并采用里程碑分支 · [6c0abbc](https://github.com/BlankC6874/icon-kiln/commit/6c0abbca6736d9fef320bec76ef5f99acd5fcd9b)

### 工作内容

- [制作页与启动说明](https://github.com/BlankC6874/icon-kiln/blob/db7827c9bc3e92b0c035c2f2840bde216d41b52e/README.md)涵盖上传、预览、下载和删除。自 M1 起，每阶段从最新 main 开新分支，完成后创建 PR，经[合并验收](../AGENTS.md#pr-合并验收)后合入 main。

### 验证

- 2026-12-08 的 [M0 浏览器验收](https://github.com/BlankC6874/icon-kiln/blob/db7827c9bc3e92b0c035c2f2840bde216d41b52e/README.md#复现浏览器验收)验证了 128 × 128 下载文件的透明通道、非法文件提示、跨会话隔离及删除后的链接失效。

## 2026-12-08 · 明确贡献者如何记录和验收改动 · [6c0abbc](https://github.com/BlankC6874/icon-kiln/commit/6c0abbca6736d9fef320bec76ef5f99acd5fcd9b)

### 工作内容

- 在[贡献者工作方式](../AGENTS.md#贡献者工作方式)中约定文件归属、兼容性检查和文档更新时机，并按改动范围区分验收方式。
- 新增 [changelog 条目要求](../AGENTS.md#changelog-条目验收)和 [PR 合并条件](../AGENTS.md#pr-合并验收)。作者记录可复跑的结果，审阅者对照最终差异核对交付范围和证据。

### 验证

- 在本机核对两份 Markdown 之间的相对链接和目标章节，并运行 `git diff --check` 检查开发规范的差异。此次只修改开发文档，未运行浏览器测试。
