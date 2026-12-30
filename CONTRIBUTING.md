# 为 Icon Kiln 做贡献

简体中文 · [English](CONTRIBUTING_EN.md) · [项目首页](README.md) · [构建与验收](Docs/BUILDING.md)

**每个 PR 都要更新中英文工程记录，并在创建 PR 时链接两版新条目**，纯文档和草稿 PR 也一样。下文以修订使用指南为例，演示如何[运行检查](#修改并验证)、[分两次提交](#先提交改动再提交工程记录)、[生成链接并新建 PR](#新建-pr)或[更新已有 PR](#更新已有-pr)。

## 从 fork 建立分支

只改文档时，本地检查无需 Mac。请准备 Git、Node.js 22.18 或更高版本和 npm，在 Bash 或 Zsh 中运行示例。更新已有 PR 时还需要登录 GitHub CLI。

先在 GitHub 上 fork [Icon Kiln](https://github.com/BlankC6874/icon-kiln)。将 `YOUR-LOGIN` 换成你的 GitHub 用户名，按需替换示例分支名 `docs/example`。

```sh
git clone https://github.com/BlankC6874/icon-kiln.git
cd icon-kiln
git remote add fork https://github.com/YOUR-LOGIN/icon-kiln.git
git fetch --tags origin main
git switch --no-track -c docs/example origin/main
npm ci
```

后续命令都在仓库根目录运行。[PR 预检脚本](Scripts/CheckChangelog.mjs)用 `origin/main` 计算本次新增的记录，校验日志还需要完整的 Git 历史和发布标签。已有本地副本时，用 `git remote -v` 确认 `origin` 指向上游，`fork` 指向自己的仓库。如果 `origin` 已指向自己的 fork，可在另一目录按示例重新克隆。

## 修改并验证

每项改动都应有一套别人能复现的操作和预期结果。修复问题时，写清触发条件，并在[测试](Tests)中覆盖相关场景。只使用可公开的样本，回归图案请用原创素材。构建产物和验收记录分别放在本地的 `dist/` 和 `test-results/`。

| 改动范围 | 需要同步或验证的内容 |
| --- | --- |
| 文档或文件路径 | 中英文文档在同一提交中更新。增删、移动文件或改变职责时，更新[中文文件树](Docs/README.md#仓库结构)和[英文文件树](Docs/README_EN.md#repository-structure)，包括父目录。用空格对齐两份文件树的 `#`，先用 `git add` 暂存新文件再检查。 |
| [工作台](Sources/IconKiln) | 先读[设计规范](Docs/DESIGN.md)。在打包应用中按[界面走查](Docs/DESIGN.md#工作台界面走查)验证中英文、常规和窄窗口、键盘及 VoiceOver，区分预览效果与导出结果。 |
| [图像处理、项目或导出](Sources/IconKilnCore) | 按[导出验收](Docs/BUILDING.md#复跑导出验收)用样本复验受影响的格式。检查[旧项目透明度](Docs/BUILDING.md#透明度与旧项目)，128 px PNG 的 Alpha 采样应为 0、0、128、255。项目格式变更还要验证新旧版互读。恢复应用图标只用可写的测试副本。 |

改动应用、构建或打包时，在搭载 Apple 芯片的 Mac 上安装 Xcode 和 macOS SDK，使用干净源码运行以下命令。最低部署目标是 macOS 14。打包会替换 `dist/macos/` 中的测试版、ZIP 和校验文件，请先保存改动并退出旧测试版。

```sh
swift test
bash Scripts/PackageMacOS.sh
```

解压 `dist/macos/icon-kiln-macos-arm64.zip`，从中启动 `Icon Kiln.app`，按[改动范围](AGENTS.md#按改动范围验收)复验。结束后清理解压的临时副本。

**影响用户操作、兼容性、平台支持或源码构建方式的重要变化**也要写入[中文变更日志](CHANGELOG.md)和[英文变更日志](CHANGELOG_EN.md)的「未发布 / Unreleased」区。按[分类顺序](AGENTS.md#变更日志)用无序列表逐项对应。「修复」只收录已发布版本的问题。文档整理、测试归档和常规 CI 维护只写工程记录。

只暂存本次改动的文件。例如，修改两版使用指南后运行 `git add Docs/USER_GUIDE.md Docs/USER_GUIDE_EN.md`。只改说明文字也要检查文档链接和空白，改动文件树时还要检查两份文件树。建议一起运行以下检查，全部通过后再提交。

```sh
npm test
npm run check:readme
npm run check:docs
node Scripts/CheckChangelog.mjs --local
git diff --check
git diff --cached --check
```

`npm test` 运行检查脚本的测试样例。后续命令分别检查两份文件树、已跟踪 Markdown 的本地链接与锚点、工作区的四份日志和差异中的空白问题。外链和示例命令请另行核对。提交日志后还要[预检 PR 描述](#新建-pr)。

## 先提交改动，再提交工程记录

提交和 PR 标题都用一行中文和英文，中间用 ` / ` 分隔。正文按语言分段。每项独立改动验证后，核对暂存内容并提交，再取出它的短 ID 和完整 SHA。

```sh
git diff --cached --stat
git commit -m "补充 PNG 导出步骤 / Document PNG export steps"
git rev-parse --short=7 HEAD
git rev-parse HEAD
```

每项独立改动在[中文工程记录](Docs/DEVELOPMENT_LOG.md)和[英文工程记录](Docs/DEVELOPMENT_LOG_EN.md)中各写一条。把新条目连续插在历史索引 `</details>` 后、第一条旧记录前，保留原有内容和顺序。用上面两条 `git rev-parse` 的输出依次替换 `SHORT` 和 `FULL`，再替换日期、标题和正文。两版日期、顺序、实现提交和章节须一致。

```md
## YYYY-MM-DD · 补充 PNG 导出步骤 · [SHORT](https://github.com/BlankC6874/icon-kiln/commit/FULL)

### 工作内容

[使用指南](USER_GUIDE.md)说明如何选择 PNG 尺寸并导出。

### 验证

填写环境、命令或操作、预期与实测结果，以及还有哪些情况待验证。
```

```md
## YYYY-MM-DD · Document PNG export steps · [SHORT](https://github.com/BlankC6874/icon-kiln/commit/FULL)

### Changes

The [user guide](USER_GUIDE_EN.md) explains how to select a PNG size and export the image.

### Verification

Describe the environment, steps, expected and actual results, and any remaining gaps.
```

「工作内容 / Changes」至少包含一个相对于 `Docs/` 的仓库链接。影响现有用户或部署时，在末尾加 `### 兼容与迁移` 和 `### Compatibility and migration`，说明影响及处理步骤。重新运行文档和日志检查，单独提交两份工程记录。

```sh
git add Docs/DEVELOPMENT_LOG.md Docs/DEVELOPMENT_LOG_EN.md
npm run check:docs
node --test Scripts/CheckChangelog.test.mjs
node Scripts/CheckChangelog.mjs --local
git diff --cached --check
git commit -m "记录 PNG 导出说明的验证结果 / Record checks for the PNG export instructions"
```

## 新建 PR

**工程记录的标题链接到实现提交，PR 描述链接到已包含该条目的日志提交。** 例如 [PR #57](https://github.com/BlankC6874/icon-kiln/pull/57) 的实现 ID 是 `ee85dca`，两条工程记录链接使用 `6340b54` 的完整 SHA。

提交日志后运行以下命令。它用仓库的[日志解析器](Scripts/Changelog.mjs)生成每条新增记录的中英文链接，存入新的本地文件，并打印文件路径。即使从 fork 提交，也请保留链接中的上游仓库名，方便 `--draft` 识别。

```sh
git fetch --tags origin main
run=$(node Scripts/NewTestRun.mjs pr)
node --input-type=module > "$run/pr.md" <<'NODE'
import { execFileSync } from 'node:child_process'
import { editions, parseLog } from './Scripts/Changelog.mjs'
const git = (...args) => execFileSync('git', args, { encoding: 'utf8' }).trim()
const head = git('rev-parse', 'HEAD')
const base = git('merge-base', 'origin/main', head)
for (const { development: file } of editions) {
  const entries = ref => parseLog(git('show', ref + ':' + file)).entries
  const old = new Set(entries(base).map(entry => entry.anchor))
  for (const { title, anchor } of entries(head)) {
    if (!old.has(anchor)) console.log(`- [${title}](https://github.com/BlankC6874/icon-kiln/blob/${head}/${file}#${anchor})`)
  }
}
NODE
printf '%s\n' "$run/pr.md"
```

编辑输出的 `pr.md`，保留全部链接。中英文各写一段，说明目的、复验入口和步骤、预期与实际结果、待验项及其影响。在同一终端运行以下命令。预检输出 `Bilingual release and development logs, repository paths and PR links verified.` 后才会推送。

```sh
git diff --check origin/main...HEAD &&
  node Scripts/CheckChangelog.mjs --draft "$run/pr.md" &&
  git push -u fork HEAD
```

在 GitHub 上从自己 fork 的功能分支向 `BlankC6874/icon-kiln:main` 创建 PR。使用双语标题，将文件全文粘贴到 PR 描述中。链接要能直接点击，放在评论或代码块里不会通过检查。

## 更新已有 PR

编辑描述和推送提交都会触发日志检查。**先更新描述，再推送。** 以下步骤适用于追加提交。

1. 用 `gh auth login` 登录 GitHub CLI。在与 PR 源分支同名的本地分支上提交改动和两版记录。
2. 只运行[新建 PR](#新建-pr)中生成链接的代码块。它会重新生成整个 PR 的链接。
3. 在新的 `pr.md` 中，原有条目沿用线上描述中的链接，新增条目用刚生成的链接。保留并更新两种语言的正文。这样推送前的提交也能通过检查。

将 `42` 换成上游 PR 编号。以下命令用同一份候选描述检查远端当前提交和本地 `HEAD`。

```sh
git fetch fork
GH_REPO=BlankC6874/icon-kiln node Scripts/CheckChangelog.mjs --pr 42 --draft "$run/pr.md"
```

通过后，在 GitHub 上保存新的 PR 描述。去掉 `--draft` 读回线上描述，复检通过后推送到自己的 fork。

```sh
GH_REPO=BlankC6874/icon-kiln node Scripts/CheckChangelog.mjs --pr 42 && git push fork HEAD
```

推送后清理过渡链接，核对最新提交的检查结果。如果改过标题或变基导致实现 ID 改变，按[日志验收流程](AGENTS.md#本地检查和-pr-链接)同步两版记录，预检期间暂时保留新旧两套链接。

## 排查 CI 失败

| 检查 | 先核对什么 |
| --- | --- |
| [readme-tree](.github/workflows/readme-tree.yml) | 用 `git ls-files` 对照两份文件树和文档路径，核对大小写、父目录、`#` 所在列及章节锚点。 |
| [changelog-format](.github/workflows/changelog.yml) | `--local` 通过后仍需检查 PR 描述。按报错中的提交、文件、行号和锚点检查，确认链接里的提交已包含对应语言的完整标题。缺少提交时抓取上游和 fork 的分支及上游发布标签。 |
| [Test and package](.github/workflows/macos.yml) | 纯文档 PR 也会在 `macos-15` 和 `macos-26` 上测试和打包。查看失败的步骤，对照运行环境和 Xcode 版本，按[构建步骤](Docs/BUILDING.md#构建-mac-应用)复现。 |
