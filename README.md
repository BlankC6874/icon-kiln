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

## 编辑与保存

1. 点工具栏的 **打开…**（⌘O）选择图片，或将文件拖入预览区。每张图片成为单独的图层，原图会随编辑保留。单张最多 8 MiB、1600 万像素。静态 SVG 限 1 MiB，支持基本几何、路径、组、变换和纯色填充；含脚本、外部资源或其他不支持内容的 SVG 请先导成 PNG。
2. 在右侧选择原图、底板、文件夹或文档模板，调整背景和留白。选择图层后可在预览中拖动，也可用滑块调整位置、缩放和不透明度。「填满并裁切」按画框裁切；「移除左上角纯色」移除与左上角不透明像素颜色相同的不透明像素。「添加文字…」支持文字和 Emoji。图层列表顶部对应最前层。
3. 用 ⌘Z 撤销、⇧⌘Z 重做，保留最近 12 步。⇧⌘S 保存 `.iconkiln` 项目，⌘O 或拖入项目可重新打开。项目 v1 在一个文件中保存原始素材、图层顺序、编辑参数和 PNG 尺寸，最多 16 层、素材合计 32 MiB。「清除画布」会清除当前作品和撤销记录，续作前请先保存项目。
4. 在窗口底部选择格式并点「导出…」（⌘S）。PNG 取当前预览的 64、128、256、512 或 1024 像素。ICNS 和 iconset ZIP 均含 16、32、128、256、512 点的 1× 和 2× 表示。ZIP 内的 `Icon.iconset/` 使用标准文件名。

要在 Finder 中手动应用图标，可用「预览」打开导出的 PNG，选中并复制图像。选取目标文件或文件夹，按 ⌘I，在「显示简介」窗口点选左上角小图标再粘贴。

## 从源码构建和检查

在装有 Xcode 或 Swift 5.9+ macOS 工具链的 Mac 上，从仓库根目录运行：

```sh
swift test
bash scripts/package-macos.sh
open "dist/macos/Icon Kiln.app"
```

脚本为本机架构生成 .app 和 ZIP，并校验签名。独立验收需 Node.js 22.18+。先运行 `npm ci` 和 `npm test`，再从解压的 ZIP 启动应用。

**经典格式验收。** 运行 `node scripts/new-test-run.mjs classic`，在输出的新目录保存本次结果。所有本地验收按目标发布版本归档，如 `test-results/test-results-1.0.1/`。打开[满幅照片](experiments/apple-icon/samples/photo.png)，用原图模板导出 256 px 的 `original.png`。切换到文件夹模板，添加文字，撤销、重做，导出 `edited.png`。保存项目、清除画布、重新打开项目，依次导出 `restored.png`、`edited.icns` 和 `edited.zip`。运行以下命令核对编辑产生的变化、项目重开前后的逐像素一致性，以及两种多尺寸格式的十个成员。

```sh
node scripts/check-classic-exports.mjs "/验收目录"
```

**透明度基线。** 清除画布，打开 [256 × 128 透明色块](Tests/fixtures/alpha-bands.png)，以 128 px 导出。运行 `node scripts/check-native-png.mjs "/验收目录/alpha-128.png"`，应得到 128 × 128 和 Alpha 采样 0、0、128、255。

## 分层应用图标

依次导入[后景](experiments/apple-icon/samples/back.svg)与[前景](experiments/apple-icon/samples/front.svg)，在底部选择「应用图标 ZIP」。检查器切换到应用图标背景和图层填色。为前景打开「图标图层着色」，保存为 `app-icon.zip`。再选「分层素材 ZIP」，保存为 `icon-layers.zip`。经典模板和透明背景用于静态格式。分层画布有独立的系统渐变背景，深色和单色外观由系统派生，窗口展示构图的近似预览。

解压第一份得到可在 Icon Composer 编辑的 `AppIcon.icon`。一组内按前到后排列图层。未变换的 1024 方形 SVG 保留为矢量；位移、缩放、裁切、透明度、文字及其他尺寸的素材分别绘入独立的 1024 像素透明 PNG。图层填色和背景保留为 Composer 参数。第二份 ZIP 含相同顺序的素材、原始输入及记录变换的 `layers.json`。

从仓库根目录运行 `bash scripts/check-layered-exports.sh "/验收目录"`，核对两份示例导出、六张渲染图和 Xcode 编译。在生成的示例工程中用 Icon Composer 打开图标，将前景填充从 Solid 切回 Automatic，保存、重开并按 [Apple 工具链实验](experiments/apple-icon/README.md#原生编辑与编译)重新编译。26/27 渲染世代与真实系统的覆盖范围见[兼容矩阵](experiments/apple-icon/README.md#观察矩阵)。

## 批量导出

设置好画布、图层和导出格式后按 ⇧⌘B。选择 1 至 32 张素材，每项替换最底部的图像层，沿用其变换并保留其他图层；空画布会为每项新建一层。队列逐项处理，成品合计最多 256 MiB。同名文件依次追加 `-2`、`-3`。可取消剩余任务、只重试失败或取消项，或把已完成项存为一个含 `Icons/` 的 ZIP。修复原文件后在同一窗口重试即可。关闭窗口会释放本批临时成品。保存画布项目可在下次打开时恢复模板。

在主窗口用 ⌥⌘↑、⌥⌘↓ 切换图层，⌥⌘←、⌥⌘→ 每次水平微调一个画布像素。批量窗口中 ⌘O 选择素材、Esc 取消处理中队列或关闭窗口、⌘S 保存成功项。列表给出每项的输出名、状态和失败原因，VoiceOver 用户可从列表查看结果。

**复核部分失败和重试。** 使用 256 px PNG、文件夹模板。把仓库透明色块另存为 `logo.png`，把前景 SVG 另存为 `logo.svg`，再创建内容为纯文本的 `repair.png`。三项一起处理，将成功项保存为 `partial.zip`。用透明色块替换损坏文件并重试，将结果保存为 `complete.zip`。运行 `node scripts/check-batch-exports.mjs "/验收目录"` 验证重名处理、尺寸和重试前后的像素。

## 从 Web 原型迁移

在本机应用中选择原 PNG 文件即可继续制作。旧网页的临时预览、下载链接和会话凭据已失效。

## 许可证与源码

按 [GPL-3.0-only](LICENSE) 分发。每个正式版本随附同标签的源码和构建脚本，素材与依赖归属见 [NOTICE.md](NOTICE.md)。上述源码命令生成本机架构的应用、ZIP 和校验文件。维护者可运行 `bash scripts/check-macos-package.sh dist/macos` 独立复核归档内的签名、架构、版本、图标和许可证。
