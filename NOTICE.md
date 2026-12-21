# Icon Kiln

Copyright © 2026 Icon Kiln contributors. Icon Kiln is distributed under the GNU General Public License, version 3 only (SPDX: GPL-3.0-only), without warranty. The application includes the full text of the license. Each binary release is published alongside the corresponding source and build scripts. [License](LICENSE) · [Source and releases](https://github.com/BlankC6874/icon-kiln/releases)

Icon Kiln 由项目贡献者按 GNU 通用公共许可证第 3 版（仅此版本）分发，不提供担保。安装包随附许可全文，对应版本的源码和构建脚本可从同一发布页取得。

## Artwork and tools / 素材与工具

- Icon Kiln exported the [project file icon](macos/IconKilnProject.icns) using the app icon and the standard document artwork supplied by macOS. [项目文件图标](macos/IconKilnProject.icns)由 Icon Kiln 使用本应用图标和 macOS 提供的普通文档底图合成导出。
- Icon Kiln contributors created the kiln arch, firelight and glazed tile for the [editable app icon](macos/AppIcon.icon). The [classic icon artwork](macos/app-icon.png) is a macOS rendering of that document. 窑拱、炉火和釉面方砖由项目贡献者原创，可在 Icon Composer 中逐层编辑。经典图标使用 macOS 对同一作品的渲染。
- The project provides the geometric sample SVGs, transparency fixtures and sample logo. The bowl photograph is a generated sample. 仓库自带几何 SVG、透明度样本与实验 Logo。碗的图片为生成样本，提示词和工具见[实验记录 / experiment notes](Experiments/AppleIcon/README.md)。
- The app uses macOS frameworks, system fonts and system symbols at runtime. Apple’s Icon Composer and Xcode are used to verify editable icon packages. 项目在运行时使用系统框架、字体和符号，分层图标由 Apple 工具验收。
- JavaScript packages are development and verification dependencies. See the [lockfile](package-lock.json) for exact versions and declared licenses. The Mac app ships its Swift executable and resources. JavaScript 依赖用于开发与独立验收，锁文件列有版本和许可。
