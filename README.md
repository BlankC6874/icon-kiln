<p align="center"><img src="macos/app-icon.png" width="128" height="128" alt="Icon Kiln 应用图标"></p>

<h1 align="center">Icon Kiln</h1>

<p align="center">简体中文 · <a href="README_en.md">English</a> · <a href="CHANGELOG.md">变更日志</a></p>

把照片、透明标志或一组图层做成 Mac 图标。Icon Kiln 是面向 Apple 芯片 Mac 的原生图标编辑器，可以在本机为 Finder 文件夹做封面，也可以为 Xcode 制作能随系统外观变化的分层应用图标。

**[下载 1.0.4（构建 7）· Apple Silicon](https://github.com/BlankC6874/icon-kiln/releases/download/v1.0.4/icon-kiln-macos-arm64.zip)** · [发布说明、校验值与源码](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.4)

**当前源码为 1.0.5（构建 8）测试版，尚未发布。** 下文标注 1.0.5 的功能需从源码构建或使用本机测试包。上方下载仍为正式版 1.0.4。

![在 Icon Kiln 中用陶碗照片制作文件夹封面](docs/images/editor-zh.jpg)

## 安装、更新与回退

**1.0.4（构建 6）用户请手动更新。** 已发布的构建 6 和 7 都只比较版本号，构建 6 无法提示你升级到构建 7。要获得旁白修复，请保留旧版 ZIP，将新版 ZIP 和校验文件下载到同一个空文件夹。两版文件名相同，校验值不同。

1. 在发布页下载应用 ZIP 和同名的 `.sha256` 文件。在下载目录运行下方命令，看到 `OK` 后解压，将 **Icon Kiln.app** 拖入「应用程序」。
2. **正式包仅适用于搭载 Apple 芯片（arm64）的 Mac，最低系统要求为 macOS 14。** 已在 macOS 27.3 实机验收，macOS 14 和 26 实机待验。应用使用临时签名，未经 Apple 公证。若 macOS 阻止首次启动，核对来源和校验值后，可按系统说明在「隐私与安全性」中确认打开。[Apple 的首次打开说明](https://support.apple.com/zh-cn/102445)
3. 升级前，先备份项目和旧版 ZIP。按 ⌘Q 退出所有正在运行的 Icon Kiln，再用新版替换旧版。重新打开后，在「设置…」→「更新」核对当前运行版本为 1.0.4（构建 7）。旧项目会保留原有构图。需要回退时，请换回旧版并打开升级前的项目备份。

**项目兼容性。** 隐藏图层或自动裁除透明空边时使用 v4 格式，需要 Icon Kiln 1.0.4 或更新版本。旧项目中的图层默认可见。显示全部图层并恢复所有裁边层的原始范围后再另存，项目会按以下规则选择格式。含应用图标备份的项目使用 v3 格式，需要 Icon Kiln 1.0.4 或更新版本。若需回退到 1.0.3，导入应用前请另存一份旧项目。没有备份时，DMG 安装包、新的盘面对齐方式、自动贴合的应用图层或手选「无色」背景仍写 v2（需要 1.0.2 或更新版本），其余项目写 v1。

```sh
shasum -a 256 -c icon-kiln-macos-arm64.zip.sha256
```

## 编辑与保存

工作台右侧提供「应用图标」「文件夹」「文档」和「存储介质」四种模版。窗口较窄时，可在模版栏横向滚动查看后面的卡片。拖动分隔线可调整栏宽，向左最多到窗口中线。预览区位于左栏中央。

**做第一个文件夹图标。** 把一张照片拖进窗口，选「文件夹」，在「画布」的「样式」中从「徽标」切到「封面」，照片就会裁成铺在文件夹正面的横幅。选中照片后在「单一尺寸」下拖动可调整位置。选「换底色」后，点「文件夹颜色」可以更换文件夹底色，徽标颜色保持不变。

**为文档或 DMG 安装包做图标。** 选「文档」，在右侧「画布」的「样式」中选择「普通文档」或「DMG 安装包」。选择后者时，图片会叠在 Finder 的 `.dmg` 文件图标里的小硬盘上。之前保存的 DMG 项目会自动选中这个样式。

**为驱动器做图标。** 选「存储介质」，在「样式」中选择「系统盘」或「可移动介质」。素材默认对齐盘面正中央，底部的立体厚边不计入盘面高度。同一画布会分别记住文档和存储介质的样式。已有的磁盘项目会保留原构图。

| 想得到什么 | 在工作台怎么做 |
| --- | --- |
| 一张透明 PNG | 选择模版、调整图层，底部选 PNG 和 64、128、256、512 或 1024 px。预览与导出使用同一尺寸。 |
| Finder 用的多尺寸图标 | 选 ICNS 得到单个文件，选 iconset ZIP 得到十张标准命名的 PNG。两种格式都包含十张图像，尺寸从 16 到 1024 px，画布显示最大图像。 |
| 可在 Xcode 使用的分层图标 | 选「应用图标」，按从底到顶的顺序添加图层，导出「应用图标 ZIP」。解压后在 Icon Composer 打开 `AppIcon.icon`，也可将它加入 Xcode。 |
| 一套样式相同的图标 | 先摆好一张照片和文字或 Emoji，再点「批量导出…」。新素材会替换最底部的可见图像层（没有时新增底层），文字、上层图案和构图随整批保留。 |

### 编辑与预览

**管理图层。** 点图层右侧的眼睛可隐藏或显示。隐藏层仍在项目中，占用图层与素材额度，但预览、拷贝、批量和导出（包括两种分层 ZIP 的原始素材）都会跳过它。全部隐藏时，先显示一层才能预览和导出当前画布。选中图层按 ⌘D，在上方复制一层，显隐和参数随之复制，两层可以独立编辑。双击图层名称或按 ⇧⌘R 重命名，文字内容保持不变。也可从「编辑」菜单执行这些操作。

**调整图层顺序。** 最上面的图层显示在最前面。将图层拖到另一行，松开后移到该行原来的位置。也可以用「上移」「下移」逐层调整。按 ⌘Z 撤销整次拖动。

**自动裁除透明空边。** 选中 PNG 或静态 SVG，点「自动裁除透明空边」。图层按可见内容重新贴合画框，保留半透明边缘和内部空洞。全透明或没有空边时维持原样。点「恢复原始范围」或按 ⌘Z 可找回留白。替换已裁图层或用它批量导出时，每张新图都会重新测量。JPEG 和 Mac 应用不使用此功能，应用图标仍按导入设置贴合。旧项目若只保留了 PNG、没有记录它来自应用，则按普通图片处理。

**更换素材。** 选中图片层，点「替换素材…」，选择另一张图片或 Mac 应用。图层名称跟随新文件，顺序、缩放、位置、不透明度、裁切和着色设置都会保留。新素材比例不同时，请在预览中检查取景。按 ⌘Z 可以换回原图。

**直接输入百分比（1.0.5）。** 点滑块上方的数值，输入整数。缩放为 10%–400%，水平和垂直位置为 −100%–100%，不透明度为 0%–100%，全局边缘留白为 0%–40%。用 ↑ 或 ↓ 调整一个百分点，回车或移开焦点确认，Esc 取消。无效或越界的输入恢复原值。双击数值只重置该项，按 ⌘Z 一次撤销整次修改。

**居中（1.0.5）。** 从检查器或「编辑」菜单选择「水平居中」「垂直居中」或「完全居中」，缩放保持不变。拖动到模版素材框的中心附近时，对齐的轴会显示临时辅助线。按住 Option 可自由拖动，松手后辅助线消失。可用 ⌥⌘← 或 ⌥⌘→ 微调水平位置。

**重置位置与缩放。** 选中图片或文字层，点同名按钮即可居中并恢复 100% 缩放。裁切、着色、不透明度、边缘留白和其他图层保持不变。按 ⌘Z 可同时恢复原位置和缩放。

**按实际尺寸预览 PNG。** 在「文件夹」「文档」「存储介质」中选择 PNG，「单一尺寸」默认按所选尺寸显示，一个图像像素对应一个屏幕像素。调整窗口或拖动分隔线时，图标大小不变。放不下时可横向和纵向滚动查看，拖动图像仍可移动选中图层。在「设置…」→「预览」中取消勾选「按实际像素预览 PNG」，预览会立即随窗口缩放。应用会记住选择。此设置不影响「应用图标」、「多尺寸」、其他格式或导出文件。

**检查小图标。** 导入素材后，在画布上方的「预览视图」中选「多尺寸」，对照 16、32、64、128、256 px 的静态成品。所有模版的两种预览视图都用棋盘格表示透明区域。1× 时一个图像像素对应一个屏幕像素，也可放大到 2×、4× 检查边缘。选「单一尺寸」可回到画布拖动图层。预览视图和倍率不写入项目，也不影响导出。

### 保存项目与使用图标

**导出成品用 ⌘S，保存可续作的项目用 ⇧⌘S。** 项目保留原始素材、图层顺序和编辑参数。⌘O 可以打开素材或已有项目，⇧⌘Z 和 ⌘Z 分别重做和撤销，最多保留 12 步。清除画布、打开另一个项目、关闭窗口或退出前，应用会提醒你保存改动。取消或保存失败时保留当前作品。打开另一个项目后，撤销记录从新项目开始。退出前请先在批量面板保存成品并关闭面板。

**把图标用到 Finder。** 点「拷贝图标」（⇧⌘C），按当前外观拷贝 1024 px 的静态图标，PNG 导出尺寸保持不变。应用图标需要等 Apple 渲染完成。如果手边已有 PNG，用「预览」打开成品，按 ⌘A、⌘C。在 Finder 选中文件、文件夹或应用，按 ⌘I，点选「显示简介」左上角的小图标，再按 ⌘V。

**恢复应用图标（1.0.4）。** 打开「文件」→「恢复应用图标」，选择下面一种方式。选中可写的 `.app`，核对确认框里的完整路径后点「恢复」。操作会更改该应用的 Finder 图标，画布撤销无法撤回。

- **恢复应用默认图标…** 移除 Finder 自定义图标，显示当前版本自带的图标，无需项目。
- **恢复导入时的图标…** 将首次导入的完整 1024 × 1024 PNG 快照设为 Finder 自定义图标，包括当时已存在的自定义图标。静态快照不含原生分层和动态外观。项目有多份备份时先选对应应用。套件标识符须匹配，两边均无标识符时须同名。

在 macOS 27.3 上，测试副本设置 Finder 自定义图标后，普通签名校验通过，`codesign --verify --strict --deep` 因 Finder 元数据报错。恢复默认图标后严格校验通过。建议先在可写副本上操作，分发前恢复默认图标。

添加图层或「替换素材…」时选中应用，按 ⇧⌘S 保存并保留 `.iconkiln` 项目。编辑、替换、重复导入或删除最后一层都会保留首次备份。只剩备份时仍可保存。备份最多 16 份，合计 32 MiB，单独计算。分享项目也会分享备份，包括已删除图层的图标。批量输入不产生备份。旧项目没有备份，重新导入只能记录当时的图标。

### 批量导出

按 ⇧⌘B 可以在选材前核对模版、输出尺寸和将被替换的图像层。选择 1–32 项后，队列逐项处理，重名自动追加 `-2`、`-3`。磁盘视为同名的文件也会分别保留。取消剩余任务后，已完成的成品仍可保存为 ZIP。修正原文件后可在同一窗口重试，重试沿用选材时的自动贴合设置。离开或换一批前若还有未保存的成功项，可先保存 ZIP 再继续。整批成品最多 256 MiB。

保存前，点成功项的缩略图可放大检查，按 Esc 或 ⌘W 返回列表。大图上方是去重后的文件名。PNG 显示实际导出图像，ICNS 和 iconset 显示 1024 px 档。两种分层 ZIP 显示 1024 px 画布的「近似预览」，不含 Apple 材质。预览图不会额外打进 ZIP，预览不可用时仍能保存已完成的成品。

### 分层应用图标

**从现有应用开始。** 把 Mac 应用（`.app`）拖到画布上，选「应用图标」。图标主体会等比放大到画框边缘，背景默认选「无色」。在「画布」里选「颜色」可自行设置底色。Apple 渲染仍可能在透明处显示系统底板。若想保留原始外边距，在「设置…」→「导入」中关闭「自动贴合应用图标」，再把应用拖到新画布上。开关默认开启，已保存的项目沿用原构图。

**Icon Kiln 1.0.4** 优先使用当前 Xcode 内置的 Icon Composer，再尝试标准位置的 Xcode 和「应用程序」中的独立版。已有兼容的 Xcode 时，无需另装独立版。

选「应用图标」并添加图层。左侧底部显示「Apple 渲染」、实际工具版本和样式后，即可拷贝或静态导出。若预览不可用，安装或更新 Xcode 或独立版 Icon Composer，点「重试」。在右侧「画布」中，用「样式」选择 macOS 26 或 27，再用「图标外观」切换默认、深色或单色。如果半透明图案在「单色」外观里太淡，先提高前景图层的不透明度，再用 64 px PNG 检查轮廓。PNG、ICNS 和 iconset 保存当前外观，图标外侧自动留出与 Mac 系统应用一致的透明边距。以 1024 px 成品为例，图标主体为 824 × 824 px，四边各留 100 px。「边缘留白」调节图标内部的构图。「应用图标 ZIP」保留一份供所有外观使用的设计。「分层素材 ZIP」包含 1024 × 1024 画布上的图层素材、原始输入和 `layers.json`。仅需两种分层 ZIP 时，Apple 预览不可用也可导出。

### 素材、语言与帮助

- 支持 PNG、JPEG、静态 SVG 和 Mac 应用（`.app`）。单张图像最多 8 MiB、1600 万像素，静态 SVG 最多 1 MiB，支持基本图形、路径、组、变换和纯色。拖入应用会得到一层 1024 × 1024 PNG。Finder 自定义图标优先。圆形等异形图标可从应用的资源目录或独立图标文件读取，保留原图透明区域。若旧项目已将灰底存进图层，请重新导入应用，确认新图层后再移除旧层。项目最多 16 层，原始素材合计最多 32 MiB。
- 「边缘留白」影响所有图层，缩放、位置和不透明度只影响选中层。照片与画框比例不同时可选「填满并裁切」；封面自动裁切。「移除与左上角相同的颜色」会把图片中所有与左上角同色的完全不透明像素变透明，包括图案内部。左上角有透明度时不生效。
- 打开「帮助」→「导入素材建议」，对照三张相机标志示例，看看白底和透明空边如何影响成品。也可以在「帮助」菜单或指南窗口搜索「透明 PNG」「封面」或「ICNS」。七个主题和示例均可离线阅读。
- 在 **Icon Kiln → 设置…**（⌘,）中，可以切换「语言」「外观」「导入」「预览」「更新」五个选项卡（1.0.5）。在「语言」页选择简体中文、English 或跟随系统，可保存项目并重启切换语言。「更新」页默认手动检查正式版，也可开启启动时检查。
- **窗口外观（1.0.5）。** 在「设置…」→「外观」点选「macOS 原生」或「Icon Kiln」缩略图，再独立选择「跟随系统」「浅色」或「深色」。默认使用原生主题并跟随系统。窗口立即切换，重启后保留。作品的「图标外观」、项目、撤销、拷贝及导出均不受影响。
- **检查同一版本的新构建（当前源码）。** 在「更新」页点「立即检查」。应用先比较 GitHub 最新正式版的版本号。版本相同时，再读取对应发布标签下的 `macos/Info.plist`，按数字比较构建号。若有更高的构建，「更新」页和工作台底栏会显示目标版本和构建号。点「查看发布页」或底栏链接即可自行下载。若无法核实构建信息，请稍后重试。

## 从源码构建和检查

在搭载 Apple 芯片的 Mac 上安装 Xcode 和 macOS SDK 后，从仓库根目录运行以下命令。使用 macOS 27 或更新的 SDK 打包时，会从[窑炉图标的 Icon Composer 工程](macos/AppIcon.icon)编译分层资源。各版本都附有同一设计的多尺寸 ICNS。Node.js 22.18+ 用于独立验收与文档检查。

```sh
swift test
bash Scripts/PackageMacOS.sh
open "dist/macos/Icon Kiln.app"
```

直接从 SwiftPM 启动工作台时，请指定 `swift run IconKiln`。另一个可执行目标 `CheckIconComposer` 仅用于本机验收。

**更新已有 PR。** 运行 `npm ci` 并登录 GitHub CLI。在功能分支提交两份日志后，保留原有链接，补齐每条新日志的双语链接。用 `node Scripts/CheckChangelog.mjs --pr 42 --draft pr.md` 检查候选描述，再更新 GitHub 上的描述。运行 `node Scripts/CheckChangelog.mjs --pr 42 && git push`，线上描述通过远端当前提交和本地 HEAD 的检查后才会推送。请替换 PR 编号和描述文件路径。详见[日志验收流程](AGENTS.md#changelog-条目验收)。

<details>
<summary>复跑经典格式、分层图标、批量与旧项目验收</summary>

先运行 `npm ci` 和 `npm test`，再从解压后的分发包走查以下操作。

**经典格式验收。** 运行 `node Scripts/NewTestRun.mjs classic`，在输出的新目录保存本次结果。所有本地验收按目标发布版本归档，如 `test-results/test-results-1.0.5/`。打开[满幅照片](Experiments/AppleIcon/Samples/photo.png)，用系统文档模板导出 256 px 的 `original.png`。切换到文件夹模板，添加文字，撤销、重做，导出 `edited.png`。保存项目、清除画布、重新打开项目，依次导出 `restored.png`、`edited.icns` 和 `edited.zip`。运行以下命令核对编辑产生的变化、项目重开前后的逐像素一致性，以及两种多尺寸格式的十个成员。

```sh
node Scripts/CheckClassicExports.mjs "/验收目录"
```

**透明度与旧项目。** 从打包应用打开[旧版透明色块项目](Tests/fixtures/alpha-bands-v1.iconkiln)，以 128 px 导出。运行 `node Scripts/CheckNativePNG.mjs "/验收目录/alpha-128.png"`，应得到 128 × 128 和 Alpha 采样 0、0、128、255。

### M1 分层图标实验

依次导入[后景](Experiments/AppleIcon/Samples/back.svg)与[前景](Experiments/AppleIcon/Samples/front.svg)，选中「应用图标」模版，再在底部选择「应用图标 ZIP」。在右侧「画布」中，用「样式」选择 macOS 26 或 27，用下一行的「图标外观」对照默认、深色和单色效果。在「背景」中选「颜色」并点色块设置底色，用「边缘留白（所有图层）」调整四周留白。选中前景，勾选「为此图层着色」，保存为 `app-icon.zip`。再选「分层素材 ZIP」，保存为 `icon-layers.zip`。「背景」选「无色」时，两个分层 ZIP 均省略自定义底色。Apple 渲染仍可能在透明处显示系统底板，深色和单色外观由系统派生。

解压第一份得到可在 Icon Composer 编辑的 `AppIcon.icon`。一组内按前到后排列图层。自动裁边后，清单 `layers.json` 中的 `trimmedBounds` 从左上角起算，PNG 使用方向校正后的原始像素，SVG 以长边 2048 px 测量。未变换的 1024 方形 SVG 保留为矢量；位移、缩放、裁切、透明度、文字及其他尺寸的素材分别绘入独立的 1024 像素透明 PNG。图层填色和背景保留为 Composer 参数。第二份 ZIP 含相同顺序的素材、原始输入及记录变换的 `layers.json`。

应用图标验收前，在仓库根目录运行 `swift run --quiet CheckIconComposer`。它会用工作台的渲染代码检查 1024 px 样本，打印工具路径和版本。两份分层验收脚本会自动运行这项检查。若需对照特定版本，可为验收命令设置 `ICTOOL`，值为 Icon Composer 包中 `Contents/Executables/ictool` 的完整路径。指定的工具失败时验收会停止。应用本身不读取此变量。

从仓库根目录运行 `bash Scripts/CheckLayeredExports.sh "/验收目录"`，核对两份示例导出、六张渲染图和 Xcode 编译。在生成的示例工程中用 Icon Composer 打开图标，将前景填充从 Solid 切回 Automatic，保存、重开并按 [Apple 工具链实验](Experiments/AppleIcon/README.md#原生编辑与编译)重新编译。26/27 渲染世代与真实系统的覆盖范围见[兼容矩阵](Experiments/AppleIcon/README.md#观察矩阵)。

**复核部分失败和重试。** 使用 256 px PNG、文件夹模板。把仓库透明色块另存为 `logo.png`，把前景 SVG 另存为 `logo.svg`，再创建内容为纯文本的 `repair.png`。三项一起处理，将成功项保存为 `partial.zip`。用透明色块替换损坏文件并重试，将结果保存为 `complete.zip`。运行 `node Scripts/CheckBatchExports.mjs "/验收目录"` 验证重名处理、尺寸和重试前后的像素。

### 从 Web 原型迁移

在本机应用中选择原 PNG 文件即可继续制作。旧网页的临时预览、下载链接和会话凭据已失效。

</details>

## 仓库结构

<details>
<summary>查看完整文件树</summary>

下列路径随源码分发。本机打包结果位于 `dist/macos/`，验收记录位于 `test-results/`。在仓库根目录运行 `npm ci` 和 `npm run check:readme`，可复跑 CI 对两份结构树的检查。

```text
icon-kiln/                                  # Icon Kiln 仓库根目录
├── .github/                                # GitHub 自动化配置
│   └── workflows/                          # PR 和主分支的持续集成任务
│       ├── changelog.yml                   # 校验变更日志及 PR 中的条目链接
│       ├── macos.yml                       # 在 macOS 15 和 26 的 Apple 芯片环境运行测试并校验应用包
│       └── readme-tree.yml                 # 检查两份 README 的路径、资源说明和对齐
├── docs/                                   # 面向用户的说明素材
│   └── images/                             # 发行首页所用的工作台截图
│       ├── editor-en.jpg                   # 英文工作台中的文件夹封面示例
│       └── editor-zh.jpg                   # 简体中文工作台中的文件夹封面示例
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
│   └── Info.plist                          # 应用标识、版本、最低系统及项目文件类型声明
├── Scripts/                                # 打包、独立验收和变更日志工具
│   ├── CheckIconComposer/                  # 应用图标工具链的本机检查
│   │   └── CheckIconComposer.swift         # 调用工作台渲染样本，输出可用的工具路径和版本
│   ├── CheckBatchExports.mjs               # 比对批量重试前后的 ZIP、输出命名和像素
│   ├── CheckChangelog.mjs                  # 校验变更日志，推送前核对 PR 描述中的双语链接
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
│   │   ├── AppIconRestoration.swift        # 确认目标应用身份，恢复默认图标或项目中的快照
│   │   ├── AppSettings.swift               # 语言、导入和预览偏好及正式版本检查
│   │   ├── BatchSession.swift              # 管理批量队列、预览读取、取消、重试和保存
│   │   ├── BatchView.swift                 # 批量素材选择、逐项状态、缩略图、放大预览和保存界面
│   │   ├── EditorSession.swift             # 管理导入、图层编辑、预览、撤销及保存
│   │   ├── FolderLayoutExamples.swift      # 用本机文件夹底图对照构图、标志背景与留白
│   │   ├── HelpGuide.swift                 # 提供帮助菜单、主题导航与离线搜索窗口
│   │   ├── HelpMenuSearch.swift            # 将指南的主题和操作接入 macOS 帮助菜单搜索
│   │   ├── HelpTopic.swift                 # 组织中英文新手操作步骤和预期结果
│   │   ├── IconKilnApp.swift               # 应用入口、菜单、工作台画布和检查器
│   │   ├── LayerDrag.swift                 # 图层重排、居中、画布吸附和临时辅助线
│   │   ├── MultiSizePreview.swift          # 在棋盘格上逐档预览静态成品，支持切换倍率
│   │   ├── PercentageField.swift           # 百分比输入、键盘步进与单项重置
│   │   ├── TemplateBrowser.swift           # 显示可选择的当前素材模板缩略图
│   │   └── WindowAppearance.swift          # 窗口主题、明暗模式和设置页预览
│   └── IconKilnCore/                       # 供应用和测试共用的项目、渲染及导出模块
│       ├── Resources/                      # 随应用分发的本地化文本
│       │   ├── en.lproj/                   # 英文资源
│       │   │   └── Localizable.strings     # 英文界面及状态提示
│       │   └── zh-Hans.lproj/              # 简体中文资源
│       │       └── Localizable.strings     # 简体中文界面及状态提示
│       ├── AppIconBackup.swift             # 保存首次导入的图标和应用信息，核对尺寸与校验值
│       ├── AppleIconPreview.swift          # 查找可用的 Icon Composer 并渲染当前分层作品
│       ├── Artwork.swift                   # 解码素材、清除纯色背景并合成模板和图层
│       ├── BatchExport.swift               # 规划批量文件名、替换模版素材、生成预览并归档成品
│       ├── ClassicExport.swift             # 编码 PNG、ICNS 和标准 iconset ZIP
│       ├── ExportFormat.swift              # 定义导出格式并分派到对应编码器
│       ├── IconProject.swift               # 定义画布和图层，校验、保存及恢复项目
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
│   │   ├── BatchExportTests.swift          # 验证批量预览、重名、数量限制与部分重试
│   │   ├── IconProjectTests.swift          # 验证项目往返、素材导入、编辑与小尺寸图标
│   │   ├── LayeredExportTests.swift        # 核对分层素材与 Apple 渲染异常恢复
│   │   └── PNGIconTests.swift              # 检查各尺寸的透明度及非法或超限输入
│   └── IconKilnTests/                      # 工作台会话和保存流程的回归测试
│       ├── AppIconRestorationTests.swift   # 用临时应用验证恢复效果、身份匹配与目标变更
│       ├── AppSettingsTests.swift          # 检查启动更新开关、离线重试和正式版本识别
│       ├── BatchSessionTests.swift         # 核对批量摘要、部分成功、重试与 ZIP 保存状态
│       └── EditorSessionTests.swift        # 核对保存保护、项目撤销记录和预览更新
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

</details>

## 许可证与源码

按 [GPL-3.0-only](LICENSE) 分发。每个正式版本随附同标签的源码和构建脚本，素材与依赖归属见 [NOTICE.md](NOTICE.md)。上述命令在 Apple 芯片 Mac 上生成 arm64 应用、ZIP 和校验文件。维护者可运行 `bash Scripts/CheckMacOSPackage.sh dist/macos` 独立复核归档内的签名、架构、版本、图标和许可证。
