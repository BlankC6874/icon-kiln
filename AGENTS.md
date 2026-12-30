# Icon Kiln 开发与发布约定

适用于整个仓库。Icon Kiln 是可离线编辑和导出图标的原生 Mac 应用。正式包及常规 CI 仅面向 Apple Silicon（arm64），最低部署目标为 macOS 14。

## 贡献者工作方式

每项变更交付一条可独立验收的操作路径。从最新 `main` 建功能分支，保留工作区已有改动。按下表选择相关检查，修复本次引入的问题并复验。记录命令、环境、观察结果和待验范围，平台声明以实测为准。

### 文件归属与兼容性

- [Sources/IconKiln](Sources/IconKiln) 负责 SwiftUI 窗口、菜单和 AppKit 文件面板。改 UI 前读 [DESIGN.md](Docs/DESIGN.md)，用原生控件，区分只影响预览的偏好与会改变成品的参数。
- [Sources/IconKilnCore](Sources/IconKilnCore) 负责图像处理、项目和导出。生产入口和[测试](Tests)共用图像模块。移动文件或改接口时核对 [Package.swift](Package.swift)、打包、CI、菜单、测试和文档示例。
- 在仓库根目录执行命令。原生构建需要 Xcode 和 macOS SDK。文档检查及独立解码使用 Node.js 22.18+，首次运行前 `npm ci`。[构建与验收指南](Docs/BUILDING.md)提供样本、输出文件名和复跑步骤。

### 界面命名与本地化

- 新增或修改功能时，先用样本核实操作对象、可见结果和导出内容。按钮写清动作，选项写清用户能看到的区别。只影响预览的设置要说明成品会保留什么。
- 在控件所在的界面里分别拟写简体中文和英文。中文用中国大陆用户熟悉的说法，英文沿用同类 Mac 应用的常用表达。结合相邻标签和选项读一遍，删去重复信息，避免逐字翻译和生造术语。
- 优先沿用用户已确定的用词。预览区顶部用「预览视图 / Preview」。iOS 资源目录和 PNG 共用「预览风格 / Preview Processing」，提供「液态玻璃 / Liquid Glass」和「未处理原素材 / Unprocessed」两项。后者仍保留图层编辑。
- 提交前主动在两种语言的打包应用中走完操作，在常规和窄窗口检查歧义、截断和换行。同步核对菜单、辅助功能标签、帮助搜索和使用指南，记录实测结果与待验项。

### 按改动范围验收

多类改动合并执行相关检查。保存产物时，先按[本地验收归档](#本地验收归档)设置 `$run`。

| 改动 | 操作和通过条件 |
| --- | --- |
| 仅说明文字 | 运行 `npm run check:docs` 和 `git diff --check`，另行核对外链和命令。涉及 README 结构树或变更日志时，另按下文检查。 |
| 构建、启动、打包 | 从干净源码运行 `swift test`、`bash Scripts/PackageMacOS.sh`。解压 `dist/macos/` 下的分发 ZIP，启动其中的 `Icon Kiln.app` 并核对资源。 |
| 工作台 | 按[界面走查](Docs/DESIGN.md#工作台界面走查)在原生应用验证受影响的操作、双语文案、键盘、VoiceOver 和窄窗口。首次使用者应能判断哪些设置影响导出。 |
| 导入、处理、导出 | 运行 `swift test` 并复验 PNG 透明度基线。从打包应用打开样本并导出，用可读取相应格式的独立工具解码，核对文件名、尺寸、透明度和小尺寸可读性。 |
| PNG 透明度基线 | 在打包应用打开含[透明色块](Tests/fixtures/alpha-bands.png)的[旧项目](Tests/fixtures/alpha-bands-v1.iconkiln)，导出 128 px。`node Scripts/CheckNativePNG.mjs "$run/alpha-128.png"` 应得到 Alpha 采样 0、0、128、255。 |
| 经典格式或项目读写 | 从解压的应用导入照片、编辑、保存项目、清除、重开并导出。`node Scripts/CheckClassicExports.mjs "$run"` 核对 PNG 逐像素还原和 ICNS、iconset 各十档输出。格式变更再验[新旧版互读](#文件生命周期)。 |
| Mac 应用图标导入 | 交叉检查独立图标文件、同时声明命名资源和独立文件的异形图标、标准圆角图标、Finder 自定义图标。覆盖自动贴合开关、拖放与打开面板、切换模版、重开项目。分开核对原始图层、贴合前景与最终渲染，区分素材底色和系统底板。 |
| Mac 应用图标恢复 | 只对验收目录中的可写测试应用副本操作。先记录默认图标和自定义图标，导入后替换或删光图层，保存并重开。分别确认恢复默认图标会清除自定义标记，恢复导入图标会使用首次快照。核对取消、目标不匹配、确认期间目标改变和损坏备份，确认应用包内的 `Contents` 与画布不变。 |
| 应用图标静态输出 | 用打包应用导出 ICNS，独立解码并与 PNG、iconset 逐档比较主体尺寸和透明边距。以本机 Finder 系统图标为参照，在临时副本上核对应用效果。 |
| iOS / iPadOS AppIcon | 从解压的 Mac 应用导出分层 ZIP、静态资源目录 ZIP 和默认 PNG，按[构建与验收](Docs/BUILDING.md#ios-与-ipados-应用图标)运行 `bash Scripts/CheckIOSExports.sh "$run"`。分开验证系统渲染与无蒙版静态原图，核对透明度、灰度、平台切换和 Mac 外边距。保存并重开项目，核对 iOS 参数和两项亮度，重置后用 1.0.6 复核兼容副本。iPhone 和 iPad 的编译、模拟器和真机结果分别记录。 |
| 分层 ZIP | `bash Scripts/CheckLayeredExports.sh "$run"` 核对两份 ZIP、六张渲染图和编译结果。按下文复核 Composer 编辑、保存与重开，分别记录编辑画布和编译后图标的尺寸。 |
| 批量处理 | 混合重名和损坏输入，保存成功项，修复失败项并重试。`node Scripts/CheckBatchExports.mjs "$run"` 应确认原两项像素不变，新增一项。复核取消、额度提示和未保存提醒。 |

### 本地测试版

- 每次完成应用开发后，用本次验收通过的构建直接覆盖 `dist/macos/Icon Kiln.app`，同步替换同目录的 `icon-kiln-macos-arm64.zip` 和 `icon-kiln-macos-arm64.zip.sha256`。始终只保留这一套测试版，不按版本、构建号或验收批次另存。正式安装的应用和正式发布归档单独保留。
- 替换前正常退出旧测试版。若有未保存的改动，等用户处理后再替换，禁止强制退出或代选放弃。用 `bash Scripts/CheckMacOSPackage.sh dist/macos` 复核打包结果，从固定路径启动，确认运行路径、版本和构建号。交付时附上该路径和构建号。
- 验收时解压或在临时工作区构建的测试副本，用完即清理。保留样本、截图、日志和校验记录，避免在验收目录中留下可误开的测试版。

### 本地验收归档

在仓库根目录运行 `run=$(node Scripts/NewTestRun.mjs classic)`，将 `classic` 换成本次用途。`$run` 是新目录 `test-results/test-results-<目标版本>/<用途>-<运行标识>/` 的绝对路径，用于保存样本、截图和日志。测试包和验收结果仅存本机，分别用已忽略的 `dist/` 和 `test-results/`。仓库、构建日志和验收产物仅用可公开的样本，回归图案使用原创素材。

当前目标版本以[目录脚本](Scripts/NewTestRun.mjs)为准。正式发布后推进一个补丁版本。若发布版本调整，先将本周期目录改为实际版本，再推进脚本。保留历史运行原名。

### 文件与目录命名

- kebab-case 用于普通目录、工作流、测试素材、参照图、`Docs/` 以外的专题文档、分发 ZIP 和验收目录，如 `Tests/fixtures/alpha-bands.png`、`icon-kiln-macos-arm64.zip`。
- PascalCase 用于 Swift 模块、源码、测试、命名工程和基准包，以及 `Scripts/` 和 `Experiments/AppleIcon/` 的目录与脚本。模块同 target 名，Swift 文件同主要类型名。例见 `Scripts/CheckChangelog.test.mjs`、`IconProbe.xcodeproj`。
- Finder 名为 `Icon Kiln.app`，可执行文件和 Swift 产品名为 `IconKiln`。仓库入口与规范沿用约定全名，子目录入口用 `README.md`，根目录的英文文档统一加 `_EN` 后缀，如 `README_EN.md` 和 `CHANGELOG_EN.md`。
- `Docs/` 内的 Markdown 文件主名全大写，单词之间用下划线，英文版加 `_EN`，扩展名保留 `.md`，如 `USER_GUIDE_EN.md`。子目录与自制资源的主名用 PascalCase，如 `Docs/Images/EditorZh.jpg`。第三方资源保留原名。
- 保留工具路径、清单、原生包结构、生成文件和缓存的原名，以及扩展名、测试标记、架构和随机后缀的拼写。路径大小写须精确匹配。

### 文档随行为更新

- [中文 README](README.md) 与[英文 README](README_EN.md)、[中文变更日志](CHANGELOG.md)与[英文变更日志](CHANGELOG_EN.md)、[中文工程记录](Docs/DEVELOPMENT_LOG.md)与[英文工程记录](Docs/DEVELOPMENT_LOG_EN.md)分别成对维护。[文档索引](Docs/README.md)、[使用指南](Docs/USER_GUIDE.md)和[构建与验收](Docs/BUILDING.md)也按此规则维护。每一对在同一提交中同步，页首可切换语言。变更日志和同语言的工程记录在页首互链。两版可独立使用，命令、路径、版本、限制、结果和待验范围一致。引用界面时保留实际标签，按需加译名。
- 功能、启动、打包、导入限制、文件生命周期或导出步骤变化时，同步说明怎样操作、怎样判断成功。交互、布局和反馈写入 [设计规范](Docs/DESIGN.md)。长期实验或测量单独成文，记录样本、环境、工具版本、命令和结果，区分实测与推断。从 README 或里程碑及对应 PR 链入。
- 增删、移动、重命名文件或改变职责时，同步[中文文件树](Docs/README.md#仓库结构)和[英文文件树](Docs/README_EN.md#repository-structure)。逐项覆盖 Git 跟踪的文件和父目录，用对应语言写用途，空格对齐所有 `#`，最长路径后仍留空隙。新增文件先加入索引，再运行 `npm run check:readme`。[CI](.github/workflows/readme-tree.yml) 检查路径、大小写、层级、非空说明和对齐，审阅时对照源码核实用途。
- 在仓库根目录运行 `npm run check:docs`，检查所有已跟踪 Markdown 中的本地链接、图片和章节锚点。检查按 Git 路径区分大小写，包括内嵌 HTML 中的 `href` 和 `src`。
- GitHub About 先中文后英文，只描述已交付功能。修改后从 GitHub 读回核对。

### 本地 Git 提交

每个里程碑或补丁版本使用独立分支。每完成并验证一项独立改动，立即本地提交，再继续下一项。同一会话保留各项独立提交，全部通过本地验收后一起推送并向 `main` 创建 PR。

提交、PR 和合并提交均用同一行双语标题，如「保留 PNG 透明度 / Preserve PNG transparency」。正文按语言分成完整段落，命令和日志可共用。

### Changelog 条目验收

**变更日志按正式版本写，工程记录按独立改动写。** 影响用户操作、兼容性、平台支持或源码构建方式的重要变化，两处都要写。文档整理、测试归档和常规 CI 维护只补工程记录。

#### 变更日志

参考 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)。先在「未发布 / Unreleased」中写清操作、效果和必要限制。同一功能多次迭代，合并成用户最终看到的变化。「修复」只收录已发布版本中存在的问题。未发布区可暂时留空，不预填下一版本号或计划。

- 二级标题依次为 `## [未发布](比较链接)` 和 `## [X.Y.Z](比较链接) - YYYY-MM-DD`。按版本号从新到旧，日期填首次发布日期。未发布区链接到 `compare/v最新版...main`，正式版链接到 `compare/v上一版...v本版`，首版链接到 `tree/v1.0.0`。使用本仓库的完整 GitHub 地址。
- 每个正式版本标题下另起一段写构建号，依次链接该版本的 GitHub Release 和同语言的工程记录标题。参照 [1.0.6 中文版](CHANGELOG.md#106---2026-12-22)与[英文版](CHANGELOG_EN.md#106---2026-12-22)。同版本重发时保留首发日期，更新构建号，在对应分类写明重发日期、原构建与新构建的提交链接、修复和升级方法。
- 发布后若另有下载、升级或回退的验收记录，在「工程记录」后附上「发布后复核 / Post-release checks」链接。两种语言须指向同一项复核。复核只覆盖旧构建时，在链接文字中注明构建号。
- 三级标题依次为「新增 / Added」「变更 / Changed」「弃用 / Deprecated」「移除 / Removed」「修复 / Fixed」「安全 / Security」「兼容与迁移 / Compatibility and migration」。省略空分类，每项变化用一个无序列表项。中英文版本、日期、构建号、工程记录、分类、条目数和顺序须对应。
- 发布前将「未发布」中的交付内容移入新版本，保留未发布标题，更新比较链接。核对 [Info.plist](macos/Info.plist) 中的应用版本和构建号。项目格式单独说明，列出旧版能否打开及升级或回退步骤。

#### 工程记录

先提交实现，再用 `git rev-parse --short=7 <实现提交>` 取得至少七位的唯一小写前缀，用 `git rev-parse <实现提交>` 取得完整 SHA。在同一 PR 的后续提交中同步两份工程记录。每项独立改动一条，连续置顶，日期、顺序、实现 ID 和章节一致。保留已有标题、正文及顺序，后续补充或勘误另写条目并链接原记录。

二级标题写作 `## YYYY-MM-DD · 具体变化 · [短 ID](https://github.com/BlankC6874/icon-kiln/commit/完整SHA)`，仅给提交 ID 加链接。按以下顺序使用对应语言的三级标题。

1. **工作内容 / Changes**。写明用户操作或开发流程的变化，用相对于工程记录所在目录的链接指向实现、文档和新增的专题。
2. **验证 / Verification**。记录环境、命令或操作、可判断成败的结果和本次待验项。历史证据附日期与出处。
3. **兼容与迁移 / Compatibility and migration**。影响已有用户或部署时加入，说明项目包、API、配置默认值或导出格式的变化及所需操作。

#### 本地检查和 PR 链接

在包含完整历史和发布标签的仓库中，运行 `node --test Scripts/CheckChangelog.test.mjs` 复跑规则样例，运行 `node Scripts/CheckChangelog.mjs --local` 检查工作区四份日志的结构、双语对应关系、发布标签和提交链接。[CI](.github/workflows/changelog.yml) 在 PR 中还会核对历史记录、新增条目的仓库路径和中英文 PR 链接。合并到 `main` 后再检查一次四份日志。人工核对两种语言的含义、界面标签、发布日期和链接内容。

**新建 PR** 时，首版描述就要逐条链接本次新增的中英文工程记录。优先使用包含条目的日志提交完整 SHA，删除功能分支后仍能访问。更新 `origin/main` 后，在已提交日志的功能分支运行 `node Scripts/CheckChangelog.mjs --draft "$run/pr.md"`，核对本地 HEAD 与候选描述。

**更新已有 PR** 时，编辑描述和推送提交会分别触发检查。先补链接，再推送，草稿 PR 也一样。

1. 本地提交两份工程记录。在候选描述中保留现有条目链接，逐条补上新条目的中英文链接。变基或改标题时暂时保留新旧两套链接。
2. 从功能分支运行 `node Scripts/CheckChangelog.mjs --pr 42 --draft "$run/pr.md"`，将 `42` 和文件路径换成本次 PR 编号与候选描述。预检用同一份描述核对远端当前提交和本地 HEAD。缺少 Git 对象时先抓取相关分支。
3. 预检通过后先更新 GitHub 描述，再运行 `node Scripts/CheckChangelog.mjs --pr 42 && git push`。省略 `--draft` 才会读回线上描述。失败时按提交、文件和行号修正后复验。推送后清理过渡链接，核对最新提交的 CI 和两版链接。

### PR 合并验收

1. 两种语言各写明目的、验收入口、预期与实测结果、待验项及其影响。逐条链接已含完整标题的工程记录提交或功能分支上的 `Docs/DEVELOPMENT_LOG.md#条目锚点` 和 `Docs/DEVELOPMENT_LOG_EN.md#英文条目锚点`。变基改写实现提交后，同步更新两版标题和 PR 锚点。
2. 对照最终差异和提交历史，核实覆盖场景、验收证据、双语 README、变更日志、工程记录、设计和迁移说明。修复缺陷时交代触发条件与修复结果。后续提交改变行为时复跑相关检查并更新记录。
3. 适用的本地检查及已配置的 CI 全部通过、证据覆盖交付范围后合并。关键验收失败或待验时先修复复验，或缩小交付范围并同步实现与说明。填写双语合并标题和说明，核对 GitHub 最终提交消息。

## 产品范围

- 通过系统面板或拖放导入 PNG、JPEG、静态 SVG 和 Mac 应用（`.app`）。保留原图和参数，支持图层、裁切、变换、留白、背景、文字与 Emoji、撤销和重做。文件操作限于用户选择的素材、项目、保存位置和确认过的恢复目标。成品由用户在 Finder 应用。恢复应用图标仅处理用户在系统面板中选择并确认的目标，写入前复核应用身份和当前状态。禁止根据项目中的路径自动定位或改写应用，禁止扫描文件夹或改写包内资源。
- [四类系统模版](README.md#编辑与保存)覆盖应用图标、文件夹、文档（含 DMG）和存储介质。新增类别前在打包应用的空画布核对系统原图，导入和清除后复核。同一系统文件夹的不同构图合用一张卡片。
- Image I/O 与 Core Graphics 在本机处理图像。预览和保存对应同一版成品。批量渲染限制并发、保留重名项，取消、失败和重试后均可继续。过期结果不得覆盖新编辑或剪贴板。
- 优先完善 Apple 平台的应用图标制作。1.0.7 先做 iOS / iPadOS AppIcon 的预览与 Xcode 资源导出，同时保持 Mac 工作流兼容。后续依次考虑 Apple Watch 图标、材质与外观控制、图层编辑、抠图和更多模版。网站 favicon 留待后续评估，Windows ICO 暂不列入正式功能计划。旧 Web 版保存在 Git 历史。

## 文件生命周期

- 首次导入先限制字节，再核对真实格式和解码像素。静态 SVG 限制脚本、元素和外部资源。`.iconkiln` 是有大小上限的单文件二进制属性列表。若引入压缩包，还须限制解压路径、成员数与解压体积。
- 清除有改动的画布、打开另一项目、关闭主窗口、退出或丢弃未保存的批量成功项前，提供保存、放弃和取消。退出先处理批量或文字面板。取消或失败保留数据及撤销记录。导出成品不会将项目标为已保存。
- [项目版本](Sources/IconKilnCore/IconProject.swift)按作品所需功能选择。选用 iOS / iPadOS 或仍保留非默认 iOS 参数时写 v7。切回 macOS 并重置 iOS 设置后，按其余内容选择 v1 至 v6。选用自适应文档或保留扩展名标签时写 v6。其余项目有锁定图层时写 v5，有隐藏图层或透明裁边且未锁定时写 v4。其余项目中，含[应用图标备份](Sources/IconKilnCore/AppIconBackup.swift)写 v3，即使删光图层也要保留首次备份。无备份的 DMG、新盘面对齐、贴合图层或明确无色背景写 v2，其余写 v1。改格式时用新版读取或迁移上版便携项目包，再用旧版读回兼容项目。两次都核对构图，并确认旧版拒绝无法还原的新格式。

## macOS 26 / 27 兼容性

- 应用图标保留源图层，最终蒙版交给系统。其他模版沿用各自合成规则。只有 Apple 工具已渲染当前作品才能标作「Apple 渲染」，近似结果标为「近似预览」。应用图标的静态导出和拷贝需要当前 Apple 渲染，两种分层 ZIP 可在预览不可用时导出。
- [Apple 实验](Experiments/AppleIcon/README.md)维护透明 Logo、满幅照片和重叠 SVG 的尺寸、颜色、透明度、顺序及预期构图。以 Composer 基准限定 `.icon` 字段。目前 1024 × 1024 设计使用一组有序图层，深色和单色由系统派生。新增字段逐项经 Composer 打开、改色、保存、重开、Xcode 编译验证。
- 记录系统、工具版本、路径、可用参数和输出版本。用相同输入运行 `ictool --design-generation`，对照 26、27 的 Default、Dark、Mono，检查 27 折射与高光、26 回退、透明和着色背景上的单色可读性。另在两套实际系统检查编译后应用的 Dock 与 Finder，缺失环境标为待验。工具升级破坏兼容性时，仅暂停受影响的导出，在[矩阵](Experiments/AppleIcon/README.md#观察矩阵)注明，复验通过再开放。

## 运行与分发

[macOS CI](.github/workflows/macos.yml) 在 macOS 15 和 26 运行完整 Swift 测试并校验打包。构建环境、图标渲染世代与实机覆盖分别留证。正式包随附所需资源，发布前验证干净构建、[安装、升级和回滚](README.md#安装更新与回退)、签名与公证方案、[GPL-3.0-only](LICENSE) 及[第三方归属](NOTICE.md)。

### GitHub Release 发布规范

- 正式发布从合并后通过 `main` CI 的已核实提交建标签并构建。核对版本、构建号、架构、最低系统、实测平台、签名和公证状态。上传应用 ZIP、源码 ZIP 及各自的 SHA-256 文件。从 GitHub 下载四个附件，核对哈希、标签和源码对应关系。
- 标题仅含软件名和版本号，如 `Icon Kiln 1.0.2`。首行固定为 `## 发布说明/Release Notes`。正文先中文后英文，中间单独一行 `---`，上下各留一空行，之后直接写英文。根据两份变更日志按用户问题合并相关改动，说明可见变化及升级操作。发布后核对双语日志中的日期、构建号、版本对比和下载链接，把验收结果写入工程记录。

## 实施顺序

首版 M0–M5 验收记录，后续改动按上方范围选择检查。

| 阶段 | 验收依据 |
| --- | --- |
| M0 本机导入到保存 | 解压应用，验证 PNG 导入、等比缩放、预览、导出和清除。独立解码核对尺寸、透明度，检查原图留存与错误提示。 |
| M1 Apple 技术验证 | [三组样本](Experiments/AppleIcon/README.md)生成、解压、Composer 回读、Xcode 编译及世代对照。 |
| M2 经典格式 | 打包应用完成模版、图层与撤销操作，独立核对 PNG、ICNS、iconset，重开项目保持构图。 |
| M3 分层图标 | 导入多层素材，导出可编辑的 `AppIcon.icon` 和带顺序、参数的素材 ZIP，复验 M1 编辑与编译。 |
| M4 批量与可访问性 | 验证重名、取消、部分失败重试、额度提示、键盘、VoiceOver、窄窗口和重启续作。 |
| M5 正式分发 | 核实构建、安装、升级、回滚、构建指南中的样例、兼容矩阵和许可，发布安装包、源码及校验值。 |

## 一手资料

[Apple 制作与验证指南](https://developer.apple.com/documentation/xcode/creating-your-app-icon-using-icon-composer) · [Icon Composer 材质与外观](https://developer.apple.com/icon-composer/) · [Image2Icon 功能参考](https://img2icnsapp.com/)
