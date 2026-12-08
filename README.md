# Icon Kiln

Icon Kiln 是原生 macOS 图标制作应用。当前本机测试版支持打开 PNG，选择 64、128、256、512 或 1024 像素，在棋盘格上预览，再通过系统保存面板导出。图片始终在这台 Mac 处理。原图按比例居中，方形画布的空白处保持透明；切换尺寸会从原图重新生成。

## 使用本机测试包

解压 `dist/macos/Icon-Kiln-macOS-arm64.zip`，双击 **Icon Kiln.app**。「选择 PNG…」支持不超过 8 MiB、1600 万像素的图片。「导出 PNG…」保存当前预览对应的成品，「清除」释放当前素材和预览。也可以用 ⌘O 打开、⌘S 导出。

当前验证机型为 Apple Silicon，系统为 macOS 27.2.1。构建目标最低为 macOS 14，旧系统与 Intel 实机待验。包使用本地临时签名。所有里程碑完成并验收后，再发布正式 GitHub Release。

## 从源码构建和检查

在装有 Xcode 或 Swift 5.9+ macOS 工具链的 Mac 上，从仓库根目录运行：

```sh
swift test
bash scripts/package-macos.sh
open "dist/macos/Icon Kiln.app"
```

脚本生成适用于构建机架构的 .app 和 ZIP，并校验应用签名。使用应用本身只需 macOS。SwiftUI 窗口和系统文件面板在 [Sources/IconKiln](Sources/IconKiln)，PNG 解码、缩放和编码在 [Sources/IconKilnCore](Sources/IconKilnCore)。

**独立验收。** 解压 ZIP 并启动其中的应用，选择 [256 × 128 透明色块样本](tests/fixtures/alpha-bands.png)，将输出尺寸改为 128 × 128，导出至自选目录。使用 Node.js 22.18+ 执行以下开发检查：

```sh
npm ci
node scripts/check-native-png.mjs "/导出目录/icon-128.png"
npm test
```

pngjs 解码应得到 128 × 128 和 Alpha 采样 0、0、128、255。另用伪装成 PNG 的文件检查错误提示，再打开有效图片验证可继续操作。npm test 运行贡献规范检查样例；原生应用的测试入口为 swift test。

## M1 分层图标实验

[Apple 工具链实验与兼容矩阵](experiments/apple-icon/README.md)记录三组样本的 Icon Composer 回读、Xcode 编译和 26/27 世代对照。图层编辑、模板、ICNS 和 .icon 的用户导出按[里程碑](AGENTS.md#实施顺序)推进。

## 从 Web 原型迁移

当前产品入口为本机应用，原 PNG 文件可直接重新打开。历史临时预览、HTTP 下载地址和会话凭据不用于原生应用。需要复现旧版的同源 API、浏览器回归或 Render 配置时，使用[最后的 Web 版本](https://github.com/BlankC6874/icon-kiln/tree/db7827c9bc3e92b0c035c2f2840bde216d41b52e)。
