# Icon Kiln 文档

简体中文 · [English](README_EN.md) · [项目首页](../README.md)

- [使用指南](USER_GUIDE.md)介绍图层编辑、[iPhone 和 iPad 应用图标](USER_GUIDE.md#为-iphone-和-ipad-制作-appicon)、图标导出、应用图标恢复和[项目兼容与回退](USER_GUIDE.md#项目兼容与回退)。
- [变更日志](../CHANGELOG.md)按版本列出变化。[工程记录](DEVELOPMENT_LOG.md)按提交记录实现、验收结果和历史 PR。
- [构建与验收](BUILDING.md)提供打包命令和测试样本。[Apple 图标实验](../Experiments/AppleIcon/README.md)记录分层图标在不同渲染工具中的表现。
- [贡献指南](../CONTRIBUTING.md)介绍如何从 fork 提交改动、运行测试和创建 PR。
- [设计规范](DESIGN.md)说明工作台布局、交互和可访问性要求。[开发与发布约定](../AGENTS.md)列出各类改动的验收要求和发布流程。

## 仓库结构

<details>
<summary>查看完整文件树</summary>

下列路径随源码分发。本机打包结果位于 `dist/macos/`，验收记录位于 `test-results/`。在仓库根目录运行 `npm ci` 和 `npm run check:readme`，可按 CI 的规则检查两份文件树。

```text
icon-kiln/                                  # Icon Kiln 仓库根目录
├── .github/                                # GitHub 自动化配置
│   └── workflows/                          # PR 和主分支的持续集成任务
│       ├── changelog.yml                   # 校验双语变更日志、工程记录和 PR 链接
│       ├── macos.yml                       # 在 macOS 15 和 26 的 Apple 芯片环境运行测试并校验应用包
│       └── readme-tree.yml                 # 检查双语文件树、文档链接、图片路径和章节锚点
├── Docs/                                   # 使用指南、构建说明、设计规范、工程记录与截图
│   ├── Images/                             # 发行首页所用的工作台截图
│   │   ├── EditorEn.jpg                    # 英文工作台中的 iOS 应用图标示例
│   │   └── EditorZh.jpg                    # 简体中文工作台中的 iOS 应用图标示例
│   ├── BUILDING.md                         # 中文构建、打包与验收步骤
│   ├── BUILDING_EN.md                      # 英文构建、打包与验收步骤
│   ├── DESIGN.md                           # 原生工作台的布局、交互与可访问性约定
│   ├── DEVELOPMENT_LOG.md                  # 中文实现、验收记录与历史 PR 索引
│   ├── DEVELOPMENT_LOG_EN.md               # 英文实现、验收记录与历史 PR 索引
│   ├── README.md                           # 中文文档索引和完整仓库文件树
│   ├── README_EN.md                        # 英文文档索引和完整仓库文件树
│   ├── USER_GUIDE.md                       # 中文编辑、导出和项目兼容指南
│   └── USER_GUIDE_EN.md                    # 英文编辑、导出和项目兼容指南
├── Experiments/                            # 可复跑的技术验证项目
│   └── AppleIcon/                          # 用 Apple 工具生成、渲染和编译分层图标
│       ├── IOSProbe/                       # 验证分层和静态图标的 iPhone 与 iPad 示例
│       │   └── IOSProbe.swift              # iOS 示例应用入口
│       ├── IOSProbe.xcodeproj/             # 供两种图标分别编译的 iOS 工程
│       │   └── project.pbxproj             # iPhone 和 iPad 构建设置及图标资源名称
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
│       │   ├── logo.png                    # 用于透明度与分层渲染对照的 Logo 样本
│       │   └── photo.png                   # 用于满幅裁切和构图验收的陶碗照片
│       ├── CheckRenders.mjs                # 解码 18 张渲染图，核对透明度、图层顺序和世代差异
│       ├── Generate.ts                     # 从基准包和样本生成三套图标 ZIP 与示例工程
│       ├── README.md                       # 实验复跑步骤、已验证字段和兼容矩阵
│       └── Verify.sh                       # 调用 ictool 渲染外观，编译示例并运行像素检查
├── macos/                                  # 组装原生应用包所需的资源
│   ├── AppIcon.icon/                       # 分发应用图标的可编辑 Icon Composer 工程
│   │   ├── Assets/                         # 窑炉图标的原创矢量图层
│   │   │   ├── ember.svg                   # 窑内的火光
│   │   │   ├── kiln.svg                    # 窑炉的拱形轮廓
│   │   │   └── tile.svg                    # 带釉面的方砖
│   │   └── icon.json                       # 图标的背景、层序与玻璃材质参数
│   ├── app-icon.png                        # Apple 渲染的应用图标，用于 README 与经典图标
│   └── Info.plist                          # 应用标识、版本、最低系统及 Finder 项目关联
├── Scripts/                                # 打包、独立验收和变更日志工具
│   ├── CheckIconComposer/                  # 应用图标工具链的本机检查
│   │   └── CheckIconComposer.swift         # 调用工作台渲染样本，输出可用的工具路径和版本
│   ├── Changelog.mjs                       # 解析 Markdown 并核对两类双语日志的结构及链接
│   ├── CheckBatchExports.mjs               # 比对批量重试前后的 ZIP、输出命名和像素
│   ├── CheckChangelog.mjs                  # 在本地和 CI 中核对 Git 历史、构建号与 PR 链接
│   ├── CheckChangelog.test.mjs             # 测试历史迁移、版本顺序、双语条目与 PR 链接
│   ├── CheckClassicExports.mjs             # 核对项目重开后的 PNG 及 ICNS、iconset 的十种尺寸
│   ├── CheckDocs.mjs                       # 校验 Markdown 和 HTML 引用的仓库路径与章节锚点
│   ├── CheckDocs.test.mjs                  # 测试失效链接、大小写、图片、编码和重复标题
│   ├── CheckIOSExports.mjs                 # 独立解码 iOS 导出并检查编译后的资源
│   ├── CheckIOSExports.sh                  # 分别编译 iOS 分层图标和静态图标示例
│   ├── CheckLayeredExports.sh              # 检查分层导出包、Apple 渲染结果和示例编译
│   ├── CheckMacOSPackage.sh                # 核验 ZIP 校验和、签名、架构、项目关联、图标和随包资源
│   ├── CheckNativePNG.mjs                  # 独立解码 128 像素透明色块并抽样 Alpha
│   ├── CheckProjectIcon.swift              # 核对项目图标首帧、刷新结果及 Quick Look 对照
│   ├── CheckReadmeTree.mjs                 # 按 Git 路径核对双语结构树、说明和列宽
│   ├── CheckReadmeTree.test.mjs            # 覆盖漏项、错路径、空说明和错列等情况
│   ├── NewTestRun.mjs                      # 在目标版本下为本次验收创建独立目录
│   └── PackageMacOS.sh                     # 构建、临时签名并生成 macOS 应用 ZIP 与校验文件
├── Sources/                                # 原生应用及共享图像处理源码
│   ├── IconKiln/                           # macOS 工作台界面与会话状态
│   │   ├── AppIconRestoration.swift        # 确认目标应用身份，恢复默认图标或项目中的快照
│   │   ├── AppSettings.swift               # 语言、导入和预览偏好及正式版本检查
│   │   ├── BatchSession.swift              # 管理批量队列、预览读取、取消、重试和保存
│   │   ├── BatchView.swift                 # 批量素材选择、逐项状态、缩略图、放大预览和保存界面
│   │   ├── CompositionPresets.swift        # 管理本机构图预设与检查器菜单
│   │   ├── EditorSession.swift             # 管理导入、图层编辑、预览、撤销及保存
│   │   ├── ExportNames.swift               # 为项目、单项导出和批量 ZIP 建议文件名
│   │   ├── FolderLayoutExamples.swift      # 用本机文件夹底图对照构图、标志背景与留白
│   │   ├── HelpGuide.swift                 # 提供帮助菜单、主题导航与离线搜索窗口
│   │   ├── HelpMenuSearch.swift            # 将指南的主题和操作接入 macOS 帮助菜单搜索
│   │   ├── HelpTopic.swift                 # 组织中英文新手操作步骤和预期结果
│   │   ├── IOSAppIconEditor.swift          # 配置当前作品的 iOS 导出和外观预览
│   │   ├── IOSIconGallery.swift            # 在浅深背景上对照五种 iOS 场景示意尺寸
│   │   ├── IconKilnApp.swift               # 应用入口、Finder 打开请求、菜单、工作台画布和检查器
│   │   ├── LayerDrag.swift                 # 图层重排、居中、画布吸附和临时辅助线
│   │   ├── MultiSizePreview.swift          # 在棋盘格上逐档预览静态成品，支持切换倍率
│   │   ├── PercentageField.swift           # 百分比输入、键盘步进与单项重置
│   │   ├── RecentProjects.swift            # 记录最近项目的路径并区分同名项目
│   │   ├── TemplateBrowser.swift           # 显示可选择的当前素材模板缩略图
│   │   └── WindowAppearance.swift          # 窗口主题、明暗模式和设置页预览
│   └── IconKilnCore/                       # 供应用和测试共用的项目、渲染及导出模块
│       ├── Resources/                      # 随应用分发的本地化文本
│       │   ├── en.lproj/                   # 英文资源
│       │   │   └── Localizable.strings     # 英文界面及状态提示
│       │   └── zh-Hans.lproj/              # 简体中文资源
│       │       └── Localizable.strings     # 简体中文界面及状态提示
│       ├── AppIconBackup.swift             # 保存首次导入的图标和应用信息，核对尺寸与校验值
│       ├── AdaptiveDocument.swift          # 按点数绘制文档折角、图案区域和扩展名
│       ├── AppleIconPreview.swift          # 查找可用的 Icon Composer 并渲染当前分层作品
│       ├── Artwork.swift                   # 解码素材、还原旧项目的去色效果并合成模版和图层
│       ├── BatchExport.swift               # 规划批量文件名、替换模版素材、生成预览并归档成品
│       ├── ClassicExport.swift             # 编码 PNG、ICNS 和标准 iconset ZIP
│       ├── ExportFormat.swift              # 定义导出格式并分派到对应编码器
│       ├── IOSAppIcon.swift                # 生成不带系统蒙版的 iOS 静态图标和三种外观资源
│       ├── IconProject.swift               # 定义画布、图层和预设参数，校验、保存及恢复项目
│       ├── LayeredExport.swift             # 写入 Icon Composer 图标包与分层素材包
│       ├── Localization.swift              # 从应用或 SwiftPM 资源中读取译文
│       ├── PNGIcon.swift                   # 检查 PNG 输入并按支持的尺寸渲染图标
│       ├── StaticSVG.swift                 # 解析静态 SVG 并限制元素、属性与外部引用
│       ├── SystemIcon.swift                # 定义模版类别、对应样式并读取 Finder 原图
│       └── TemplateArtwork.swift           # 合成系统底图并还原旧项目的模板构图
├── Tests/                                  # 原生回归测试及其固定输入
│   ├── fixtures/                           # 用于可重复测试的固定素材
│   │   ├── alpha-bands-v1.iconkiln         # 用于原图构图兼容性验收的旧版项目
│   │   └── alpha-bands.png                 # 含全透明、半透明与不透明区域的 PNG 色块
│   ├── IconKilnCoreTests/                  # 共享图像模块的 XCTest 测试集
│   │   ├── AdaptiveDocumentTests.swift     # 核对折角遮挡、透明度和扩展名布局
│   │   ├── AdaptiveExportTests.swift       # 解码并比对两种多尺寸格式的十档图像
│   │   ├── BatchExportTests.swift          # 验证批量预览、重名、数量限制与部分重试
│   │   ├── IOSAppIconTests.swift           # 核对 iOS 图标尺寸、透明度、亮度和资源清单
│   │   ├── IOSPreviewTests.swift           # 核对 Apple 平台、外观和 Finder 外边距
│   │   ├── IconProjectTests.swift          # 验证项目往返、素材导入、编辑与小尺寸图标
│   │   ├── LayeredExportTests.swift        # 核对分层素材与 Apple 渲染异常恢复
│   │   └── PNGIconTests.swift              # 检查各尺寸的透明度及非法或超限输入
│   └── IconKilnTests/                      # 工作台会话和保存流程的回归测试
│       ├── AppIconRestorationTests.swift   # 用临时应用验证恢复效果、身份匹配与目标变更
│       ├── AppSettingsTests.swift          # 检查启动更新开关、离线重试和正式版本识别
│       ├── BatchSessionTests.swift         # 核对批量摘要、部分成功、重试与 ZIP 保存状态
│       ├── CompositionPresetsTests.swift   # 核对预设持久化、图层匹配、素材保留与撤销
│       └── EditorSessionTests.swift        # 核对保存保护、项目撤销记录和预览更新
├── .gitignore                              # 排除本机依赖、构建产物和验收记录
├── AGENTS.md                               # 开发规范、里程碑和验收要求
├── CHANGELOG.md                            # 按版本整理的中文变更与升级说明
├── CHANGELOG_EN.md                         # 按版本整理的英文变更与升级说明
├── CONTRIBUTING.md                         # 中文贡献指南，含本地检查和 PR 提交流程
├── CONTRIBUTING_EN.md                      # 英文贡献指南，含本地检查和 PR 提交流程
├── LICENSE                                 # GPL-3.0-only 许可证全文
├── NOTICE.md                               # 素材来源和第三方依赖归属
├── package-lock.json                       # 锁定 Node 验收工具的依赖版本
├── package.json                            # 声明 Node 工具依赖、版本要求和 npm 测试入口
├── Package.swift                           # SwiftPM 模块、可执行产品、测试与部署目标
├── README.md                               # 中文下载、安装和快速上手说明
└── README_EN.md                            # 英文下载、安装和快速上手说明
```

</details>
