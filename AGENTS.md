# Icon Kiln 开发计划

本文件适用于整个仓库。Icon Kiln 面向普通 Mac 用户和应用开发者，以可离线运行的原生 macOS 应用交付。测试包保存在本机，所有里程碑完成并验收后再发布正式 GitHub Releases。用户通过系统文件面板或拖放导入素材，在本地编辑、预览和保存图标。

## 产品范围

| 用户任务 | 第一个完整版本的交付与验收 |
| --- | --- |
| 把一张照片或透明 Logo 制成图标 | 支持拖入和选择 PNG、JPEG、SVG。提供裁切、平移、缩放、留白、背景色、去纯色背景、文字与 Emoji、撤销和重做。保留原图，可随时重新构图 |
| 制作常用 Mac 图标 | 提供原创的原图、底板、文件夹、文档模板。在 Mac 上导出透明 PNG、多尺寸 ICNS 和标准文件名的 iconset ZIP。小尺寸可读、半透明边缘干净。导出界面说明用户如何自行在 Finder 中使用图标 |
| 编辑可随系统渲染的应用图标 | 在 1024 × 1024 画布上分别保存背景、前景、组、变换和外观参数，支持有序导入多张素材。导出包含完整 `.icon` 包目录的 ZIP，解压后能在 Icon Composer 编辑并交给 Xcode 编译。另提供带顺序和参数说明的素材 ZIP |
| 批量处理与续作 | 同一模板可应用于多张原图，显示各项结果，处理重名，重试失败项，保存 ZIP。可保存和重新打开包含素材及编辑参数的版本化项目包，重新启动应用后继续工作 |

文件操作限于用户选择导入、明确保存或打开的项目。自动替换 Finder 图标、扫描本机文件夹、恢复系统图标留待另行确定。后续扩展顺序建议为 ICO/favicon、iOS/Android 资源包、复杂抠图和更多模板。首版以 macOS 的两条导出流程为先。

## 运行与分发

- 使用 SwiftUI 构建 macOS 窗口，按需使用 AppKit 的系统文件面板。Image I/O 与 Core Graphics 完成本地 PNG 解码、合成、缩放和编码。预览和保存读取同一版成品。
- 原图和当前参数在编辑时保留。批量渲染使用有界并发；过期结果不能覆盖较新的编辑，取消、失败或重试后仍可继续。
- 应用包应随附所需资源，并标明架构、最低系统版本、实测环境和签名状态。GitHub Actions 检查原生测试和打包。正式发布前验证干净环境、签名及公证方案、安装、升级、回滚、许可证和第三方素材归属。
- 旧 Web 版本保存在 Git 历史，原生应用导入本机图片，直接保存到用户选定的位置。

## 文件生命周期

首次导入先约束输入字节，再核对实际格式和解码像素。清除或退出时释放未保存的素材与输出。后续 SVG 导入需限制脚本及外部资源，项目包导入需限制解压路径、成员数和解压体积。项目格式变更用上一版本的便携项目包复核读取或迁移。构建日志、公开仓库和验收产物仅使用可公开的样本。

## macOS 26 / 27 兼容性

1. 维护三组可公开的原创样本：透明 Logo、满幅照片、相互遮挡的多层 SVG。记录尺寸、颜色、透明度、素材顺序和预期构图。保留源图层，让系统对应用图标施加最终蒙版。静态模板保留自己的合成规则。
2. 用 Icon Composer 创建基准项目，记录工具、系统和输出版本。从经过验证的最小结构开始生成 `.icon`，逐项加入背景、组、位置及 Default、Dark、Mono 外观。用“打开、改一层颜色、保存、重新打开、编译示例应用”的流程校验。生成器限于已验证的字段集。
3. 固定同一份输入和外观，分别检查 26、27 渲染世代。重点检查 27 的折射与高光位置、26 的回退表现，以及 Mono 在透明和着色背景下的可读性。开发机或具备适配工具的 CI 可用 `ictool --design-generation` 生成参照图；记录系统版本、工具路径和可用参数。渲染世代对照和两套实际系统运行结果分别留证。
4. 本机可生成便携图像、分层素材和经验证的包结构。普通分层预览标明“近似预览”；以 Apple 工具对当前作品实际渲染后才标为“Apple 渲染”，并记录工具和系统版本。
5. 用 Xcode 编译后在 macOS 26、27 分别检查示例应用在 Dock 和 Finder 的呈现。缺失的环境标记为待验。若某次工具升级破坏包兼容性，继续交付静态图标和分层素材，在兼容性表中注明受影响的导出项；恢复验证后再开放相应选项。

## 实施顺序

| 里程碑 | 实施内容 | 完成证据 |
| --- | --- | --- |
| M0 · 本机导入到保存 | 原生 Mac 应用选择 PNG，等比缩放、预览、导出和清除。提供打包命令和本机 ZIP | 从解压的 .app 导入透明样本，独立解码输出并核对尺寸、透明通道、原图留存和错误提示 |
| M1 · Apple 技术验证 | 保留三组样本的分层生成、解压、Icon Composer 回读和 Xcode 编译 | [复跑步骤与已验矩阵](Experiments/AppleIcon/README.md)记录已验证字段、26/27 渲染世代差异及缺少的实机环境 |
| M2 · 核心编辑与经典格式 | 在原生工作台实现导入、模板、图层编辑、撤销、PNG/iconset/ICNS 输出。便携项目包支持保存和打开 | 打包应用实际完成导入编辑和保存，用独立工具验证各尺寸，恢复项目后构图一致 |
| M3 · 分层应用图标 | 将 M1 验证的字段接入原生编辑器，支持可编辑应用图标包和逐层素材导出 | 从应用导入多层素材，生成物能走通 M1 的编辑和编译检查 |
| M4 · 批量与可访问性 | 支持队列、重名、取消、部分重试、额度提示、键盘与 VoiceOver | 混合成功和失败样本不中断整批；键盘和窄窗口完成导入、编辑、保存；关闭再打开项目可继续工作 |
| M5 · 正式发布验收 | 完成干净构建、本机安装与分发检查，README、真实样例、兼容矩阵、许可证和第三方素材归属。项目许可证采用维护者选定的 GPL-3.0-only | 已验证的架构与系统有可重复的安装、升级和回滚步骤；全部阶段验收后，将核对过的正式安装包、对应源码和校验值发布到 GitHub Releases，明确签名和公证状态 |

## 贡献者工作方式

从当前里程碑开始，优先交付能够操作并独立验收的一条完整路径。在变更说明中列出运行命令、观察结果和未覆盖环境。发布与平台支持声明以实测结果为准。改 UI 前阅读同目录的 DESIGN.md，采用原生 macOS 控件及系统交互。项目设计约定随仓库提供，贡献者可自行选择编辑器。

### 文件归属与兼容性

- 界面在 [Sources/IconKiln](Sources/IconKiln)，图像代码在 [Sources/IconKilnCore](Sources/IconKilnCore)，测试在 [Tests](Tests)。生产入口和测试共用图像模块。可复现样本随仓库提供，构建和单次验收输出使用已忽略的 dist/ 与 test-results/。
- 移动文件或调整接口时核对 Package.swift、打包脚本、CI、菜单命令、测试及文档示例。格式变更检查输出命名、尺寸、透明度和项目向后兼容性。

### 文件与目录命名

先按下表确定文件或目录的用途，再为名称主体选择一种写法。扩展名、测试标记（如 `.test.mjs`）、工具提供的架构标识（如 `x86_64`）和临时目录的随机后缀保留各自拼写。新增路径须在区分大小写的文件系统上也能解析。

| 类别 | 命名方式 | 适用范围与示例 |
| --- | --- | --- |
| 普通目录 | kebab-case | 目录名小写，多词用连字符，如 `macos/`、`Tests/fixtures/`、`dist/macos/`。 |
| Apple 图标实验的目录和脚本 | PascalCase | `Experiments/AppleIcon/` 下并列放置 `IconProbe/`、`IconProbe.xcodeproj`、`Reference/` 和 `Samples/`。实验脚本为 `Generate.ts`、`Verify.sh` 和 `CheckRenders.mjs`。 |
| 根目录 `Scripts/` 及其中的文件 | PascalCase | 文件名主体采用 PascalCase，如 `Scripts/PackageMacOS.sh`、`Scripts/CheckNativePNG.mjs`、`Scripts/CheckChangelog.test.mjs`。 |
| 工作流、测试素材和参照图 | kebab-case | 如 `macos.yml`、`alpha-bands.png`、`front.svg`。普通专题文档也采用此写法。 |
| Swift 模块、源码、测试及命名工程 | PascalCase | 模块目录与 target 同名，源码及测试文件与主要类型同名，如 `IconKilnCore/PNGIcon.swift`、`IconKilnCoreTests/PNGIconTests.swift`、`IconProbe/IconProbe.swift`。工程及基准包如 `IconProbe.xcodeproj`、`ComposerBaseline.icon`。 |
| 本机分发 ZIP 和验收运行目录 | kebab-case | 如 `icon-kiln-macos-arm64.zip`。按 `test-results/test-results-<目标版本>/<用途>-<运行标识>/` 分组，例如 `test-results/test-results-1.0.0/native-001/`。 |
| 面向用户的应用名称 | Title Case | Finder 名称为 `Icon Kiln.app`。内部可执行文件名与 Swift 产品名 `IconKiln` 一致。 |
| 仓库入口、规范与双语文档 | No Convention | 使用约定全名：`AGENTS.md`、`DESIGN.md`、`README.md`、`README_en.md`、`CHANGELOG.md`、`CHANGELOG_en.md`。子目录入口也用 `README.md`。英文版在对应主名后加 `_en`。 |
| 工具路径、清单和原生包内部结构 | No Convention | 遵循工具或文件格式，如 SwiftPM 的 `Package.swift`、`Sources/`、`Tests/`，GitHub 的 `.github/workflows/`，npm 的 `package.json`、`package-lock.json`、`node_modules/`，以及 `Info.plist`、`project.pbxproj`、`Contents/MacOS/`、`Assets/`、`icon.json`。工具生成的名称（含 Apple 的 iconset 尺寸名）及缓存保留原样。 |

### 本地验收归档

从仓库根目录运行 `node Scripts/NewTestRun.mjs <用途>` 创建本次验收目录，使用它输出的绝对路径保存样本、截图和日志。每个发布周期共用一个版本目录。v1.0.0 及之前的验收归入 `test-results-1.0.0/`，其后的开发验收归入 `test-results-1.0.1/`。正式 Release 发布后，在[目录脚本](Scripts/NewTestRun.mjs)中将目标版本推进一个补丁版本。若维护者调整发布版本，先将本周期目录改为实际发布版本再推进。历史运行保留原名，归档仅存本机。

### 文档随行为更新

- 根目录的 [中文 README](README.md) 与[英文 README](README_en.md)、[中文变更日志](CHANGELOG.md)与[英文变更日志](CHANGELOG_en.md)分别成对维护，页首互链。内容变更在同一提交中同步。两版都应能独立使用，用各自语言中开发者熟悉的术语和句式。命令、路径、版本、限制、验证结果和待验范围保持一致。引用界面操作时保留应用实际显示的标签，按需加译名。
- GitHub About 简介先中文后英文，描述当前已交付的功能。修改简介后从 GitHub 读回核对。

- [README](README.md) 说明当前能做什么、怎样启动和怎样判断成功。改动启动或打包命令、导入限制、文件生命周期或导出步骤时，在同一笔改动中更新对应说明。工作台的交互、布局和反馈约定写在 [DESIGN.md](DESIGN.md)，里程碑及其验收条件写在本文件。
- 需要长期复用的兼容性实验或性能测量单独成文，从相关里程碑或 README 链入，并在对应 PR 中链接结论。记录输入样本、环境、工具版本、复跑命令和实测结果；对原因的推断单独说明。发布版本时，把解决同一用户问题的改动合成一条，写清可见变化和升级所需操作。

### 按改动范围验收

- 改动导入、处理或导出时，运行 `swift test`，从打包应用实际打开样本并导出，用独立工具解码成品。PNG 基线使用[透明色块](Tests/fixtures/alpha-bands.png)和[独立检查](Scripts/CheckNativePNG.mjs)。新增导出格式使用能读取该格式的工具复核。
- 改动经典格式或项目读写时，从解压后的应用导入照片、编辑并保存项目，清除后重开并导出。按 [README 的经典格式验收](README.md#从源码构建和检查)用独立解码器核对 PNG、ICNS 和 iconset 的尺寸、透明度及还原后的构图。
- 改动构建、启动或打包时，照 README 从干净源码构建并解压启动。只改说明文字时，核对涉及的文件、链接和命令，运行 `git diff --check`。PR 记录复跑命令、观察结果和待验环境。

### Changelog 条目验收

每项可独立验收的改动在两份变更日志各留一条记录，使用相同日期和条目顺序，新条目放在最上方。标题用「YYYY-MM-DD · 具体变化」。英文版的章节依次使用 Changes、Verification 和按需添加的 Compatibility and migration，对应中文版的以下章节。

- **工作内容**说明哪个用户操作或开发流程发生了什么变化，并用仓库相对链接指向相关实现或文档。新增长期维护的专题时，在此处直接链接并说明它记录了什么。
- **验证**写明实际运行的环境、命令或操作，以及能判断成败的观察结果。导出改动可写样本、目标尺寸和解码结果。引用历史验收时附日期和出处，本次待验的环境单独注明。
- **兼容与迁移**用于影响已有用户或部署的变更。涉及项目包、API、配置默认值或导出格式时，写清旧数据或调用会怎样，以及用户需要采取的操作。

[changelog-format 工作流](.github/workflows/changelog.yml)在向 main 提交或更新 PR 时检查新增条目，并在修改 PR 描述后重新检查。PR 描述请链接功能分支或具体提交上的 `CHANGELOG.md#条目锚点` 和 `CHANGELOG_en.md#英文条目锚点`。同时新增多个条目时逐条链接。在本地可运行 `node --test Scripts/CheckChangelog.test.mjs` 复跑规则样例；检查失败时按 PR 中的行号修正。验证证据是否充分、是否需要迁移说明由审阅者核对。

### PR 合并验收

每次 Git 提交、PR 和合并提交均使用中英双语。标题在同一行概括同一项变化，例如「保留 PNG 透明度 / Preserve PNG transparency」。有正文时，两种语言分别写成完整段落，命令和日志可以共用。PR 的两种描述都交代目的、验证结果及待验事项，并分别链接对应语言的新日志条目。合并时填写双语合并标题和说明，核对 GitHub 生成的最终提交消息。审阅时逐项核对两版文档与最终差异，确认提交历史及 PR 符合以上约定。

自 M1 起，每个里程碑从最新的 `main` 创建独立分支。在该分支完成开发和本地验收后，向 `main` 提交 PR，通过以下验收后合并。

1. 作者在 PR 描述中写明要解决的问题、验收入口和预期结果，链接本次 changelog 条目。复跑命令与实测结果可直接引用条目；待验项说明会影响哪项交付。
2. 审阅时对照最终差异逐项核对：改动是否覆盖所述场景，changelog 是否与实现一致，受影响的 README、设计说明或迁移步骤是否同步更新。按「按改动范围验收」一节核对证据；修复缺陷时说明原问题的触发条件和修复后的结果。
3. 合并前确认适用的本地检查和已配置的 CI 检查通过，且证据覆盖 PR 声明交付的行为。后续提交改变了相关行为时，复跑受影响的检查并更新记录。若关键验收仍失败或待验，先修复并验证，或缩小本次交付范围并同步修改实现与说明。

## 一手资料

- [Apple Icon Composer 制作与验证指南](https://developer.apple.com/documentation/xcode/creating-your-app-icon-using-icon-composer)
- [Apple Icon Composer 的材质与外观](https://developer.apple.com/icon-composer/)
- [Image2Icon 功能参考](https://img2icnsapp.com/)
