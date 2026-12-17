# Icon Kiln 开发与发布约定

适用于整个仓库。Icon Kiln 是可离线编辑和导出图标的原生 Mac 应用。正式包及常规 CI 仅面向 Apple Silicon（arm64），最低部署目标为 macOS 14。

## 贡献者工作方式

每项变更交付一条可独立验收的操作路径。从最新 `main` 建功能分支，保留工作区已有改动。按下表选择相关检查，修复本次引入的问题并复验。记录命令、环境、观察结果和待验范围，平台声明以实测为准。

### 文件归属与兼容性

- [Sources/IconKiln](Sources/IconKiln) 负责 SwiftUI 窗口、菜单和 AppKit 文件面板。改 UI 前读 [DESIGN.md](DESIGN.md)，用原生控件，区分只影响预览的偏好与会改变成品的参数。
- [Sources/IconKilnCore](Sources/IconKilnCore) 负责图像处理、项目和导出。生产入口和[测试](Tests)共用图像模块。移动文件或改接口时核对 [Package.swift](Package.swift)、打包、CI、菜单、测试和文档示例。
- 在仓库根目录执行命令。原生构建需要 Xcode 和 macOS SDK。文档检查及独立解码使用 Node.js 22.18+，首次运行前 `npm ci`。[README](README.md#从源码构建和检查) 提供样本、输出文件名和复跑步骤。

### 按改动范围验收

多类改动合并执行相关检查。保存产物时，先按[本地验收归档](#本地验收归档)设置 `$run`。

| 改动 | 操作和通过条件 |
| --- | --- |
| 仅说明文字 | 核对涉及的文件、链接和命令，运行 `git diff --check`。涉及 README 结构树或变更日志时，另按下文检查。 |
| 构建、启动、打包 | 从干净源码运行 `swift test`、`bash Scripts/PackageMacOS.sh`。解压 `dist/macos/` 下的分发 ZIP，启动其中的 `Icon Kiln.app` 并核对资源。 |
| 工作台 | 按[界面走查](DESIGN.md#工作台界面走查)在原生应用验证受影响的操作、双语文案、键盘、VoiceOver 和窄窗口。首次使用者应能判断哪些设置影响导出。 |
| 导入、处理、导出 | 运行 `swift test` 并复验 PNG 透明度基线。从打包应用打开样本并导出，用可读取相应格式的独立工具解码，核对文件名、尺寸、透明度和小尺寸可读性。 |
| PNG 透明度基线 | 在打包应用打开含[透明色块](Tests/fixtures/alpha-bands.png)的[旧项目](Tests/fixtures/alpha-bands-v1.iconkiln)，导出 128 px。`node Scripts/CheckNativePNG.mjs "$run/alpha-128.png"` 应得到 Alpha 采样 0、0、128、255。 |
| 经典格式或项目读写 | 从解压的应用导入照片、编辑、保存项目、清除、重开并导出。`node Scripts/CheckClassicExports.mjs "$run"` 核对 PNG 逐像素还原和 ICNS、iconset 各十档输出。格式变更再验[新旧版互读](#文件生命周期)。 |
| Mac 应用图标导入 | 交叉检查独立图标文件、同时声明命名资源和独立文件的异形图标、标准圆角图标、Finder 自定义图标。覆盖自动贴合开关、拖放与打开面板、切换模版、重开项目。分开核对原始图层、贴合前景与最终渲染，区分素材底色和系统底板。 |
| 应用图标静态输出 | 用打包应用导出 ICNS，独立解码并与 PNG、iconset 逐档比较主体尺寸和透明边距。以本机 Finder 系统图标为参照，在临时副本上核对应用效果。 |
| 分层 ZIP | `bash Scripts/CheckLayeredExports.sh "$run"` 核对两份 ZIP、六张渲染图和编译结果。按下文复核 Composer 编辑、保存与重开，分别记录编辑画布和编译后图标的尺寸。 |
| 批量处理 | 混合重名和损坏输入，保存成功项，修复失败项并重试。`node Scripts/CheckBatchExports.mjs "$run"` 应确认原两项像素不变，新增一项。复核取消、额度提示和未保存提醒。 |

### 本地验收归档

在仓库根目录运行 `run=$(node Scripts/NewTestRun.mjs classic)`，将 `classic` 换成本次用途。`$run` 是新目录 `test-results/test-results-<目标版本>/<用途>-<运行标识>/` 的绝对路径，用于保存样本、截图和日志。测试包和验收结果仅存本机，分别用已忽略的 `dist/` 和 `test-results/`。仓库、构建日志和验收产物仅用可公开的样本，回归图案使用原创素材。

当前目标版本以[目录脚本](Scripts/NewTestRun.mjs)为准。正式发布后推进一个补丁版本。若发布版本调整，先将本周期目录改为实际版本，再推进脚本。保留历史运行原名。

### 文件与目录命名

- kebab-case 用于普通目录、工作流、测试素材、参照图、专题文档、分发 ZIP 和验收目录，如 `Tests/fixtures/alpha-bands.png`、`icon-kiln-macos-arm64.zip`。
- PascalCase 用于 Swift 模块、源码、测试、命名工程和基准包，以及 `Scripts/` 和 `Experiments/AppleIcon/` 的目录与脚本。模块同 target 名，Swift 文件同主要类型名。例见 `Scripts/CheckChangelog.test.mjs`、`IconProbe.xcodeproj`。
- Finder 名为 `Icon Kiln.app`，可执行文件和 Swift 产品名为 `IconKiln`。仓库入口与规范沿用约定全名，子目录入口用 `README.md`，英文版在主名后加 `_en`。
- 保留工具路径、清单、原生包结构、生成文件和缓存的原名，以及扩展名、测试标记、架构和随机后缀的拼写。路径大小写须精确匹配。

### 文档随行为更新

- [中文 README](README.md) 与[英文 README](README_en.md)、[中文日志](CHANGELOG.md)与[英文日志](CHANGELOG_en.md)分别成对维护，页首互链，同一提交同步。两版可独立使用，命令、路径、版本、限制、结果和待验范围一致。引用界面时保留实际标签，按需加译名。
- 功能、启动、打包、导入限制、文件生命周期或导出步骤变化时，同步说明怎样操作、怎样判断成功。交互、布局和反馈写入 DESIGN.md。长期实验或测量单独成文，记录样本、环境、工具版本、命令和结果，区分实测与推断。从 README 或里程碑及对应 PR 链入。
- 增删、移动、重命名文件或改变职责时，同步两棵 README 树。逐项覆盖 Git 跟踪的文件和父目录，用对应语言写用途，空格对齐所有 `#`，最长路径后仍留空隙。新增文件先加入索引，再运行 `npm run check:readme`。[CI](.github/workflows/readme-tree.yml) 检查路径、大小写、层级、非空说明和对齐，审阅时对照源码核实用途。
- GitHub About 先中文后英文，只描述已交付功能。修改后从 GitHub 读回核对。

### 本地 Git 提交

每个里程碑或补丁版本使用独立分支。每完成并验证一项独立改动，立即本地提交，再继续下一项。同一会话保留各项独立提交，全部通过本地验收后一起推送并向 `main` 创建 PR。

提交、PR 和合并提交均用同一行双语标题，如「保留 PNG 透明度 / Preserve PNG transparency」。正文按语言分成完整段落，命令和日志可共用。

### Changelog 条目验收

先提交实现，再用 `git rev-parse --short=7 <实现提交>` 取得至少七位的唯一小写前缀。在同一 PR 的后续提交中同步两份日志。每项独立改动一条，置顶，日期、顺序、实现 ID 一致。二级标题为「YYYY-MM-DD · 具体变化 · 提交 ID」。按以下顺序使用对应语言的三级标题。

1. **工作内容 / Changes**。写明用户操作或开发流程的变化，用仓库相对链接指向实现、文档和新增的专题。
2. **验证 / Verification**。记录环境、命令或操作、可判断成败的结果和本次待验项。历史证据附日期与出处。
3. **兼容与迁移 / Compatibility and migration**。影响已有用户或部署时加入，说明项目包、API、配置默认值或导出格式的变化及所需操作。

用 `node --test Scripts/CheckChangelog.test.mjs` 复跑规则样例。PR 更新或描述变更会触发[日志检查](.github/workflows/changelog.yml)。它核对双语标题日期、ID 和提交可达性，正文结构、相对路径与 PR 锚点只自动检查中文。两版内容和链接均须审阅。

**新建 PR** 时，首版描述就要逐条链接两份日志。**更新已有 PR** 时，编辑描述和推送提交会分别检查各自触发时的描述。先补链接，再推送，草稿 PR 也一样。

1. 本地提交两份日志。在候选描述中保留现有条目链接，逐条补上新条目的中英文链接。变基或改标题时暂时保留新旧两套链接。
2. 从功能分支运行 `node Scripts/CheckChangelog.mjs --pr 42 --draft "$run/pr.md"`，将 `42` 和文件路径换成本次 PR 编号与候选描述。预检用同一份描述核对远端当前提交和本地 HEAD。缺少 Git 对象时先抓取相关分支。
3. 预检通过后先更新 GitHub 描述，再运行 `node Scripts/CheckChangelog.mjs --pr 42 && git push`。省略 `--draft` 才会读回线上描述。失败时按提交、文件和行号修正后复验。推送后清理过渡链接，核对最新提交的 CI 和两版链接。

### PR 合并验收

1. 两种语言各写明目的、验收入口、预期与实测结果、待验项及其影响。逐条链接已含完整标题的功能分支或日志提交上的 `CHANGELOG.md#条目锚点` 和 `CHANGELOG_en.md#英文条目锚点`。变基改写实现提交后，同步更新两版标题和 PR 锚点。
2. 对照最终差异和提交历史，核实覆盖场景、验收证据、两版 README 与日志、设计和迁移说明。修复缺陷时交代触发条件与修复结果。后续提交改变行为时复跑相关检查并更新记录。
3. 适用的本地检查及已配置的 CI 全部通过、证据覆盖交付范围后合并。关键验收失败或待验时先修复复验，或缩小交付范围并同步实现与说明。填写双语合并标题和说明，核对 GitHub 最终提交消息。

## 产品范围

- 通过系统面板或拖放导入 PNG、JPEG、静态 SVG 和 Mac 应用（`.app`）。保留原图和参数，支持图层、裁切、变换、留白、背景、去纯色、文字与 Emoji、撤销和重做。文件操作限于用户选择的素材、项目和保存位置。由用户自行在 Finder 应用图标，不扫描文件夹、自动替换或恢复图标。
- [四类系统模版](README.md#编辑与保存)覆盖应用图标、文件夹、文档（含 DMG）和存储介质。新增类别前在打包应用的空画布核对系统原图，导入和清除后复核。同一系统文件夹的不同构图合用一张卡片。
- Image I/O 与 Core Graphics 在本机处理图像。预览和保存对应同一版成品。批量渲染限制并发、保留重名项，取消、失败和重试后均可继续。过期结果不得覆盖新编辑或剪贴板。
- 旧 Web 版保存在 Git 历史。后续扩展建议依次考虑 ICO/favicon、iOS/Android 资源包、复杂抠图和更多模版。

## 文件生命周期

- 首次导入先限制字节，再核对真实格式和解码像素。静态 SVG 限制脚本、元素和外部资源。`.iconkiln` 是有大小上限的单文件二进制属性列表。若引入压缩包，还须限制解压路径、成员数与解压体积。
- 清除有改动的画布、打开另一项目、关闭主窗口、退出或丢弃未保存的批量成功项前，提供保存、放弃和取消。退出先处理批量或文字面板。取消或失败保留数据及撤销记录。导出成品不会将项目标为已保存。
- [项目版本](Sources/IconKilnCore/IconProject.swift)按作品所需功能选择。DMG、新盘面对齐、贴合图层或明确无色背景写 v2，其余写 v1。改格式时用新版读取或迁移上版便携项目包，再用旧版读回兼容项目。两次都核对构图，并确认旧版拒绝无法还原的新格式。

## macOS 26 / 27 兼容性

- 应用图标保留源图层，最终蒙版交给系统。其他模版沿用各自合成规则。只有 Apple 工具已渲染当前作品才能标作「Apple 渲染」，近似结果标为「近似预览」。应用图标的静态导出和拷贝需要当前 Apple 渲染，两种分层 ZIP 可在预览不可用时导出。
- [Apple 实验](Experiments/AppleIcon/README.md)维护透明 Logo、满幅照片和重叠 SVG 的尺寸、颜色、透明度、顺序及预期构图。以 Composer 基准限定 `.icon` 字段。目前 1024 × 1024 设计使用一组有序图层，深色和单色由系统派生。新增字段逐项经 Composer 打开、改色、保存、重开、Xcode 编译验证。
- 记录系统、工具版本、路径、可用参数和输出版本。用相同输入运行 `ictool --design-generation`，对照 26、27 的 Default、Dark、Mono，检查 27 折射与高光、26 回退、透明和着色背景上的单色可读性。另在两套实际系统检查编译后应用的 Dock 与 Finder，缺失环境标为待验。工具升级破坏兼容性时，仅暂停受影响的导出，在[矩阵](Experiments/AppleIcon/README.md#观察矩阵)注明，复验通过再开放。

## 运行与分发

[macOS CI](.github/workflows/macos.yml) 在 macOS 15 和 26 运行完整 Swift 测试并校验打包。构建环境、图标渲染世代与实机覆盖分别留证。正式包随附所需资源，发布前验证干净构建、[安装、升级和回滚](README.md#安装更新与回退)、签名与公证方案、[GPL-3.0-only](LICENSE) 及[第三方归属](NOTICE.md)。

### GitHub Release 发布规范

- 正式发布从合并后通过 `main` CI 的已核实提交建标签并构建。核对版本、构建号、架构、最低系统、实测平台、签名和公证状态。上传应用 ZIP、源码 ZIP 及各自的 SHA-256 文件。从 GitHub 下载四个附件，核对哈希、标签和源码对应关系。
- 标题仅含软件名和版本号，如 `Icon Kiln 1.0.2`。首行固定为 `## 发布说明/Release Notes`。正文先中文后英文，中间单独一行 `---`，上下各留一空行，之后直接写英文。按用户问题合并相关改动，说明可见变化及升级操作。

## 实施顺序

首版 M0–M5 验收记录，后续改动按上方范围选择检查。

| 阶段 | 验收依据 |
| --- | --- |
| M0 本机导入到保存 | 解压应用，验证 PNG 导入、等比缩放、预览、导出和清除。独立解码核对尺寸、透明度，检查原图留存与错误提示。 |
| M1 Apple 技术验证 | [三组样本](Experiments/AppleIcon/README.md)生成、解压、Composer 回读、Xcode 编译及世代对照。 |
| M2 经典格式 | 打包应用完成模版、图层与撤销操作，独立核对 PNG、ICNS、iconset，重开项目保持构图。 |
| M3 分层图标 | 导入多层素材，导出可编辑的 `AppIcon.icon` 和带顺序、参数的素材 ZIP，复验 M1 编辑与编译。 |
| M4 批量与可访问性 | 验证重名、取消、部分失败重试、额度提示、键盘、VoiceOver、窄窗口和重启续作。 |
| M5 正式分发 | 核实构建、安装、升级、回滚、README 样例、兼容矩阵和许可，发布安装包、源码及校验值。 |

## 一手资料

[Apple 制作与验证指南](https://developer.apple.com/documentation/xcode/creating-your-app-icon-using-icon-composer) · [Icon Composer 材质与外观](https://developer.apple.com/icon-composer/) · [Image2Icon 功能参考](https://img2icnsapp.com/)
