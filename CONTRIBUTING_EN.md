# Contributing to Icon Kiln

[简体中文](CONTRIBUTING.md) · English · [Project home](README_EN.md) · [Build and verification](Docs/BUILDING_EN.md)

**Every PR needs a development log entry in both Chinese and English, with links to both entries in the initial PR description.** This includes drafts and documentation-only PRs. The user guide example shows how to [run checks](#make-and-verify-your-change), [make the two commits](#commit-the-change-then-the-development-logs), [generate links and open a PR](#open-a-pr) or [update an open PR](#update-an-open-pr).

## Start a branch from upstream

You can check documentation locally without a Mac. Install Git, Node.js 22.18 or later and npm. Run the examples in Bash or Zsh. Updating an open PR also requires an authenticated GitHub CLI.

Fork [Icon Kiln](https://github.com/BlankC6874/icon-kiln) on GitHub. Replace `YOUR-LOGIN` with your GitHub username and choose a branch name in place of `docs/example`.

```sh
git clone https://github.com/BlankC6874/icon-kiln.git
cd icon-kiln
git remote add fork https://github.com/YOUR-LOGIN/icon-kiln.git
git fetch --tags origin main
git switch --no-track -c docs/example origin/main
npm ci
```

Run all remaining commands from the repository root. The [PR check](Scripts/CheckChangelog.mjs) uses `origin/main` to identify new entries. Checking the logs also requires full Git history and release tags. In an existing checkout, use `git remote -v` to verify that `origin` points to upstream and `fork` to your copy. If `origin` already points to your fork, you can follow the example in a separate directory.

## Make and verify your change

Give reviewers steps they can repeat and a result to look for. For a bug fix, explain how to trigger the problem and cover it in the [tests](Tests). Use only samples you can share publicly and original artwork for regression tests. Keep build output in `dist/` and verification files in `test-results/` locally.

| What changed | What to update or verify |
| --- | --- |
| Documentation or file paths | Update both languages in the same commit. When adding, removing, moving or repurposing files, update the [Chinese](Docs/README.md#仓库结构) and [English](Docs/README_EN.md#repository-structure) trees, including parent directories. Use spaces to align the `#` markers across both trees. Stage new paths with `git add` before checking. |
| [Editor](Sources/IconKiln) | Read the [design guide](Docs/DESIGN.md) first. Follow the [UI walkthrough](Docs/DESIGN.md#工作台界面走查) in the packaged app in both languages. Check regular and narrow windows, keyboard access and VoiceOver. Distinguish preview effects from changes to the exported image. |
| [Image processing, projects or exports](Sources/IconKilnCore) | Use the [export fixtures](Docs/BUILDING_EN.md#verify-exports) to check affected formats. The [legacy project](Docs/BUILDING_EN.md#transparency-and-legacy-projects) should yield alpha samples of 0, 0, 128 and 255 in a 128 px PNG. For project format changes, test with both old and new versions. Test app icon restoration only on disposable, writable copies. |

For app, build or packaging changes, install Xcode and the macOS SDK on a Mac with Apple silicon. Run the following commands from a clean checkout of your changes. The minimum deployment target is macOS 14. Packaging replaces the test app, ZIP and checksum in `dist/macos/`. Save your work and quit the previous test build first.

```sh
swift test
bash Scripts/PackageMacOS.sh
```

Unzip `dist/macos/icon-kiln-macos-arm64.zip`, launch the extracted `Icon Kiln.app` and repeat the [checks for your change](AGENTS.md#按改动范围验收) (in Chinese). Remove the temporary copy when done.

For significant changes to user workflows, compatibility, platform support or building from source, also update **未发布 / Unreleased** in the [Chinese](CHANGELOG.md) and [English](CHANGELOG_EN.md) changelogs. Use matching bullet lists in the [prescribed category order](AGENTS.md#变更日志). Reserve **Fixed** for bugs in published versions. Documentation cleanup, test archiving and routine CI maintenance need only a development log entry in each language.

Stage only the files for your change. For example, after editing both user guides, run `git add Docs/USER_GUIDE.md Docs/USER_GUIDE_EN.md`. Even a wording change needs link and whitespace checks. Check both file trees if they changed. We recommend running the following checks together and resolving any errors before committing.

```sh
npm test
npm run check:readme
npm run check:docs
node Scripts/CheckChangelog.mjs --local
git diff --check
git diff --cached --check
```

`npm test` runs test cases for the checkers. The other commands check both trees, local links and anchors in tracked Markdown, the four log files in your working tree and whitespace in your changes. Check external links and example commands separately. After committing the logs, [check the PR description](#open-a-pr) too.

## Commit the change, then the development logs

Write commit and PR titles on one line in Chinese and English, separated by ` / `. Use separate paragraphs for each language in the body. For each independent change, verify it, review the staged files, commit and get the short ID and full SHA.

```sh
git diff --cached --stat
git commit -m "补充 PNG 导出步骤 / Document PNG export steps"
git rev-parse --short=7 HEAD
git rev-parse HEAD
```

For each independent change, add an entry to the [Chinese](Docs/DEVELOPMENT_LOG.md) and [English](Docs/DEVELOPMENT_LOG_EN.md) development logs. Group new entries immediately after the historical index’s `</details>` and before the first existing entry. Preserve the existing text and order. Replace `SHORT` and `FULL` with the two `git rev-parse` outputs, respectively. Adapt the date, title and text. Match the dates, order, implementation commits and sections across languages.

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

Each **工作内容 / Changes** section needs at least one repository link relative to `Docs/`. If the change affects existing users or deployments, add `### 兼容与迁移` and `### Compatibility and migration` at the end of the respective entries. Describe the impact and any action needed. Recheck the documentation and logs, then commit both logs together.

```sh
git add Docs/DEVELOPMENT_LOG.md Docs/DEVELOPMENT_LOG_EN.md
npm run check:docs
node --test Scripts/CheckChangelog.test.mjs
node Scripts/CheckChangelog.mjs --local
git diff --cached --check
git commit -m "记录 PNG 导出说明的验证结果 / Record checks for the PNG export instructions"
```

## Open a PR

**The development log heading links to the implementation commit. The PR description links to a later commit that contains the entry.** In [PR #57](https://github.com/BlankC6874/icon-kiln/pull/57), the implementation ID is `ee85dca` and both log links use the full SHA of `6340b54`.

Once the logs are committed, run this block. It uses the repository’s [log parser](Scripts/Changelog.mjs) to write links for every new entry in both languages to a new local file and prints its path. Keep the upstream repository name in the links even when using a fork so that `--draft` can resolve them.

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

Edit the resulting `pr.md` and keep all the links. In separate Chinese and English paragraphs, explain the purpose, where to start, how to reproduce the results, what you expected, what you observed and any gaps and their impact. Run the following in the same shell. The push runs only after the check reports `Bilingual release and development logs, repository paths and PR links verified.`

```sh
git diff --check origin/main...HEAD &&
  node Scripts/CheckChangelog.mjs --draft "$run/pr.md" &&
  git push -u fork HEAD
```

On GitHub, open a PR from the feature branch on your fork to `BlankC6874/icon-kiln:main`. Use a bilingual title and paste the entire file into the PR description. Links must be clickable in the description. Comments and code blocks don’t count.

## Update an open PR

Editing the description and pushing commits each trigger the log check. **Update the description before pushing.** These steps cover adding commits to an existing branch.

1. Sign in to GitHub CLI with `gh auth login`. On a local branch with the same name as the PR source branch, commit the changes and both log entries.
2. Run only the link generation block in [Open a PR](#open-a-pr). It generates links for the entire PR again.
3. In the new `pr.md`, keep the original links from the live description for existing entries. Use the generated links for new entries. Retain and update the text in both languages. This lets the previous commit pass the check before you push.

Replace `42` with the upstream PR number. These commands check the proposed description against both the current remote PR head and your local `HEAD`.

```sh
git fetch fork
GH_REPO=BlankC6874/icon-kiln node Scripts/CheckChangelog.mjs --pr 42 --draft "$run/pr.md"
```

Once the check passes, save the new PR description on GitHub. Omit `--draft` to check the live description and push to your fork if it passes.

```sh
GH_REPO=BlankC6874/icon-kiln node Scripts/CheckChangelog.mjs --pr 42 && git push fork HEAD
```

Remove temporary links after pushing and check CI for the latest commit. If you changed a heading or a rebase changed implementation IDs, update both logs and keep both sets of links during preflight. See the [full procedure](AGENTS.md#本地检查和-pr-链接) in Chinese.

## Troubleshoot CI failures

| Check | What to look for |
| --- | --- |
| [readme-tree](.github/workflows/readme-tree.yml) | Compare `git ls-files` with both trees and document paths. Check capitalization, parent directories, the column of each `#` and heading anchors. |
| [changelog-format](.github/workflows/changelog.yml) | A successful `--local` check leaves the PR description unchecked. Use the reported commit, file, line and anchor to verify that the linked revision contains the full heading in the right language. For missing commits, fetch the upstream and fork branches and upstream release tags. |
| [Test and package](.github/workflows/macos.yml) | Even documentation-only PRs run tests and packaging on `macos-15` and `macos-26`. Check the failing step, runner and Xcode version, then follow the [build instructions](Docs/BUILDING_EN.md#build-the-mac-app) to reproduce the failure. |
