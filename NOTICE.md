# Icon Kiln

Copyright © 2026 Icon Kiln contributors. Icon Kiln is distributed under the GNU General Public License, version 3 only (SPDX: GPL-3.0-only), without warranty. The application includes the full text of the license. Each binary release is published alongside the corresponding source and build scripts. [License](LICENSE) · [Source and releases](https://github.com/BlankC6874/icon-kiln/releases)

Icon Kiln 由项目贡献者按 GNU 通用公共许可证第 3 版（仅此版本）分发，不提供担保。安装包随附许可全文，对应版本的源码和构建脚本可从同一发布页取得。

## Artwork and tools / 素材与工具

- The project provides the geometric SVGs, transparency fixtures, and geometric logo. The app icon is resized from that logo. The bowl photograph is a generated sample; the prompt and tool are recorded in the [experiment notes](experiments/apple-icon/README.md). 仓库自带几何 SVG、透明度样本及 Logo，应用图标由该 Logo 缩放生成。碗的图片为生成样本，实验记录含工具与提示词。
- The app uses macOS frameworks, system fonts and system symbols at runtime. Apple’s Icon Composer and Xcode are used to verify editable icon packages. 项目在运行时使用系统框架、字体和符号，分层图标由 Apple 工具验收。
- JavaScript packages are development and verification dependencies. See the [lockfile](package-lock.json) for exact versions and declared licenses. The Mac app ships its Swift executable and resources. JavaScript 依赖用于开发与独立验收，锁文件列有版本和许可。
