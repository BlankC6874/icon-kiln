# M1 · 可编辑 macOS 图标实验

2026-12-08，三份样本均从生成、ZIP 解压走到 Icon Composer 回读、Apple 渲染和 Xcode 示例应用编译。分层样本另做了前景改色、保存、关闭、重开、再编译。本实验记录 M1 的工具链结果，当前应用入口见[仓库 README](../../README.md)。

## 输入和已验证字段

[原生基准](Reference/ComposerBaseline.icon/icon.json)由独立版 Icon Composer 新建。通过 New Image 先导入 back.svg，再导入 front.svg，保存。生成器沿用该项目的背景、组和平台设置，并按样本指定图层。每个 ZIP 顶层只有 AppIcon.icon，目录含 icon.json 与 Assets/。以下样本都是 1024 × 1024。

| 样本 | 素材和预期构图 | Composer 回读 |
| --- | --- | --- |
| 重叠 SVG | [青色圆角矩形](Samples/back.svg)和[橙圆](Samples/front.svg)背景透明。圆心 (627,584)，交叠部分显示橙圆 | 一组两层，清单中 front 在 back 之前 |
| 透明 Logo | [PNG](Samples/logo.png) 中央半透明青色圆盘上有不透明米色三角，圆盘以外透明 | 一组一层，背景在透明区可见 |
| 满幅影像 | [PNG](Samples/photo.png) 中右侧为陶碗，左侧为蓝绿色织物，四边填满。使用内置 ImageGen 生成后缩放到 1024 方形并保存为调色板 PNG | 一组一层，照片纹理延伸到系统蒙版边缘 |

满幅样本的生成提示为 “Square full-bleed macro photograph of an unmarked terracotta bowl on a teal linen cloth in soft side light, rim crosses the upper right corner, natural texture across the entire frame, no lettering, no frame, no people. Original anonymous image for testing a macOS icon pipeline.” 复跑使用仓库中的固定 PNG。

本次回读了背景 fill.automatic-gradient、有序 groups[].layers、image-name、name 和原生组的 shadow、translucency。改色副本还验证了图层 fill.solid。坐标来自素材本身。自定义位移、独立 Dark / Mono 外观覆盖、多组组合仍待逐项验证。本次外观矩阵使用系统派生值。

## 复跑

从仓库根目录运行。需要 Node.js 22.18+、npm、zip、unzip、完整 Xcode 和可用的 Icon Composer。Xcode 内置版可用时无需独立安装。2026-12-08 的原始基准使用 arm64 macOS 27.2.1 (26B131)、Xcode 27.2 (27B52)、独立 Icon Composer 和 ictool 27.0 (129)。

```sh
npm ci
run=$(node Experiments/AppleIcon/Generate.ts)
bash Experiments/AppleIcon/Verify.sh "$run"
```

[生成器](Generate.ts)每次创建新的 `test-results/test-results-<目标版本>/apple-icon-<运行标识>/` 目录，写入三份 ZIP，并把各自解压的包直接放入示例工程。[验证脚本](Verify.sh)和[分层 ZIP 检查](../../Scripts/CheckLayeredExports.sh)都先用 `swift run --quiet CheckIconComposer` 试渲染 1024 px 的 27 Default 样本。该[命令](../../Scripts/CheckIconComposer/CheckIconComposer.swift)与[工作台](../../Sources/IconKilnCore/AppleIconPreview.swift)共用以下查找顺序，跳过重复路径和不可执行的工具。

1. 若 `xcode-select -p` 指向 Xcode 包内的 `Contents/Developer`，在同级的 `Applications/Icon Composer.app/Contents/Executables/ictool` 查找。
2. 检查 `/Applications/Xcode.app/Contents/Applications/Icon Composer.app/Contents/Executables/ictool`。
3. 检查 `/Applications/Icon Composer.app/Contents/Executables/ictool`。

工作台按当前作品、样式和外观验证版本 JSON 和实际输出。每次渲染的版本探测和导出共用 20 秒，多个可执行工具依次平分剩余时间。验收脚本将试渲染通过的工具用于整组对照，任何组合失败即停止。如需固定版本，为验收命令设置 `ICTOOL` 指向其完整路径。显式指定的工具失败时不会自动改用另一版，工作台不读取此变量。用选中的工具的 `--help` 核对参数。本次使用 `--platform macOS --rendition Default|Dark|Mono --width 256 --height 256 --scale 1 --design-generation 26|27`。Xcode 的 `xcrun --find ictool` 在本机指向另一个程序。

脚本检查三个 .app 的可执行文件、Assets.car 和 Info.plist 中的 CFBundleIconName，再用 [pngjs](CheckRenders.mjs) 独立解码 18 张 PNG，核对尺寸、角点透明、中心不透明、渲染世代间像素有差异和重叠区域颜色。原始 PNG 与构建日志在各样本的 renders/ 和 build.log。

## 观察矩阵

每张对照图上排为世代 26，下排为 27。各行从左至右为 Default、Dark、Mono。图中每格由 256 像素原始导出缩至 160 像素，并铺在浅灰底上。

| 样本 | 两个渲染世代的观察 | macOS 27.2.1 的实际应用 |
| --- | --- | --- |
| [重叠 SVG 对照图](Reference/layered.png) | 两代均保持橙圆在前。26 的左上亮边较宽，27 的圆边较细；Mono 中方块、圆形和交叠边界可辨 | Xcode 编译、Finder 列表图标、启动示例窗口已验。Dock 外观待验 |
| [透明 Logo 对照图](Reference/logo.png) | 两代均保留三角轮廓。26 中三角侧缘亮边更明显 | Xcode 编译通过 |
| [满幅影像对照图](Reference/photo.png) | Default 和 Dark 中可辨陶碗与织物，Mono 中可辨碗缘与纹理 | Xcode 编译通过 |

macOS 26 真机上的 Dock 和 Finder 待验。在 27.2.1 上选择设计世代 26 生成的图只覆盖渲染器参数。

### 1.0.2 的无色与着色背景

2026-12-14 在 Apple Silicon、macOS 27.2.1、Xcode 27.2 下，将带方孔、半透明图案和 SVG 的三层设计以无色背景导出。在 Icon Composer 将第一层从 Automatic 改为 Solid / Azure，保存并重新打开。根层仍无 fill，仅前景增加 fill.solid，三个素材的 SHA-256 保持不变。按下方示例工程命令重新编译，运行后 Dock 显示蓝圆与方孔。用 NSWorkspace 获取的 Finder 图标与运行应用的 256 px 图标逐字节相同，主体宽 206 px。

用 ictool 27.0 (129) 对照无色和着色两种背景、26 与 27 两个设计世代、Default / Dark / Mono 三种外观，共 12 张 256 px 图。四种 Mono 组合均保留方孔和圆形。对同一蓝色圆形前景，将不透明度从 40% 提高到 100%，比较 (150,144) 与 (60,144) 处绿色通道的绝对差，四组由 7–13 增至 25–28（每通道 0–255）。这组取样用于比较该素材，实际作品应按目标尺寸复核。

### 1.0.4 的 Xcode 内置版回读

2026-12-17 在 arm64 macOS 27.3 (26C62)、Xcode 27.3 (27C47) 上，不设置 `ICTOOL`，上述命令选中了标准路径中的内置 Icon Composer 27.3 (151)。三个示例工程均编译成功。三组样本与 2026-12-08 归档的 27.0 (129) 输入逐文件一致，18 张 256 px 渲染图用 pngjs 解码后的 RGBA 逐像素一致。单独指定 `xcrun --find ictool` 所指的 `Developer/usr/bin/ictool` 时，工具返回 XML 格式的资源目录版本信息，检查按预期失败。

用与工作台导出文件内容相同的双层 SVG 副本，将前景从 Solid 改为 Automatic，保存、关闭并重新打开。前景仍位于后景上方，27.3 将填充写为 `"fill": "automatic"`，两个 SVG 哈希保持不变。2× 屏幕上以 100% 查看时，编辑画布为 512 × 512 点（1024 × 1024 像素）。重新编译后，三种外观的资源画布均为 1024 × 1024 像素。用 NSWorkspace 读取示例应用图标，按 Alpha ≥ 128 测得 1024 和 256 px 两档的主体边长分别为 824 和 206 px。未在 macOS 26 真机复验，本次未目视走查 Dock。

### 1.0.7 的 iOS 与 iPadOS 渲染

2026-12-30 在 arm64 macOS 27.3.1 (26C91)、Xcode 27.3 (27C47) 和内置 Icon Composer 的 ictool 27.3 (151) 上，使用上面的三组样本，分别通过[工作台的渲染入口](../../Sources/IconKilnCore/AppleIconPreview.swift)调用 `--platform iOS --width 1024 --height 1024 --scale 1`。每个样本各生成以下十张图。

- `--design-generation 26` 和 `27` 各跑一遍 `--rendition Default`、`Dark`、`Mono`、`TintedDark`。着色图额外传入 `--tint-color 0.25 --tint-strength 0.75`。
- 在 27 另以 `--tint-color 0.72` 重跑着色图，再用 `--platform macOS --rendition Default` 对照外边距。

pngjs 解码的 30 张图都是 1024 × 1024，左上角透明，中心不透明。同一样本的十张图像素两两不同。按 Alpha ≥ 128 计算，iOS 图标横纵坐标范围均为 0–1023，Mac 图标均为 100–923。着色参数 0.25 在重叠 SVG 上呈金棕色，工作台按百分比显示工具输入值，颜色以实际渲染为准。

按[两种 iOS 资源的验收步骤](../../Docs/BUILDING.md#ios-与-ipados-应用图标)分别编译三组样本，iPhoneOS 27.3 SDK 下六次免签构建均通过。分层包沿用已有的 Composer 字段。资源目录使用无蒙版静态图，单独检查默认图、深色图和灰度图。本轮未在模拟器、iPhone 或 iPad 上核对主屏幕外观。

## 原生编辑与编译

在上述命令后，复制解压后的分层示例，在 Icon Composer 打开副本的 AppIcon.icon，选择 front 图层，将 Fill 从 Automatic 改为 Solid / Azure。保存、关闭文档、重新打开，核对 front 在 back 上方且保持 Solid / Azure。然后编译编辑后的副本。

```sh
cp -R "$run/layered/project" "$run/edited-project"
open -a "Icon Composer" "$run/edited-project/IconProbe/AppIcon.icon"
# 完成上述改色、保存与重开后执行
xcodebuild -project "$run/edited-project/IconProbe.xcodeproj" -scheme IconProbe \
  -configuration Release -destination 'platform=macOS' -derivedDataPath "$run/edited-build" \
  CODE_SIGN_IDENTITY=- build
```

本次重开显示一组两层，front 的 solid 值为 extended-srgb:0.00000,0.53333,1.00000,1.00000。再次编译得到 BUILD SUCCEEDED。以相同参数渲染 27 Default，交叠处 (146,144) 的 RGB 从 (211,147,108) 变成 (59,135,247)，仅有后层的 (80,100) 保持 (64,121,122)。两处 Alpha 都是 255。Finder 验收使用原始 layered/build/Build/Products/Release/IconProbe.app，打开后窗口显示 “Icon Kiln · Icon compatibility probe”。
