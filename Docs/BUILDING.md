# 构建与验收

简体中文 · [English](BUILDING_EN.md) · [项目首页](../README.md) · [文档目录](README.md) · [使用指南](USER_GUIDE.md)

## 构建 Mac 应用

[Icon Kiln 1.0.7 正式版](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.7)于 2026-12-30 发布，构建号为 **17**。要复现该版本，请使用 `v1.0.7` 标签的源码。在「设置…」→「更新」中核对版本和构建号。同号的测试版需[手动替换](../README.md#安装更新与回退)。

构建 17 在搭载 Apple 芯片的 Mac 上使用 macOS 27.3.1、Xcode 27.3 和 Swift 6.4.4 验收。两种 iOS 图标资源均通过 iPhone 和 iPad 免签编译。macOS 14 和 26 实机、1× 显示器、完整 VoiceOver 朗读和 iPhone、iPad 主屏幕效果仍待验证。详见[工程记录](DEVELOPMENT_LOG.md)。

在搭载 Apple 芯片的 Mac 上安装 Xcode 和 macOS SDK 后，从仓库根目录运行以下命令。使用 macOS 27 或更新的 SDK 打包时，会从[窑炉图标的 Icon Composer 工程](../macos/AppIcon.icon)编译分层资源。各版本都附有同一设计的多尺寸 ICNS。Node.js 22.18+ 用于独立验收与文档检查。

每次打包都会覆盖 `dist/macos/` 中的上一版应用、ZIP 和校验文件。请先保存改动，按 ⌘Q 退出旧测试版。

```sh
swift test
bash Scripts/PackageMacOS.sh
```

运行 `open "dist/macos/Icon Kiln.app"` 可打开本地构建的应用。直接从 SwiftPM 启动工作台时，请指定 `swift run IconKiln`。另一个可执行目标 `CheckIconComposer` 仅用于本机验收。

运行 `bash Scripts/CheckMacOSPackage.sh dist/macos` 可复核归档内的签名、架构、版本、图标和许可证。验收后清理解压出的临时副本，日常测试只用 `dist/macos/Icon Kiln.app`。

## 检查文档与日志

在包含完整 Git 历史和标签的仓库中运行以下命令，安装依赖并检查测试样例、两份[文件树](README.md#仓库结构)和四份日志。

```sh
npm ci
npm test
npm run check:readme
npm run check:docs
node Scripts/CheckChangelog.mjs --local
```

`npm run check:docs` 会检查已跟踪 Markdown 中的本地链接、图片和章节锚点，包括 HTML 的 `href` 和 `src` 属性。路径大小写须与 Git 一致。外链需单独核对。

**检查双语日志。** 影响使用或源码构建的重要变化，写入两份[变更日志](../CHANGELOG.md)的「未发布」区。每项实现及验收结果写入两份[工程记录](DEVELOPMENT_LOG.md)。文档整理和常规 CI 维护只写工程记录。

**新建 PR。** 提交日志后，在描述中逐条链接新增的中英文工程记录，优先使用包含条目的提交完整 SHA。更新 `origin/main` 后，用 `node Scripts/CheckChangelog.mjs --draft pr.md` 检查候选描述。

**更新已有 PR。** 登录 GitHub CLI。保留原有链接，补齐新增链接。运行 `node Scripts/CheckChangelog.mjs --pr 42 --draft pr.md`，通过后先更新 GitHub 上的描述。再运行 `node Scripts/CheckChangelog.mjs --pr 42 && git push`，线上描述通过远端当前提交和本地 HEAD 的检查后才会推送。

请替换 PR 编号和描述文件路径。从 fork 提交时，按[贡献指南](../CONTRIBUTING.md)设置远端、生成两版链接并推送到自己的分支。完整规则见[日志验收流程](../AGENTS.md#changelog-条目验收)。

## 检查 Finder 项目图标

在已登录的 Mac 上，先确认双击 `.iconkiln` 会打开 `dist/macos/Icon Kiln.app`。在系统默认彩色图标外观下运行以下命令，每次使用新的输出目录。

```sh
swift Scripts/CheckProjectIcon.swift "$(node Scripts/NewTestRun.mjs project-icon)/frames"
```

[检查脚本](../Scripts/CheckProjectIcon.swift)用同一份[项目样本](../Tests/fixtures/alpha-bands-v1.iconkiln)检查 18 种点尺寸的 1× 和 2× 图像。它检查窑炉徽标的颜色，并在 16、32、128、256、512 点两种倍率下与 Quick Look 对照。中间尺寸可能选用不同构图。

升级后首次读取可能仍是旧图，脚本最多重试 3 秒。可比较 `first-`、`workspace-` 和 `reference-` 开头的 PNG。脚本不改默认打开方式，也不清空系统缓存。

## 复跑导出验收

先完成上面的依赖安装和测试，按 ⌘Q 退出本地构建的应用，再解压 `dist/macos/icon-kiln-macos-arm64.zip`，打开解压出的应用。每项验收都在仓库根目录新建一个目录，按用途将下方的 `classic` 换成 `alpha`、`layered`、`ios` 或 `batch`。结果按目标版本归档，如 `test-results/test-results-1.0.8/`。

```sh
run=$(node Scripts/NewTestRun.mjs classic)
printf '%s\n' "$run"
```

每次将文件保存到命令输出的目录。可运行 `open "$run"` 在 Finder 中打开该目录。

### 经典格式

打开[满幅照片](../Experiments/AppleIcon/Samples/photo.png)，选「文档」→「样式」→「普通文档」，导出 256 px 的 `original.png`。切换到文件夹模版，添加文字，撤销、重做，导出 `edited.png`。保存项目、清除画布、重新打开项目，依次导出 `restored.png`、`edited.icns` 和 `edited.zip`（iconset ZIP）。三张 PNG 都选 256 px。

运行以下命令核对编辑产生的变化、项目重开前后的逐像素一致性，以及两种多尺寸格式的十个成员。

```sh
node Scripts/CheckClassicExports.mjs "$run"
```

### 透明度与旧项目

从打包应用打开[旧版透明色块项目](../Tests/fixtures/alpha-bands-v1.iconkiln)，以 128 px 导出为 `alpha-128.png`。运行 `node Scripts/CheckNativePNG.mjs "$run/alpha-128.png"`，应得到 128 × 128 和 Alpha 采样 0、0、128、255。

### M1 分层图标实验

依次导入[后景](../Experiments/AppleIcon/Samples/back.svg)与[前景](../Experiments/AppleIcon/Samples/front.svg)，选中「应用图标」模版，将「平台」设为 macOS，再在底部选择「应用图标 ZIP」。在右侧「画布」中，用「样式」选择 macOS 26 或 27，用下一行的「图标外观」对照默认、深色和单色效果。在「背景」中选「颜色」并点色块设置底色，用「边缘留白（所有图层）」调整四周留白。

选中前景，勾选「为此图层着色」，保存为 `app-icon.zip`。再选「分层素材 ZIP」，保存为 `icon-layers.zip`。「背景」选「无色」时，两个分层 ZIP 均省略自定义底色。Apple 渲染仍可能在透明处显示系统底板，深色和单色外观由系统派生。

解压第一份得到可在 Icon Composer 编辑的 `AppIcon.icon`。一组内按前到后排列图层。自动裁边后，清单 `layers.json` 中的 `trimmedBounds` 从左上角起算，PNG 使用方向校正后的原始像素，SVG 以长边 2048 px 测量。

未变换的 1024 × 1024 SVG 保留为矢量。位移、缩放、裁切、透明度、文字及其他尺寸的素材分别绘入独立的 1024 像素透明 PNG。图层填色和背景保留为 Composer 参数。第二份 ZIP 含相同顺序的素材、原始输入及记录变换的 `layers.json`。

应用图标验收前，在仓库根目录运行 `swift run --quiet CheckIconComposer`。它会用工作台的渲染代码检查 1024 px 样本，打印工具路径和版本。两份分层验收脚本会自动运行这项检查。

若需对照特定版本，可为验收命令设置 `ICTOOL`，值为 Icon Composer 包中 `Contents/Executables/ictool` 的完整路径。指定的工具失败时验收会停止。应用本身不读取此变量。

从仓库根目录运行 `bash Scripts/CheckLayeredExports.sh "$run"`，核对两份示例导出、六张渲染图和 Xcode 编译。在生成的示例工程中用 Icon Composer 打开图标，将前景填充从 Solid 切回 Automatic，保存、重开并按 [Apple 工具链实验](../Experiments/AppleIcon/README.md#原生编辑与编译)重新编译。26/27 渲染世代与真实系统的覆盖范围见[兼容矩阵](../Experiments/AppleIcon/README.md#观察矩阵)。

### iOS 与 iPadOS 应用图标

使用带 iOS SDK 的 Xcode 和兼容的 Icon Composer。先为这次验收创建独立目录，避免与 macOS 的同名导出混用。

```sh
run=$(node Scripts/NewTestRun.mjs ios)
printf '%s\n' "$run"
```

1. 在解压的应用中，从空画布依次导入 [back.svg](../Experiments/AppleIcon/Samples/back.svg) 和 [front.svg](../Experiments/AppleIcon/Samples/front.svg)。选中「应用图标」，在「画布」中将「平台」设为「iOS / iPadOS」。
2. 在「背景」中选「颜色」并设置底色。可选中前景，勾选「为此图层着色」。选择「AppIcon.icon ZIP」，在「系统版本」中分别选择 iOS 26 和 iOS 27。用「图标外观」检查默认、深色、单色和着色。调节「预览色相」，记下数值。按 ⌘S，改名为 `app-icon.zip`，保存到 `$run`。
3. 保持构图不变，选择「AppIcon.appiconset ZIP」。「预览风格」应默认选中「液态玻璃」。在两个系统版本下分别检查默认、深色和着色外观。确认着色外观沿用分层图标的预览色相。分别调整「深色图标亮度」和「着色图标亮度」，等当前外观的预览更新。将 ZIP 保存为 `app-icon-set.zip`。
4. 选「着色」，只调节「预览色相」，确认预览颜色变化。切换到「未处理原素材」，着色图应为灰度图。逐一切换「图标外观」，调整亮度后再恢复到第 3 步的数值，确认预览风格保持不变。将 ZIP 另存为 `app-icon-set-artwork.zip`。
5. 选择「PNG · 1024 px」，在 iOS 26 和 iOS 27 下检查「液态玻璃」预览。它应与同一系统版本下分层图标的默认外观一致。导出 `app-icon.png`。保持构图不变，选择「未处理原素材」，再导出 `app-icon-artwork.png`。
6. 分别在资源目录 ZIP 和 PNG 下按 ⇧⌘S 保存项目并重新打开。只切换到「未处理原素材」，确认「撤销」仍不可用。再打开同一项目，应无未保存提醒，预览恢复「液态玻璃」。分别测试切换平台、格式和系统版本。每次从「未处理原素材」开始，切换后应恢复「液态玻璃」。
7. 将「背景」改为「无色」。这两张 SVG 未铺满画布，应提示默认图标有透明像素，禁止导出资源目录和 PNG。资源目录的「单一尺寸」和模版卡片应标明「近似预览」，仍能拖动图层。重新选择「颜色」，等当前作品的 Apple 渲染和静态原图就绪后，确认可以导出。

每种格式都要用画布上方的「预览视图」切换「单一尺寸」和「多尺寸」，核对两种视图和「应用图标」模版卡片同步更新。Apple 渲染完成后，状态行应显示 `ictool` 版本和所选的 iOS 版本。「未处理原素材」下应显示「静态原图」，画面保留图层编辑，没有系统添加的圆角和材质。

分层 ZIP 和单张 PNG 的 Apple 预览使用分层设计。验收资源目录的液态玻璃效果时，用对应的导出 PNG 作为临时 `.icon` 中唯一的图层，不加底色、阴影或半透明效果。按所选 iOS 版本和外观核对 `Default`、`Dark` 或 `TintedDark`。着色时使用同一预览色相，强度为 `0.75`。

运行[验收脚本](../Scripts/CheckIOSExports.sh)，一次完成文件检查和两次免签编译。

```sh
bash Scripts/CheckIOSExports.sh "$run"
```

如只检查文件，运行 `node Scripts/CheckIOSExports.mjs "$run"`。[独立检查](../Scripts/CheckIOSExports.mjs)核对两份 ZIP 的目录与清单，用 pngjs 解码三张 1024 × 1024 图像。默认图为无 Alpha 通道的 RGB，深色图保留 Alpha（这组 SVG 的范围应为 0–255），着色图为无 Alpha 通道的 8 位灰度图。目录中如有 `app-icon.png`，脚本会核对其为无 Alpha 通道的 RGB，并与默认图逐像素比较。

再比较两种预览风格下的单张 PNG 和解压后的资源目录。`cmp` 和 `diff` 均应以状态码 0 退出，确认切换预览风格或调节预览色相不会改变成品。

```sh
cmp "$run/app-icon.png" "$run/app-icon-artwork.png"
ditto -x -k "$run/app-icon-set.zip" "$run/catalog-glass"
ditto -x -k "$run/app-icon-set-artwork.zip" "$run/catalog-artwork"
diff -r "$run/catalog-glass/AppIcon.appiconset" "$run/catalog-artwork/AppIcon.appiconset"
```

编译时，脚本复制两份 [iOS 示例工程](../Experiments/AppleIcon/IOSProbe.xcodeproj)。一份直接使用 `AppIcon.icon`，另一份将 `AppIcon.appiconset` 放入 `Assets.xcassets`。两份都以 iOS 18.0 为最低部署版本，使用 `generic/platform=iOS` 构建。检查 iPhone 和 iPad 的主图标声明均为 `AppIcon`，并在 `Assets.car` 中核对两种设备的三种外观。分层版还要包含三种外观的图层栈。

在 `$run/check-ios-*/` 下查看 `toolchain.log`。两个子目录 `composer/` 和 `catalog/` 各含一份 `build.log`、`info.json` 和 `assets.json`。通过编译仅说明所用 Xcode 能接入这两种资源。iPhone 和 iPad 真机主屏幕上的图标外观仍需分别验收。

### 项目互读与 PNG 实际尺寸

- 在 2× 屏幕上勾选「按实际像素预览 PNG」，将「应用图标」的 macOS 格式设为 PNG。切换 64、128、256、512 和 1024 px，图框应分别占 32、64、128、256 和 512 点，外边距包含在内。改变窗口宽度，检查大图可以滚动，取消勾选后预览随窗口缩放。iOS 单张 PNG 始终为 1024 px。
- 对重叠 SVG 的前景层点按「使选中图层的图案贴合画框」，核对只有前景按可见图案的宽高等比缩放。点按「恢复原始范围」后，构图应还原。图层面板和帮助中都应找不到旧的去色选项。
- 用 1.0.6 导入白底图片，分别保存勾选和未勾选「移除与左上角相同的颜色」的项目。用新版打开，导出 PNG，另存项目并重开。两次导出时，前者的白底应透明，后者应保留白底。替换前者的素材时，新图片应保留底色。按 ⌘Z 应恢复旧图层的透明效果。
- 用 1.0.6 保存项目，再用 1.0.7 构建 17 打开。切换到 iOS 26，在分层 ZIP 中选择着色外观并调整色相。改用资源目录，分别调整深色和着色亮度，最后选择深色外观。导出一份资源目录 ZIP，按 ⇧⌘S 另存项目并退出。重开后核对平台、格式、系统版本、深色外观和两项亮度，再次导出并逐张比对 PNG。切回分层格式，确认仍选中着色外观，预览色相与保存前一致。
- 切回 macOS，核对原格式和尺寸。只切换平台时，改过的 iOS 参数仍保存在 v7 中。按[回退步骤](USER_GUIDE.md#将项目交给-106-用户)重置并另存兼容副本。用 1.0.6 分别打开两份项目，确认拒绝 v7，兼容副本的构图与此前相同。

### 复核部分失败和重试

使用 256 px PNG、文件夹模版。把[透明色块](../Tests/fixtures/alpha-bands.png)另存为 `logo.png`，把[前景 SVG](../Experiments/AppleIcon/Samples/front.svg) 另存为 `logo.svg`，再创建内容为纯文本的 `repair.png`。三项一起处理，将成功项保存为 `partial.zip`。用透明色块替换损坏文件并重试，将结果保存为 `complete.zip`。运行 `node Scripts/CheckBatchExports.mjs "$run"` 验证重名处理、尺寸和重试前后的像素。
