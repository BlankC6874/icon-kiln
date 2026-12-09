# Icon Kiln

简体中文 · [English](README_en.md) · [变更日志](CHANGELOG.md)

Icon Kiln 是离线运行的原生 macOS 图标编辑器。可编辑图层、保存项目、批量导出 PNG、ICNS、iconset 或可在 Icon Composer 中编辑的分层应用图标。

## 安装、更新与回退

从 [GitHub Releases](https://github.com/BlankC6874/icon-kiln/releases) 下载同一版本的 `icon-kiln-macos-arm64.zip` 和 `icon-kiln-macos-arm64.zip.sha256`。在下载目录运行以下命令，确认显示 `OK`，再解压并将 **Icon Kiln.app** 拖入「应用程序」。

```sh
shasum -a 256 -c icon-kiln-macos-arm64.zip.sha256
```

**分发包使用临时签名，未经 Apple 公证。** macOS 可能阻止首次启动。核对下载来源和校验值后，可按 [Apple 的首次打开说明](https://support.apple.com/zh-cn/102445)在「系统设置 → 隐私与安全性」确认是否允许这个应用。组织管理的 Mac 可能限制此操作。

首个发布包为 Apple Silicon（arm64），最低构建目标 macOS 14。实测为 macOS 27.2.1；macOS 26、最低系统及 Intel 实机仍待验。更新前保存 `.iconkiln` 项目并保留上一版 ZIP，退出应用后替换安装。回退时退出应用，用已核验的旧包替换，再打开备份项目。M2 项目 v1 可由 1.0.0 直接打开。

从 **Icon Kiln → 设置…**（⌘,）选择「跟随系统」、简体中文或 English。选择其他语言后，点语言说明下方的「立即重启」即可切换编辑器和系统菜单，也可稍后自行重开。要继续当前画布，请选「保存并重启…」，保存的项目会在重启后重新打开。点「立即检查」可查询本项目最新的 GitHub 正式版，也可开启「启动时检查更新」（默认关闭）。发现新版会提供发布页下载链接。编辑与导出均可离线使用。

## 编辑与保存

1. 点工具栏的 **打开…**（⌘O）选择图片或 Mac 应用（`.app`），也可直接从 Finder 拖入预览区。画布有图层时，此按钮显示为「添加图层…」；移除全部图层后恢复为「打开…」。导入应用时，Icon Kiln 优先保留 Finder 自定义图标。使用传统图标文件的应用会从包内读取原图，保留透明边缘，避开系统添加的灰色圆角底板。使用命名资源目录图标或无法读取独立原图时，采用 Finder 显示的图标。结果保存为一张独立的 1024 × 1024 PNG 图层；保存项目后，即使移动源应用也可继续编辑。旧项目若已保存带灰底的图层，可重新导入该应用以获取原图。每张图片成为单独的图层，原图会随编辑保留。单张最多 8 MiB、1600 万像素。静态 SVG 限 1 MiB，支持基本几何、路径、组、变换和纯色填充；含脚本、外部资源或其他不支持内容的 SVG 请先导成 PNG。
2. 「模版」在空画布时展示本机 macOS 的应用图标、文件夹、文档、系统盘和可移动介质（英文界面为 External Drive）原图，导入后显示当前图层的效果。新建项目默认选中文件夹，在「文件夹构图」中切换徽标、着色或封面。选择图层后可在预览中拖动，也可用滑块调整位置、缩放和不透明度。素材与画框宽高比不同时，可勾选「填满并裁切」以填满画框并裁掉超出的部分。两者宽高比相同时，选项置灰。将指针停在这一行即可看到原因，移开后提示收起。「移除左上角纯色」移除与左上角不透明像素颜色相同的不透明像素。「添加文字…」支持文字和 Emoji。图层列表顶部对应最前层。
3. 点顶栏药丸按钮的左侧撤销、右侧重做，也可用 ⌘Z 撤销、⇧⌘Z 重做，保留最近 12 步。⇧⌘S 保存 `.iconkiln` 项目，⌘O 或拖入项目可重新打开。项目 v1 在一个文件中保存原始素材、图层顺序、编辑参数和 PNG 尺寸，最多 16 层、素材合计 32 MiB。「清除画布」会清除当前作品和撤销记录，续作前请先保存项目。
4. 在窗口底部选择格式并点「导出…」（⌘S）。所有模版的 PNG 都按所选尺寸预览和保存，可选 64、128、256、512 或 1024 像素。切到 ICNS 或 iconset ZIP，画布显示 1024 像素的最大图像，导出包含 16、32、128、256、512 点各自的 1× 和 2× 版本。ZIP 内的 `Icon.iconset/` 使用标准文件名。切回 PNG 会恢复上次选择的尺寸。

**应用图标与文件夹预览。** 点「应用图标」制作应用图标，再在底栏选导出格式。在「应用程序」安装兼容的 Icon Composer 后，可对照 macOS 26、27 的默认、深色和单色外观。应用图标自动使用 Apple 渲染。画布有图层时，下方会出现「预览外观」。PNG、ICNS 和 iconset ZIP 保存当前样式与外观的 Apple 渲染。「应用图标 ZIP」和「分层素材 ZIP」使用 1024 × 1024 画布。前者保留一份适用于所有外观的可编辑 .icon，后者额外保留原始素材。切换导出格式会保留所选模版。调整参数时，画布和应用图标缩略图保留上一张 Apple 预览，新图完成后一起更新。若渲染失败，界面说明原因并提供「重试」；已有预览会标明是上次的结果。Finder 样式取本机系统文件夹底图，与当前图层静态合成；添加文字或 Emoji 图层即可制作徽标。封面模板按画框裁切图片。旧项目可直接打开，使用新模板保存的项目需用新版重新打开。

首次使用时，可从菜单栏选 **帮助 → Icon Kiln 帮助**。也可以在「帮助」菜单顶部的系统搜索框输入操作或格式名称，选中帮助主题后会打开对应步骤。「制作第一个文件夹图标」用同一张示例图对照徽标、着色和封面三种结果，再带你导出 PNG 和保存可续作的项目。「帮助」菜单也能直接打开图层与裁切、格式与尺寸、分层应用图标、批量制作或 Finder 换图标的指南。在帮助窗口搜索「不透明度」或「ICNS」可找到对应操作，点「阅读完整主题」可查看前后步骤。指南与示例随应用提供，可离线阅读。

点编辑器或批量导出面板左下角的问号，可以随时查看操作步骤。要在 Finder 中手动应用图标，可用「预览」打开导出的 PNG，选中并复制图像。选取目标应用、文件或文件夹，按 ⌘I，在「显示简介」窗口点选左上角小图标再粘贴。

## 从源码构建和检查

在装有 Xcode 或 Swift 5.9+ macOS 工具链的 Mac 上，从仓库根目录运行：

```sh
swift test
bash Scripts/PackageMacOS.sh
open "dist/macos/Icon Kiln.app"
```

脚本为本机架构生成 .app 和 ZIP，并校验签名。独立验收需 Node.js 22.18+。先运行 `npm ci` 和 `npm test`，再从解压的 ZIP 启动应用。

**经典格式验收。** 运行 `node Scripts/NewTestRun.mjs classic`，在输出的新目录保存本次结果。所有本地验收按目标发布版本归档，如 `test-results/test-results-1.0.1/`。打开[满幅照片](Experiments/AppleIcon/Samples/photo.png)，用系统文档模板导出 256 px 的 `original.png`。切换到文件夹模板，添加文字，撤销、重做，导出 `edited.png`。保存项目、清除画布、重新打开项目，依次导出 `restored.png`、`edited.icns` 和 `edited.zip`。运行以下命令核对编辑产生的变化、项目重开前后的逐像素一致性，以及两种多尺寸格式的十个成员。

```sh
node Scripts/CheckClassicExports.mjs "/验收目录"
```

**透明度与旧项目。** 从打包应用打开[旧版透明色块项目](Tests/fixtures/alpha-bands-v1.iconkiln)，以 128 px 导出。运行 `node Scripts/CheckNativePNG.mjs "/验收目录/alpha-128.png"`，应得到 128 × 128 和 Alpha 采样 0、0、128、255。

## 分层应用图标

依次导入[后景](Experiments/AppleIcon/Samples/back.svg)与[前景](Experiments/AppleIcon/Samples/front.svg)，选中「应用图标」模版，再在底部选择「应用图标 ZIP」。在检查器中用「样式」选择 macOS 26 或 27 的预览，点「背景」设置底色，用「边缘留白（适用所有图层）」调整四周留白。为前景打开「图标图层着色」，保存为 `app-icon.zip`。再选「分层素材 ZIP」，保存为 `icon-layers.zip`。经典模板和透明背景用于静态格式。分层画布有独立的系统渐变背景，深色和单色外观由系统派生，可在画布下方切换「预览外观」查看效果。

解压第一份得到可在 Icon Composer 编辑的 `AppIcon.icon`。一组内按前到后排列图层。未变换的 1024 方形 SVG 保留为矢量；位移、缩放、裁切、透明度、文字及其他尺寸的素材分别绘入独立的 1024 像素透明 PNG。图层填色和背景保留为 Composer 参数。第二份 ZIP 含相同顺序的素材、原始输入及记录变换的 `layers.json`。

从仓库根目录运行 `bash Scripts/CheckLayeredExports.sh "/验收目录"`，核对两份示例导出、六张渲染图和 Xcode 编译。在生成的示例工程中用 Icon Composer 打开图标，将前景填充从 Solid 切回 Automatic，保存、重开并按 [Apple 工具链实验](Experiments/AppleIcon/README.md#原生编辑与编译)重新编译。26/27 渲染世代与真实系统的覆盖范围见[兼容矩阵](Experiments/AppleIcon/README.md#观察矩阵)。

## 批量导出

设置好画布、图层和导出格式后按 ⇧⌘B。选择 1 至 32 项图片或 Mac 应用，每项替换最底部的图像层，沿用其变换并保留其他图层；空画布会为每项新建一层。队列逐项处理，成品合计最多 256 MiB。同名文件依次追加 `-2`、`-3`。可取消剩余任务、只重试失败或取消项，或把已完成项存为一个含 `Icons/` 的 ZIP。修复原文件后在同一窗口重试即可。关闭窗口会释放本批临时成品。保存画布项目可在下次打开时恢复模板。

主窗口的「文件」菜单提供「添加图层…」（⌘O，也可打开项目）、「添加文字图层…」（⌥⌘N）和「删除所选图层」（⌘⌫，可用 ⌘Z 撤销），以及保存项目（⇧⌘S）、导出（⌘S）和批量导出（⇧⌘B）。「编辑」菜单中，⌥⌘↑、⌥⌘↓ 选择上一层或下一层，⌥⌘←、⌥⌘→ 将所选图层水平微调一个画布像素。批量窗口中 ⌘O 选择素材、Esc 取消处理中队列或关闭窗口、⌘S 保存成功项。列表给出每项的输出名、状态和失败原因，VoiceOver 用户可从列表查看结果。

**复核部分失败和重试。** 使用 256 px PNG、文件夹模板。把仓库透明色块另存为 `logo.png`，把前景 SVG 另存为 `logo.svg`，再创建内容为纯文本的 `repair.png`。三项一起处理，将成功项保存为 `partial.zip`。用透明色块替换损坏文件并重试，将结果保存为 `complete.zip`。运行 `node Scripts/CheckBatchExports.mjs "/验收目录"` 验证重名处理、尺寸和重试前后的像素。

## 从 Web 原型迁移

在本机应用中选择原 PNG 文件即可继续制作。旧网页的临时预览、下载链接和会话凭据已失效。

## 仓库结构

下列路径随源码分发。本机打包结果位于 `dist/macos/`，验收记录位于 `test-results/`。在仓库根目录运行 `npm ci` 和 `npm run check:readme`，可复跑 CI 对两份结构树的检查。

```text
icon-kiln/                                  # Icon Kiln 仓库根目录
├── .github/                                # GitHub 自动化配置
│   └── workflows/                          # PR 和主分支的持续集成任务
│       ├── changelog.yml                   # 校验变更日志及 PR 中的条目链接
│       ├── macos.yml                       # 在 macOS 上运行原生测试并构建分发包
│       └── readme-tree.yml                 # 检查两份 README 的路径、资源说明和对齐
├── Experiments/                            # 可复跑的技术验证项目
│   └── AppleIcon/                          # 用 Apple 工具生成、渲染和编译分层图标
│       ├── IconProbe/                      # 加载实验图标的示例应用源码
│       │   └── IconProbe.swift             # 示例应用入口和启动确认窗口
│       ├── IconProbe.xcodeproj/            # 用于编译示例应用及图标资源的 Xcode 工程
│       │   └── project.pbxproj             # 示例 target、资源编译和构建设置
│       ├── Reference/                      # Icon Composer 基准包与渲染参照图
│       │   ├── ComposerBaseline.icon/      # 在 Icon Composer 中创建的双层基准图标
│       │   │   ├── Assets/                 # 基准图标实际引用的矢量图层
│       │   │   │   ├── back.svg            # 基准图标的青色圆角矩形后景
│       │   │   │   └── front.svg           # 基准图标的橙色圆形前景
│       │   │   └── icon.json               # 基准包的背景、图层顺序、材质和平台设置
│       │   ├── layered.png                 # 层叠 SVG 在两代系统渲染器中的外观对照
│       │   ├── logo.png                    # 透明 Logo 在两代系统渲染器中的外观对照
│       │   └── photo.png                   # 满幅照片在两代系统渲染器中的外观对照
│       ├── Samples/                        # 生成示例和验收导出时使用的原始素材
│       │   ├── back.svg                    # 层叠实验的青色矩形后景输入
│       │   ├── front.svg                   # 层叠实验的橙色圆形前景输入
│       │   ├── logo.png                    # 透明 Logo 样本，也是打包应用图标的源图
│       │   └── photo.png                   # 用于满幅裁切和构图验收的陶碗照片
│       ├── CheckRenders.mjs                # 解码 18 张渲染图，核对透明度、图层顺序和世代差异
│       ├── Generate.ts                     # 从基准包和样本生成三套图标 ZIP 与示例工程
│       ├── README.md                       # 实验复跑步骤、已验证字段和兼容矩阵
│       └── Verify.sh                       # 调用 ictool 渲染外观，编译示例并运行像素检查
├── macos/                                  # 组装原生应用包所需的资源
│   └── Info.plist                          # 应用标识、版本、最低系统及项目文件类型声明
├── Scripts/                                # 打包、独立验收和变更日志工具
│   ├── CheckBatchExports.mjs               # 比对批量重试前后的 ZIP、输出命名和像素
│   ├── CheckChangelog.mjs                  # 校验变更条目与 PR 描述中的链接
│   ├── CheckChangelog.test.mjs             # 变更日志格式、路径与链接的正反例
│   ├── CheckClassicExports.mjs             # 核对项目重开后的 PNG 及 ICNS、iconset 的十种尺寸
│   ├── CheckLayeredExports.sh              # 检查分层导出包、Apple 渲染结果和示例编译
│   ├── CheckMacOSPackage.sh                # 核验分发 ZIP 的校验和、签名、架构和随包资源
│   ├── CheckNativePNG.mjs                  # 独立解码 128 像素透明色块并抽样 Alpha
│   ├── CheckReadmeTree.mjs                 # 按 Git 路径核对双语结构树、说明和列宽
│   ├── CheckReadmeTree.test.mjs            # 覆盖漏项、错路径、空说明和错列等情况
│   ├── NewTestRun.mjs                      # 在目标版本下为本次验收创建独立目录
│   └── PackageMacOS.sh                     # 构建、临时签名并生成 macOS 应用 ZIP 与校验文件
├── Sources/                                # 原生应用及共享图像处理源码
│   ├── IconKiln/                           # macOS 工作台界面与会话状态
│   │   ├── AppSettings.swift               # 语言偏好、设置窗口和正式版本检查
│   │   ├── BatchSession.swift              # 管理批量队列、取消、重试和结果保存
│   │   ├── BatchView.swift                 # 批量素材选择、逐项状态和保存界面
│   │   ├── EditorSession.swift             # 管理导入、图层编辑、预览、撤销及保存
│   │   ├── FolderLayoutExamples.swift      # 用本机文件夹底图渲染帮助中的三种构图示例
│   │   ├── HelpGuide.swift                 # 提供帮助菜单、主题导航与离线搜索窗口
│   │   ├── HelpMenuSearch.swift            # 将指南的主题和操作接入 macOS 帮助菜单搜索
│   │   ├── HelpTopic.swift                 # 组织中英文新手操作步骤和预期结果
│   │   ├── IconKilnApp.swift               # 应用入口、菜单、工作台画布和检查器
│   │   └── TemplateBrowser.swift           # 显示可选择的当前素材模板缩略图
│   └── IconKilnCore/                       # 供应用和测试共用的项目、渲染及导出模块
│       ├── Resources/                      # 随应用分发的本地化文本
│       │   ├── en.lproj/                   # 英文资源
│       │   │   └── Localizable.strings     # 英文界面及状态提示
│       │   └── zh-Hans.lproj/              # 简体中文资源
│       │       └── Localizable.strings     # 简体中文界面及状态提示
│       ├── AppleIconPreview.swift          # 调用 Icon Composer 渲染当前分层作品
│       ├── Artwork.swift                   # 解码素材、清除纯色背景并合成模板和图层
│       ├── BatchExport.swift               # 规划批量文件名、替换模板素材并归档成品
│       ├── ClassicExport.swift             # 编码 PNG、ICNS 和标准 iconset ZIP
│       ├── ExportFormat.swift              # 定义导出格式并分派到对应编码器
│       ├── IconProject.swift               # 定义画布和图层，校验、保存及恢复项目
│       ├── LayeredExport.swift             # 写入 Icon Composer 图标包与分层素材包
│       ├── Localization.swift              # 从应用或 SwiftPM 资源中读取译文
│       ├── PNGIcon.swift                   # 检查 PNG 输入并按支持的尺寸渲染图标
│       ├── StaticSVG.swift                 # 解析静态 SVG 并限制元素、属性与外部引用
│       ├── SystemIcon.swift                # 从本机 macOS 读取各类模板的原始图标
│       └── TemplateArtwork.swift           # 合成系统底图并还原旧项目的模板构图
├── Tests/                                  # 原生回归测试及其固定输入
│   ├── fixtures/                           # 用于可重复测试的固定素材
│   │   ├── alpha-bands-v1.iconkiln         # 用于原图构图兼容性验收的旧版项目
│   │   └── alpha-bands.png                 # 含全透明、半透明与不透明区域的 PNG 色块
│   └── IconKilnCoreTests/                  # 共享图像模块的 XCTest 测试集
│       ├── BatchExportTests.swift          # 验证批量排序、重名、数量限制与部分重试
│       ├── IconProjectTests.swift          # 验证项目往返、素材导入、编辑与小尺寸图标
│       ├── LayeredExportTests.swift        # 核对分层包中的变换素材与原图
│       └── PNGIconTests.swift              # 检查各尺寸的透明度及非法或超限输入
├── .gitignore                              # 排除本机依赖、构建产物和验收记录
├── AGENTS.md                               # 开发规范、里程碑和验收要求
├── CHANGELOG.md                            # 中文版变更、验证与迁移记录
├── CHANGELOG_en.md                         # 英文版变更、验证与迁移记录
├── DESIGN.md                               # 原生工作台的布局、交互与可访问性约定
├── LICENSE                                 # GPL-3.0-only 许可证全文
├── NOTICE.md                               # 素材来源和第三方依赖归属
├── package-lock.json                       # 锁定 Node 验收工具的依赖版本
├── package.json                            # 声明 Node 工具依赖、版本要求和 npm 测试入口
├── Package.swift                           # SwiftPM 模块、可执行产品、测试与部署目标
├── README.md                               # 中文安装、编辑、导出与构建指南
└── README_en.md                            # 英文安装、编辑、导出与构建指南
```

## 许可证与源码

按 [GPL-3.0-only](LICENSE) 分发。每个正式版本随附同标签的源码和构建脚本，素材与依赖归属见 [NOTICE.md](NOTICE.md)。上述源码命令生成本机架构的应用、ZIP 和校验文件。维护者可运行 `bash Scripts/CheckMacOSPackage.sh dist/macos` 独立复核归档内的签名、架构、版本、图标和许可证。
