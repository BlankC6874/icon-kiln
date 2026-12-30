# Icon Kiln development log

[简体中文](DEVELOPMENT_LOG.md) · English · [Changelog](../CHANGELOG_EN.md)

Each entry links to its implementation and records what we tested, what remains unverified and any migration steps. For the original file and its heading links, see the [changelog before the split](https://github.com/BlankC6874/icon-kiln/blob/5062a92731885c2980599a4667c7209533886764/CHANGELOG_en.md).

<details>
<summary>Pull requests before the split (#1–51)</summary>

The links in the first few PRs used branches that have since been deleted. These permanent links open the original entries in Chinese for [#2](https://github.com/BlankC6874/icon-kiln/blob/84217e5932a8b6b00088bb5b5375a89f6435bba5/changelog.md#2026-12-08--自动检查-pr-的变更日志) · [#3](https://github.com/BlankC6874/icon-kiln/blob/c17eda1e70c509d54e5b302f5b04471fdb27b84c/changelog.md#2026-12-08--为网页预览配置-render-免费容器部署) · [#4](https://github.com/BlankC6874/icon-kiln/blob/75da2d1e418bf03e9a781254499476b1c56732cb/changelog.md#2026-12-08--将-png-制作流程迁移到离线原生-mac-应用).

| First release containing the merge | Pull requests |
| --- | --- |
| After 1.0.6 | [#50](https://github.com/BlankC6874/icon-kiln/pull/50) [#51](https://github.com/BlankC6874/icon-kiln/pull/51) |
| 1.0.6 | [#49](https://github.com/BlankC6874/icon-kiln/pull/49) |
| 1.0.5 | [#47](https://github.com/BlankC6874/icon-kiln/pull/47) |
| 1.0.4 | [#40](https://github.com/BlankC6874/icon-kiln/pull/40) [#41](https://github.com/BlankC6874/icon-kiln/pull/41) [#42](https://github.com/BlankC6874/icon-kiln/pull/42) [#43](https://github.com/BlankC6874/icon-kiln/pull/43) [#44](https://github.com/BlankC6874/icon-kiln/pull/44) [#45](https://github.com/BlankC6874/icon-kiln/pull/45) [#46](https://github.com/BlankC6874/icon-kiln/pull/46) |
| 1.0.3 | [#36](https://github.com/BlankC6874/icon-kiln/pull/36) [#37](https://github.com/BlankC6874/icon-kiln/pull/37) [#38](https://github.com/BlankC6874/icon-kiln/pull/38) [#39](https://github.com/BlankC6874/icon-kiln/pull/39) |
| 1.0.2 | [#25](https://github.com/BlankC6874/icon-kiln/pull/25) [#26](https://github.com/BlankC6874/icon-kiln/pull/26) [#27](https://github.com/BlankC6874/icon-kiln/pull/27) [#28](https://github.com/BlankC6874/icon-kiln/pull/28) [#29](https://github.com/BlankC6874/icon-kiln/pull/29) [#30](https://github.com/BlankC6874/icon-kiln/pull/30) [#31](https://github.com/BlankC6874/icon-kiln/pull/31) [#32](https://github.com/BlankC6874/icon-kiln/pull/32) [#33](https://github.com/BlankC6874/icon-kiln/pull/33) [#34](https://github.com/BlankC6874/icon-kiln/pull/34) [#35](https://github.com/BlankC6874/icon-kiln/pull/35) |
| 1.0.1 | [#15](https://github.com/BlankC6874/icon-kiln/pull/15) [#16](https://github.com/BlankC6874/icon-kiln/pull/16) [#17](https://github.com/BlankC6874/icon-kiln/pull/17) [#18](https://github.com/BlankC6874/icon-kiln/pull/18) [#19](https://github.com/BlankC6874/icon-kiln/pull/19) [#20](https://github.com/BlankC6874/icon-kiln/pull/20) [#21](https://github.com/BlankC6874/icon-kiln/pull/21) [#22](https://github.com/BlankC6874/icon-kiln/pull/22) [#23](https://github.com/BlankC6874/icon-kiln/pull/23) [#24](https://github.com/BlankC6874/icon-kiln/pull/24) |
| 1.0.0 | [#1](https://github.com/BlankC6874/icon-kiln/pull/1) [#2](https://github.com/BlankC6874/icon-kiln/pull/2) [#3](https://github.com/BlankC6874/icon-kiln/pull/3) [#4](https://github.com/BlankC6874/icon-kiln/pull/4) [#5](https://github.com/BlankC6874/icon-kiln/pull/5) [#6](https://github.com/BlankC6874/icon-kiln/pull/6) [#7](https://github.com/BlankC6874/icon-kiln/pull/7) [#8](https://github.com/BlankC6874/icon-kiln/pull/8) [#9](https://github.com/BlankC6874/icon-kiln/pull/9) [#10](https://github.com/BlankC6874/icon-kiln/pull/10) [#11](https://github.com/BlankC6874/icon-kiln/pull/11) [#12](https://github.com/BlankC6874/icon-kiln/pull/12) [#13](https://github.com/BlankC6874/icon-kiln/pull/13) [#14](https://github.com/BlankC6874/icon-kiln/pull/14) |
| Closed without merging | [#48](https://github.com/BlankC6874/icon-kiln/pull/48) |

</details>

## 2026-12-30 · Remove duplicate contributor guide links · [62d0d45](https://github.com/BlankC6874/icon-kiln/commit/62d0d452b02bb59f0455ae9d681d0c13d7752102)

### Changes

Both contributor guides remain at the repository root and link to each other. We removed the links that the [previous change](#2026-12-30--document-fork-pull-requests-and-bilingual-development-log-checks--5d5f226) added to the READMEs, [documentation indexes](README_EN.md) and build guides. The [file trees](README_EN.md#repository-structure) still list both files.

### Verification

On macOS 27.3.1 (arm64) with Node.js 26.15.1, we compared all six documents with `origin/main`. The link targets and their order matched. Both guides still link to each other. All 33 tests in `npm test` passed, as did `npm run check:readme`, `npm run check:docs`, `node Scripts/CheckChangelog.mjs --local` and `git diff --check`.

## 2026-12-30 · Document fork pull requests and bilingual development log checks · [5d5f226](https://github.com/BlankC6874/icon-kiln/commit/5d5f226dc7cb97309f0b06e985fca6c6011c06c5)

### Changes

The [contributor guide](../CONTRIBUTING_EN.md) uses a user guide edit to show how to set up remotes, choose tests, commit the change and logs separately, and generate and check links in the PR description. The [README](../README_EN.md#build-from-source), [documentation index](README_EN.md) and [build guide](BUILDING_EN.md#check-the-documentation-and-logs) link to these instructions.

### Verification

- On macOS 27.3.1 (arm64) with Node.js 26.15.1, we ran `npm ci` in a fresh clone. The commands and sample entries matched across languages. All 33 tests in `npm test` passed. Both trees covered 121 tracked files in `npm run check:readme`. The `npm run check:docs`, `node Scripts/CheckChangelog.mjs --local` and `git diff --check` checks passed. We verified both example links against the description and commits of [PR #57](https://github.com/BlankC6874/icon-kiln/pull/57).
- We used a local Git repository as a fork and made two successive documentation changes. The first generated two links and passed `--draft`. With simulated GitHub CLI responses, `--pr` accepted both revisions when the description retained the original links and added the new ones. Omitting an English link, linking to the implementation commit or replacing the original links too early each failed as expected. We didn’t open a cross-repository PR from an external account.

## 2026-12-30 · Verify the 1.0.7 release and advance the test directory to 1.0.8 · [ee85dca](https://github.com/BlankC6874/icon-kiln/commit/ee85dca6e33a7f4d6b54fda88985e7db294f2fef)

### Changes

[Version 1.0.7, build 17](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.7) is available. The [test directory script](../Scripts/NewTestRun.mjs) and [build guide](BUILDING_EN.md) now use 1.0.8 for new runs. The app version and existing archives are unchanged.

### Verification

- After [PR #56](https://github.com/BlankC6874/icon-kiln/pull/56) merged, [macOS 15 and 26 checks on main](https://github.com/BlankC6874/icon-kiln/actions/runs/52724117084) passed. The annotated tag `v1.0.7` points to [merge commit a5f91e1](https://github.com/BlankC6874/icon-kiln/commit/a5f91e1983ab45a87ae65e97635d621a76ac63b9). On macOS 27.3.1 (arm64) with Xcode 27.3, we extracted the source archive and ran `swift test`, `npm test` and `bash Scripts/PackageMacOS.sh`. All 145 Swift tests, 33 Node tests and package checks passed.
- We exported the [two SVG layers](../Experiments/AppleIcon/Samples/) in all three iOS formats from the unzipped app. `Scripts/CheckIOSExports.sh` verified that both icon sources compiled with all three appearances for iPhone and iPad. The standalone PNG matched the default icon pixel for pixel. Both preview options produced identical PNGs and asset catalog contents. Alpha samples from a 128 px PNG exported from a legacy project were 0, 0, 128 and 255.
- We downloaded all four assets through the GitHub CLI and the public links. The files matched the local copies byte for byte and passed SHA-256 checks. All 119 files in the source ZIP matched both the tagged commit and GitHub’s source archive. The arm64 app requires macOS 14 or later. It is ad hoc signed and has not been notarized. A clean install, an upgrade from 1.0.6 build 11 and a rollback all passed file and signature checks in temporary directories.
- Live update checks found 1.0.7 from 1.0.6 build 11 and build 17 from 1.0.7 builds 12 and 16. Build 17 reported that it was up to date. `node Scripts/NewTestRun.mjs archive-check` created a directory under `test-results-1.0.8`. Checks on iPhone and iPad Home Screens, physical Macs running macOS 14 and 26, a 1× display and a full VoiceOver walkthrough remain outstanding.

### Compatibility and migration

[Replace test build 17 manually](../README_EN.md#install-update-and-roll-back). Version 1.0.6 rejected v7 as expected. It opened a compatible copy saved after resetting iOS settings in 1.0.7 and rendered the original composition correctly.

## 2026-12-30 · Update download and upgrade instructions for 1.0.7 · [69efb06](https://github.com/BlankC6874/icon-kiln/commit/69efb061ddb8375a1e7aad52ea3745c4ed4a5a85)

### Changes

The [README](../README_EN.md) now shows [the iOS icon preview in build 17](Images/EditorEn.jpg) and links to the sample SVGs, app ZIP and checksum. The [user guide](USER_GUIDE_EN.md#project-compatibility-and-rollback) explains how to save a compatible copy of a v7 project. The [build guide](BUILDING_EN.md#build-the-mac-app) lists tool versions and test coverage.

### Verification

On macOS 27.3.1 (arm64) with Xcode 27.3, we checked the screenshots, output formats and preview options against the [build 17 results](#2026-12-30--render-all-three-ios-asset-catalog-variants-with-icon-composer--0153611). All 145 tests passed with `swift test` on a clean source tree. All 33 tests in `npm test` passed, as did `npm run check:docs`, `npm run check:readme` and `git diff --check`. Public downloads and live update checks will be verified after publication.

### Compatibility and migration

Replace 1.0.7 test builds with the same build number (17) manually. Version 1.0.6 cannot open v7 projects. Before rolling back, switch to macOS in 1.0.7, click **Reset iOS Settings** if shown and save a compatible copy.

## 2026-12-30 · Keep one local test build at a stable path · [a8937c9](https://github.com/BlankC6874/icon-kiln/commit/a8937c9428558690467307bbaf6da5f182361566)

### Changes

The [contributor instructions](../AGENTS.md#本地测试版) and [build guide](BUILDING_EN.md#build-the-mac-app) now specify a single location for local testing, `dist/macos/Icon Kiln.app`. Each verified build replaces the previous app, ZIP and checksum. Remove temporary builds and extracted copies after testing. Keep test records and release archives.

### Verification

On macOS 27.3.1 (arm64), we checked the final 1.0.7 build 17 package against an earlier test package with the same build number. The final ZIP retained its SHA-256 digest after the move. Every file in the extracted app matched the copy at the fixed path. `bash Scripts/CheckMacOSPackage.sh dist/macos` passed. Once the previous test build quit normally, `open "dist/macos/Icon Kiln.app"` launched a single instance with the expected path and build number.

After cleanup, the only app named `Icon Kiln.app` under `dist/` and `test-results/` was the one at the fixed path. Checksums for the test projects, installed release executable and local release ZIPs were unchanged. We reused the verified package without changing the app or packaging script.

## 2026-12-30 · Render all three iOS asset catalog variants with Icon Composer · [0153611](https://github.com/BlankC6874/icon-kiln/commit/015361189e1e53eafb7c49bc8c36950a508c6eca)

### Changes

AppIcon.appiconset ZIP previously showed only static images. The [editor](../Sources/IconKiln/IconKilnApp.swift) now defaults to Liquid Glass. When you select Default, Dark, or Tinted under [Icon Appearance](../Sources/IconKiln/IOSAppIconEditor.swift), the [renderer](../Sources/IconKilnCore/AppleIconPreview.swift) sends the corresponding PNG to Icon Composer in a [temporary single-layer icon](../Sources/IconKilnCore/LayeredExport.swift) for the selected OS version. Brightness changes the corresponding image. Preview Hue affects only the preview. Unprocessed shows the PNG that will be exported. If the default icon contains transparent pixels, the single preview and thumbnail show Approximate Preview so you can keep editing.

The [user guide](USER_GUIDE_EN.md#create-an-appicon-for-iphone-and-ipad) explains how the catalog preview differs from the layered design. This change also updates seven Chinese and eight English strings, including OS Version and Icon Appearance. The project format, saved settings, and export structure are unchanged.

### Verification

On arm64 macOS 27.3.1 with Xcode 27.3, Swift 6.4.4, and Node.js 26.15.1, we ran `swift test`, `npm test`, and `bash Scripts/PackageMacOS.sh`. Build 17 passed 145 Swift tests, 33 Node tests, and package checks. Following the [verification steps](BUILDING_EN.md#ios-and-ipados-app-icons), we ran `bash Scripts/CheckIOSExports.sh`. Both icon sources compiled unsigned for iPhone and iPad. The 128 px legacy project export returned alpha values of 0, 0, 128, and 255.

We used two overlapping SVGs on a 2× display to check all three formats in both views and on the template card. After matching screenshots and independent ictool 27.3 (151) renders in Display P3, each of the three catalog appearances for iOS 26 and 27 was closer to the reference for its own version. All three PNGs and the manifest were byte-identical after switching previews and changing the hue. Reopening restored appearance, hue, and brightness. We also verified the transparency warning, dragging, undo, and recovery. The iPhone and iPad Home Screens, a 1× display, and full VoiceOver coverage remain unverified.

## 2026-12-30 · Clarify editor controls and help in English and Simplified Chinese · [678b14e](https://github.com/BlankC6874/icon-kiln/commit/678b14e69adef7d98a1e477dd290ca15c5ba4608)

### Changes

We reviewed 440 entries per language against the [localization guidelines](../AGENTS.md#界面命名与本地化). This change revises [28 Chinese strings](../Sources/IconKilnCore/Resources/zh-Hans.lproj/Localizable.strings) and [99 English strings](../Sources/IconKilnCore/Resources/en.lproj/Localizable.strings). It clarifies which Mac export options presets include, which settings survive artwork replacement, how batch retries work, and how to save a copy for older versions. The English help link for adaptive documents now reads How macOS Creates Document Icons. We updated the [user guide](USER_GUIDE_EN.md) and [help search tests](../Tests/IconKilnTests/AppSettingsTests.swift).

### Verification

On macOS 27.3.1 we used `plutil`, chinese-skill, and scripts to check both catalogs. Keys and format placeholders were unchanged. With the iOS wording included, we checked the extracted build 17 at window widths of 1260 and 650 points. In each language all 42 entries across eight help topics matched the packaged strings and all nine searches found the expected instructions. We checked accessibility labels without a full VoiceOver walkthrough.

## 2026-12-30 · Update iOS PNG preview labels and localization guidelines · [b92de74](https://github.com/BlankC6874/icon-kiln/commit/b92de74834b5f2e8333f31135e7d62e3a9eb578b)

### Changes

The label above the canvas now reads Preview in English. The Simplified Chinese label is unchanged. For iOS PNGs, Preview Processing offers Liquid Glass and Unprocessed. Unprocessed shows the square PNG with your layer edits intact. Updated the [English labels and help](../Sources/IconKilnCore/Resources/en.lproj/Localizable.strings) and the [user guide](USER_GUIDE_EN.md#create-an-appicon-for-iphone-and-ipad).

The [localization guidelines](../AGENTS.md#界面命名与本地化) call for verifying what each control does and what gets exported, writing each language independently and checking the controls and help in the packaged app, including in narrow windows.

### Verification

On arm64 macOS 27.3.1 with Xcode 27.3, Swift 6.4.4 and Node.js 26.15.1, we ran `swift test`, `npm test` and `bash Scripts/PackageMacOS.sh`. All 142 Swift tests, 33 Node tests and package checks passed. All 440 keys and their placeholders matched across languages.

We checked both languages in the extracted 1.0.7 build 16 at window widths of 1260 and 650 points. In the narrow window, the English label moved above the options and both remained visible. In each language, all 42 entries across eight help topics matched the localized text. Searching for the new labels returned the relevant instructions. The first automated run stalled at the save panel. In a fresh process we saved a copy, switched previews and reopened the project twice. The copy contained the same project data.

On a 2× display we compared the previews with `ictool` renders for iOS 26 and 27. All single previews measured 1024 × 1024 pixels. Both settings produced byte-identical PNGs. With `bash Scripts/CheckIOSExports.sh`, both icon sources compiled for iPhone and iPad. Full VoiceOver coverage, a 1× display and the iPhone and iPad Home Screens remain unverified.

## 2026-12-30 · Split the editor view for Swift 6.1 type checking · [8cad115](https://github.com/BlankC6874/icon-kiln/commit/8cad115503bd9b54a118bb77f07b3ca8fd9db22c)

### Changes

On [macOS 15](https://github.com/BlankC6874/icon-kiln/actions/runs/52708431211/job/163124443824), the Swift 6.1.2 compiler in Xcode 16.4 timed out while type-checking the [editor](../Sources/IconKiln/IconKilnApp.swift). Split the panes, footer, window actions, render tasks and toolbar into separate expressions while preserving layout and event order.

### Verification

On arm64 macOS 27.3.1 with Xcode 27.3 and Swift 6.4.4, `swift test` passed 142 tests and `bash Scripts/PackageMacOS.sh` verified the package. Reopened an iOS PNG project in the extracted app, checked both generations in Single Size and Multiple Sizes and switched to Export Artwork. PNG files saved from both previews matched the pre-refactor export byte for byte.

Xcode 16.4 was unavailable locally. [macOS CI](../.github/workflows/macos.yml) covers the Swift 6.1.2 compiler.

## 2026-12-30 · Switch between Apple renders and export artwork in iOS PNG previews · [5c78f48](https://github.com/BlankC6874/icon-kiln/commit/5c78f4801412fc3c793eb102c13555ae3a97656f)

### Changes

For iOS PNG, the [editor](../Sources/IconKiln/IconKilnApp.swift) requested an Apple render but always displayed the static artwork. [Preview Content](../Sources/IconKiln/IOSAppIconEditor.swift) now defaults to System Appearance for the selected iOS 26 or 27 generation. Choose Export Artwork to inspect the image that will be saved.

Single Size, Multiple Sizes and the template card switch together. Transparent source pixels block export and show a footer warning while the system preview remains available. [Verification steps](BUILDING_EN.md#ios-and-ipados-app-icons)

### Verification

On arm64 macOS 27.3.1 with Xcode 27.3, Swift 6.4.4 and Node.js 26.15.1, `swift test` and `npm test` passed 142 and 33 tests respectively. Packaged and extracted 1.0.7 build 15 using `bash Scripts/PackageMacOS.sh`. All 440 keys and placeholders matched across locales. Help text matched the resources in both languages.

Checked overlapping SVGs on a 2× display. Both generations used a 1024 × 1024 px canvas. Each system preview most closely matched the corresponding independent `ictool` 27.3 render. Gallery samples differed by generation while the source artwork stayed identical. Checks covered narrow windows, transparency blocking, platform and format changes, save and reopen, and undo state.

The PNGs exported from both views matched byte for byte. `bash Scripts/CheckIOSExports.sh` matched the PNG against the catalog default pixel for pixel. Both icon sources compiled for iPhone and iPad without signing. Simulator and device Home Screens, full VoiceOver playback, a 1× display and physical macOS 14 and 26 systems remain unverified.

### Compatibility and migration

Project formats and saved iOS options are unchanged. Preview Content is local to the current view and leaves undo history and exported files untouched. Changing platform, format or generation or reopening a project restores System Appearance. [PNG preview options](USER_GUIDE_EN.md#create-an-appicon-for-iphone-and-ipad)

## 2026-12-30 · Retire the color removal checkbox and clarify layer fitting · [923009f](https://github.com/BlankC6874/icon-kiln/commit/923009f8c119866266d012636615dcb2225f8ef1)

### Changes

Removed the color removal checkbox from the [inspector](../Sources/IconKiln/IconKilnApp.swift). The [Simplified Chinese label](../Sources/IconKilnCore/Resources/zh-Hans.lproj/Localizable.strings) for Fit Artwork to Frame now identifies the selected layer. Updated [Help](../Sources/IconKiln/HelpTopic.swift) and grouped the Chinese iOS export instructions by task. [Artwork replacement and presets](../Sources/IconKilnCore/IconProject.swift) no longer transfer the legacy effect to new artwork.

### Verification

On arm64 macOS 27.3.1 with Xcode 27.3, Swift 6.4.4 and Node.js 26.15.1, `swift test` and `npm test` passed 141 and 33 tests respectively. Packaged and extracted 1.0.7 build 14 with `bash Scripts/PackageMacOS.sh`. Both locales matched across 437 keys and their placeholders. The Simplified Chinese text passed the chinese-skill UI check.

Both button labels fit in a 650 × 590 pt window on a 2× display. Fitting and restoring the front SVG left the back layer unchanged. The 42 step descriptions in all eight Help topics matched the resources in each language. Searching found the current label and neither retired label. Full VoiceOver playback, a 1× display and physical macOS 14 and 26 systems remain unverified.

Two v1 projects differed only in the legacy flag. Six 128 px PNGs matched the expected pixels after save, reopen, replace and undo. Cross-reading and saving with the 1.0.6 and build 14 project modules preserved transparency. `CheckNativePNG.mjs` reported alpha values of 0, 0, 128 and 255. `CheckClassicExports.mjs` verified the reopened PNG and both multi-size outputs.

### Compatibility and migration

The project version rules are unchanged. Older layers and their duplicates keep the effect. To restore the source colors, choose **Replace Artwork…** and select the original file again. [Older projects](USER_GUIDE_EN.md#project-compatibility-and-rollback)

## 2026-12-30 · Restore the platform and iOS options from each project · [dad2471](https://github.com/BlankC6874/icon-kiln/commit/dad2471be9e7f52838b004b2052355ee38053cbc)

### Changes

Included [iOS settings](../Sources/IconKilnCore/IOSAppIcon.swift) in the [project](../Sources/IconKilnCore/IconProject.swift) and [edit history](../Sources/IconKiln/EditorSession.swift). Reopening restores the platform, format, design generation, appearance, hue, selected asset and both brightness levels. Mac settings stay independent. Switch to macOS to [reset iOS settings](../Sources/IconKiln/IconKilnApp.swift). Updated the [user guide](USER_GUIDE_EN.md#create-an-appicon-for-iphone-and-ipad) and [build instructions](BUILDING_EN.md#project-compatibility-and-actual-size-pngs).

### Verification

On arm64 macOS 27.3.1 with Xcode 27.3, Swift 6.4.4 and Node.js 26.15.1, `swift test` and `npm test` passed 140 and 33 tests respectively. `bash Scripts/PackageMacOS.sh` produced 1.0.7 build 13. Saved an iOS 26 project in the extracted app, quit and reopened it. The asset catalog selection, 70% hue, −20% dark brightness and +24% tinted brightness returned. All three PNGs and the manifest matched byte for byte across exports. `bash Scripts/CheckIOSExports.sh` compiled both sources for iPhone and iPad. Cross-checks with the v1.0.6 and current project readers confirmed that the older reader rejected both v7 files. The compatible copy and legacy v1 and v6 projects matched their reference renders. Simulator, mobile device and full VoiceOver checks remain open.

### Compatibility and migration

Nondefault iOS options require v7. Version 1.0.6 and 1.0.7 build 12 read v1 through v6. Switch to macOS, reset the iOS options and [save a compatible copy](USER_GUIDE_EN.md#share-a-project-with-a-106-user). Earlier projects default to macOS. Composition presets omit iOS options.

## 2026-12-30 · Size the Single Size preview for the active PNG export · [dfca31b](https://github.com/BlankC6874/icon-kiln/commit/dfca31baaf01024d4bac499764f9fed482b1523e)

### Changes

The [editor](../Sources/IconKiln/EditorSession.swift) computes the canvas from the current platform’s PNG size and the display scale. The [preview](../Sources/IconKiln/IconKilnApp.swift) checks the cached image size when switching dimensions. Updated the [preference instructions](USER_GUIDE_EN.md#inspect-actual-pixels-and-small-icons) and [design notes](DESIGN.md).

### Verification

On arm64 macOS 27.3.1 with Xcode 27.3, `swift test --filter EditorSessionTests` passed 36 tests covering 1× and 2×, all templates, platform changes and dragging. Measured 64, 128, 256, 512 and 1024 px Mac previews in both languages on a 2× display in extracted build 13. Also checked the 1024 px iOS PNG in Chinese. The narrow window retained the original dimensions and supported scrolling. The 128 px PNG from a legacy project had alpha samples of 0, 0, 128 and 255. A physical 1× display remains unverified.

## 2026-12-30 · Preserve transparent SVG colors and clarify layer controls · [33d899d](https://github.com/BlankC6874/icon-kiln/commit/33d899d4765ce60c425b1d601ac50ef88fc89c2c)

### Changes

The [image processor](../Sources/IconKilnCore/Artwork.swift) reports whether it could sample the corner. The [layer exporter](../Sources/IconKilnCore/LayeredExport.swift) now preserves eligible vectors when that corner is transparent or translucent. The [layer guide](USER_GUIDE_EN.md#editing-and-previewing) and Help use **Remove Solid Background** and **Fit Artwork to Frame** and describe color sampling, proportional scaling and original artwork retention.

### Verification

On arm64 macOS 27.3.1 with Xcode 27.3 and ictool 27.3 (151), `swift test --filter 'LayeredExportTests|testRemovingCornerColorKeepsOtherPixels'` passed ten tests. With [overlapping SVGs](../Experiments/AppleIcon/README.md), the default blue background and macOS 27 Default, enabling removal for the front layer used to change 155,677 pixels in the 1024 px icon. Substituting an equivalent PNG reproduced it. All four switch combinations now match the original controls-off baseline pixel for pixel. An opaque white corner cleared matching pixels inside and outside the artwork. A translucent corner left the artwork unchanged. This color comparison did not cover other OS versions.

## 2026-12-30 · Preview and export iPhone and iPad icons in the editor · [aaa84bb](https://github.com/BlankC6874/icon-kiln/commit/aaa84bb4f8680dd1cab7816f1c49d361c1d47677)

### Changes

Added [platform and export controls](../Sources/IconKiln/IOSAppIconEditor.swift) and [five preview contexts](../Sources/IconKiln/IOSIconGallery.swift) to the [App Icon editor](../Sources/IconKiln/IconKilnApp.swift). The menu now observes focused commands locally so the idle editor stops refreshing. Static exports check the current artwork and opacity. The layered archive remains available independently. Updated the [user guide](USER_GUIDE_EN.md#create-an-appicon-for-iphone-and-ipad) and [design notes](DESIGN.md). Set the [development version](../macos/Info.plist) to 1.0.7 build 12.

### Verification

On arm64 macOS 27.3.1 with Xcode 27.3, Swift 6.4.4 and Node.js 26.15.1, `swift test` passed 132 tests and `npm test` passed 33. `bash Scripts/PackageMacOS.sh` verified the signature, architecture and resources. Checks in the extracted app covered both languages, a 650 × 600 window, platform switching, dragging and ⌘Z, rejection of transparent pixels and ⌘S. After changing the hue readout to a percentage, rebuilt and repeated the narrow Chinese layout and all three exports. Following the [build guide](BUILDING_EN.md), `CheckIOSExports.sh` compiled both sources for iPhone and iPad and matched the standalone PNG to the default image pixel for pixel. Mac checks covered the 0, 0, 128, 255 alpha samples in `CheckNativePNG.mjs`, reopening and ten sizes in `CheckClassicExports.mjs`, two unchanged results and one retry in `CheckBatchExports.mjs`, and six renders plus a sample build in `CheckLayeredExports.sh`. Full VoiceOver, a 1× display, physical Macs running macOS 14 and 26, interactive Composer round trips and mobile device appearance remain unverified.

### Compatibility and migration

Projects still use v1 through v6 according to their content. Platform and iOS preview and export choices last for the current editing session and stay out of projects and composition presets. Clearing or reopening defaults to macOS. Switch back to macOS to copy icons or export a batch.

## 2026-12-30 · Check both icon sources in an iPhone and iPad project · [564df44](https://github.com/BlankC6874/icon-kiln/commit/564df44e4989f0643ed60a847756f9286eb015b4)

### Changes

Added a [sample Xcode project](../Experiments/AppleIcon/IOSProbe.xcodeproj/project.pbxproj), [independent decoder checks](../Scripts/CheckIOSExports.mjs) and a [build script](../Scripts/CheckIOSExports.sh). The [verification steps](BUILDING_EN.md#ios-and-ipados-app-icons) install a layered icon and an asset catalog from the same artwork in separate project copies and check the compiled primary icon declarations and resources.

### Verification

Ran `bash Scripts/CheckIOSExports.sh "$run"` with a transparent logo, a full-bleed photo and overlapping SVGs on arm64 macOS 27.3.1 with Xcode 27.3, the iPhoneOS 27.3 SDK and Node.js 26.15.1. All six unsigned builds passed. Both device families had a primary icon and three appearances. The checks rejected eight intentionally broken samples. Simulator, device and App Store submission checks remain open.

## 2026-12-30 · Separate Apple platform previews from static iOS artwork · [bd2af2d](https://github.com/BlankC6874/icon-kiln/commit/bd2af2d3d0078de1f63b53e761607b9d82f0409a)

### Changes

Added Default, Dark, Mono and Tinted previews for iOS 26 and 27 to the [Apple renderer](../Sources/IconKilnCore/AppleIconPreview.swift). The [static encoder](../Sources/IconKilnCore/IOSAppIcon.swift) creates unmasked 1024 px default, dark and grayscale tinted assets from visible layers. The brightness adjustments work independently. [Mac exports](../Sources/IconKilnCore/ClassicExport.swift) reject iOS renders.

### Verification

On arm64 macOS 27.3.1 with Xcode 27.3 and ictool 27.3 (151), `swift test` passed. Decoded 30 renders of the [Apple experiment samples](../Experiments/AppleIcon/README.md) with pngjs. Each set of ten had distinct pixels. At alpha ≥ 128, the icons measured 1024 px on each side for iOS and 824 px for Mac. [Unit tests](../Tests/IconKilnCoreTests/IOSAppIconTests.swift) covered layer opacity, transparent holes in the default image and grayscale encoding. On-device appearance remains unverified.

## 2026-12-30 · Prioritize Apple app icons and separate the bilingual notices · [444fc7e](https://github.com/BlankC6874/icon-kiln/commit/444fc7e6216d1344b9e70f57bbb8565647c02b1c)

### Changes

Updated the [contributor guide](../AGENTS.md) to prioritize iOS and iPadOS AppIcon support and defer Windows ICO. Preserved both versions of the [notices](../NOTICE.md), replacing the language headings with a horizontal rule.

### Verification

On macOS 27.3.1 with Node.js 26.15.1, `npm run check:docs` and `git diff --check` passed. Confirmed Chinese appears first, followed by English. The releases page returned HTTP 200. This change leaves app behavior unchanged.

## 2026-12-29 · Restore app download links in both READMEs · [7207617](https://github.com/BlankC6874/icon-kiln/commit/72076179c69f13c75f28e16372a3c730eddc7bb4)

### Changes

The installation steps on the [Chinese home page](../README.md) and [English home page](../README_EN.md) now link directly to the v1.0.6 app ZIP. The matching checksum link, verification command and simplified page layout remain unchanged. No app version or release asset changed.

### Verification

On macOS 27.3.1 arm64 with Node.js 26.15.1, `npm run check:docs` and `git diff --check` passed. Downloading the app ZIP and matching SHA-256 file from the GitHub Release targeted by both new links and running `shasum -a 256 -c icon-kiln-macos-arm64.zip.sha256` returned `OK`. This was a documentation-only fix; the app was not rebuilt or launched.

## 2026-12-29 · Rename the English home page to README_EN.md · [d73eaea](https://github.com/BlankC6874/icon-kiln/commit/d73eaea6a4b443acbef4d02bb0f82ece946c549e)

### Changes

The [English home page](../README_EN.md) now uses the same uppercase language suffix as the [English changelog](../CHANGELOG_EN.md). The [migration check](../Scripts/Changelog.mjs) distinguishes links to the home page from links to the [documentation index](README_EN.md) and the [user guide](USER_GUIDE_EN.md).

### Verification

On macOS 27.3.1 arm64 with Node.js 26.15.1, Git confirmed a rename with identical contents. All 33 tests in `npm test` passed, including checks for the previous remote file name and migrated section anchors. Both `npm run check:readme` and `npm run check:docs` passed.

## 2026-12-29 · Rename the English changelog to CHANGELOG_EN.md · [94d270a](https://github.com/BlankC6874/icon-kiln/commit/94d270a73ebbb170cf334423b5f0799f4f1cc1b9)

### Changes

The [English changelog](../CHANGELOG_EN.md) now uses an uppercase language suffix. The [naming rules](../AGENTS.md#文件与目录命名), home page, documentation index, development logs and [checker](../Scripts/CheckChangelog.mjs) use the new path. When updating a PR, the checker can still validate the previous remote head against its original file names.

### Verification

On macOS 27.3.1 arm64 with Node.js 26.15.1, `npm test` passed all 33 tests, including 22 log tests. Both file trees and `node Scripts/CheckChangelog.mjs --local` passed. Git confirmed that the file contents were identical. Five links to four earlier revisions kept the original spelling and resolved at those commits or tags.

## 2026-12-29 · Remove the release row from both READMEs · [6e452a1](https://github.com/BlankC6874/icon-kiln/commit/6e452a106ed5a6da60cd339d8ed9602cd2d7dd44)

### Changes

The [English](../README_EN.md) and [Chinese](../README.md) home pages no longer show the version download and release notes row between the introduction and editor screenshot. The installation steps retain the checksum link and verification command.

### Verification

On macOS 27.3.1 arm64, a diff of both READMEs confirmed that each lost one row of links and one blank line. `npm run check:docs`, `npm run check:readme` and `git diff --check` passed.

## 2026-12-29 · Check documentation links and images in CI · [ede6ac5](https://github.com/BlankC6874/icon-kiln/commit/ede6ac5f4201fbf885eff1224178946255df9914)

### Changes

Run `npm run check:docs` to check local links, images and section anchors in tracked Markdown. The [checker](../Scripts/CheckDocs.mjs) matches Git paths case-sensitively and handles Chinese anchors, repeated headings and HTML `href` and `src` attributes. The [documentation workflow](../.github/workflows/readme-tree.yml) checks both file trees and document references on PRs and pushes to main. External URLs still require separate checks.

### Verification

All 32 tests passed with `npm test` on macOS 27.3.1 arm64 and Node.js 26.15.1. The [reference tests](../Scripts/CheckDocs.test.mjs) cover old paths, incorrect case, missing images, broken anchors and encoding errors. Before these log entries were added, `npm run check:docs` verified 1,047 local references in 16 documents and `npm run check:readme` confirmed both trees covered all 110 tracked files.

## 2026-12-29 · Move guides to Docs and trim both READMEs · [322b960](https://github.com/BlankC6874/icon-kiln/commit/322b960fabeb3091185e1c40b38514ab0c5dc9b8)

### Changes

The [English](../README_EN.md) and [Chinese](../README.md) home pages each went from 337 lines to 50. Both retain downloads, checksum and installation instructions, a folder icon example, build links and credits. The [documentation index](README_EN.md) links the [user guide](USER_GUIDE_EN.md), [build and verification guide](BUILDING_EN.md), [design guide](DESIGN.md), development log and full file tree. The [naming rules](../AGENTS.md#文件与目录命名) cover file names and language suffixes in `Docs/`.

The [log checker](../Scripts/Changelog.mjs) compares historical entries after relocating relative links. The [PR link checker](../Scripts/CheckChangelog.mjs) still accepts permalinks to the original files in earlier commits.

### Verification

On macOS 27.3.1 arm64 with Xcode 27.3, a clean archive of this commit passed all 121 tests with `swift test`. Both `bash Scripts/PackageMacOS.sh` and `bash Scripts/CheckMacOSPackage.sh dist/macos` passed. Checks on the extracted app covered icons, both localizations, signature, project association, license and notices. The GUI walkthrough was not repeated for this migration.

Each development log had 159 entries before the move. A comparison confirmed the same titles, order and text apart from relative link destinations. Both screenshots were byte-identical to their originals. All five layer assets in the two Icon Composer manifests resolved. We checked the 248 original distinct external URLs against Git objects, the GitHub API and public pages, plus the new checksum download link. We did not download the release archive again.

## 2026-12-29 · Revise Simplified Chinese copy in the editor, Settings and Help · [20b211f](https://github.com/BlankC6874/icon-kiln/commit/20b211f733919e8b1c69dc42746377ca67fdd325)

### Changes

The [Simplified Chinese interface](../Sources/IconKilnCore/Resources/zh-Hans.lproj/Localizable.strings) uses consistent control names in the editor, batch sheet and accessibility hints. [Settings](../Sources/IconKiln/AppSettings.swift) explains that fitting applies to newly imported app icons and actual-size PNG previews apply to three template families in Single Size. The [offline guide](../Sources/IconKiln/HelpTopic.swift) includes searchable menu names and the steps for handling extensions, Adaptive Document and locked layers before opening a copy in 1.0.5. The [Chinese README](USER_GUIDE.md#手动导出自适应文档图标106) identifies the old and new help links.

### Verification

On macOS 27.3.1 arm64 with Xcode 27.3, we checked the extracted translations using `chinese_lint.py --kind prose --style ui --fail-level warning` from chinese-skill 1.4.0. We revised 157 of 418 entries and resolved all 32 findings. Both catalogs have matching keys and placeholders. All existing shortcuts remain intact. All 121 tests passed with `swift test`, and `bash Scripts/PackageMacOS.sh` verified the archive.

We launched the unzipped app in Simplified Chinese and English and checked the 650-point-wide editor, batch sheet, five Settings tabs and eight Help topics. In each language, all 42 `help.*` entries matched the accessibility text. Nine searches returned the expected content in the Chinese guide. A temporary text layer confirmed locking and unlocking with ⌘L, cancelling a clear and clearing without saving. We did not trigger every error and restore confirmation or listen to a full VoiceOver walkthrough.

## 2026-12-29 · Credit the writing and changelog resources in both READMEs · [95de740](https://github.com/BlankC6874/icon-kiln/commit/95de7407abcd5dcb7c215acaa2a62c4f5d8f4c91)

### Changes

[Special thanks in Chinese](../README.md#特别鸣谢) and [Credits in English](../README_EN.md#credits) link to the chinese-skill repository and the Keep a Changelog website. They explain how these resources helped us review Simplified Chinese copy and organize the [changelog](../CHANGELOG_EN.md) by release. Both READMEs now list the correct total of eight offline topics.

### Verification

We verified the GitHub repository, both language editions of Keep a Changelog 1.1.0 and the [Help menu](../Sources/IconKiln/HelpGuide.swift). With Node.js 26.15.1, `npm run check:readme` confirmed that both trees cover all 102 tracked files. The new Chinese paragraphs passed the chinese-skill README checks, and `git diff --check` passed.

## 2026-12-29 · Link each release to its published download checks · [662cb69](https://github.com/BlankC6874/icon-kiln/commit/662cb69bb07d4c5cebb618343b89c8e4fd45f81a)

### Changes

In the [changelog](../CHANGELOG_EN.md#106---2026-12-22), **Post-release checks** links to verification of published downloads for 1.0.1 through 1.0.6. The 1.0.4 link identifies [build 6 as the scope of the checks](DEVELOPMENT_LOG_EN.md#2026-12-17--verify-the-104-release-and-advance-the-test-archive--19eb6bb). The [contribution guide](../AGENTS.md#变更日志) and [log rules](../Scripts/Changelog.mjs) require both languages to link to the same verification entry.

### Verification

On macOS 27.3.1 arm64 with Node.js 26.15.1, all 24 tests in `npm test` passed. The [rule tests](../Scripts/CheckChangelog.test.mjs) reject missing translations, repeated links, wrong languages and mismatched records. We used `git merge-base --is-ancestor` to check each verification commit against its release commit, using build 6 for 1.0.4. The `node Scripts/CheckChangelog.mjs --local`, `npm run check:readme` and `git diff --check` checks passed. We found no separate download check for 1.0.0 and kept the link to its installation and rollback tests.

## 2026-12-29 · Clarify when to update manually in both changelogs · [5cce90b](https://github.com/BlankC6874/icon-kiln/commit/5cce90b810d0bd339b76d4eb5176123d3bfd39bc)

### Changes

The [English](../CHANGELOG_EN.md) and [Chinese](../CHANGELOG.md) changelogs describe the seven releases in terms of user actions. Version 1.0.4 separates the VoiceOver fix in build 7 from the update instructions for build 6. Versions 1.0.5 and 1.0.6 identify the test builds that need manual replacement. The new app icon in 1.0.1 has its own entry.

### Verification

On macOS 27.3.1 arm64 with Node.js 26.15.1, `node Scripts/CheckChangelog.mjs --local` and `git diff --check` passed. Checks against the tagged interface strings in both languages covered labels including **Check for updates at launch**, **Show PNG previews at actual size** and **Adaptive Document**. The Chinese wording check passed. Both changelogs went from 62 to 63 items with matching categories and order in each release. We did not reinstall previous versions for this documentation change.

## 2026-12-29 · Check both pairs of logs locally and in CI · [611e2ff](https://github.com/BlankC6874/icon-kiln/commit/611e2ff0ba76751ed828f2d363a8a3b272f58135)

### Changes

The [log rules](../Scripts/Changelog.mjs) check release notes and development entries separately. The [command-line check](../Scripts/CheckChangelog.mjs) reads builds from Git tags and verifies development entries and PR links in both languages. Use `--draft` to check a description before opening a PR. The [workflow](../.github/workflows/changelog.yml) also checks all four files after a merge to main. See the [contribution rules](../AGENTS.md#changelog-条目验收) and [local checks](../README_EN.md#build-from-source).

### Verification

On macOS 27.3.1 arm64 with Node.js 26.15.1, `node --test Scripts/CheckChangelog.test.mjs` passed 17 rule tests. All 23 tests in `npm test` passed. Both trees in `npm run check:readme` covered 102 files. The `node Scripts/CheckChangelog.mjs --local` and `git diff --check` checks passed.

An isolated Git copy simulated the initial migration, routine maintenance and an Unreleased change. Both `--draft` and the PR event check accepted complete bilingual links. Omitting an English link, linking to a commit that predates an entry, missing a new entry or editing archived text produced an error with a file and line number. Reviewers still verify meaning and publication dates.

### Compatibility and migration

New PRs link to both development entries for every implementation. Maintenance alone can leave Unreleased empty. For existing PRs, continue checking and updating the description before pushing commits.

## 2026-12-29 · Clarify project rollback and updates within a release · [f6831de](https://github.com/BlankC6874/icon-kiln/commit/f6831de3ac79971c6fc783156ec10e10794728bc)

### Changes

The [changelog](../CHANGELOG_EN.md#106---2026-12-22) and [installation guide](../README_EN.md#install-update-and-roll-back) give separate instructions for saving v5 and v6 projects for 1.0.5. The [file lifecycle](../AGENTS.md#文件生命周期) covers the effect of retained extension labels. The notes also explain when restoring an imported icon requires a matching backup and how to install 1.0.4 build 7 over build 6.

### Verification

On macOS 27.3.1 arm64 with Xcode 27.3 and Swift 6.4.4, `swift test --filter 'IconProjectTests.test(DocumentExtensionNormalizationAndProjectRollback|LockRoundTripProtectsArtworkAndPreservesRenderedPixels|RejectsCorruptAdaptiveDocumentLabelsVersionsAndLayeredFormats)|AdaptiveExportTests'` passed five tests. The [project tests](../Tests/IconKilnCoreTests/IconProjectTests.swift) confirmed that keeping a label after changing templates still requires v6. Clearing the label and selecting Plain Document with a locked layer produced v5. Unlocking restored the sample to v1. The [export tests](../Tests/IconKilnCoreTests/AdaptiveExportTests.swift) checked multi-size layouts and standalone PNGs. We did not reinstall previous releases for this documentation change.

## 2026-12-29 · Group changes by release and preserve the development history · [a1d72d3](https://github.com/BlankC6874/icon-kiln/commit/a1d72d3f37f9b571b4a8175ff291427f1cf33fc8)

### Changes

The [English](../CHANGELOG_EN.md) and [Chinese](../CHANGELOG.md) changelogs group shipped changes by release from 1.0.0 through 1.0.6. Select a version to compare it with the previous one or view the source for the first release. Each version links to downloads and verification. The [English](DEVELOPMENT_LOG_EN.md) and [Chinese](DEVELOPMENT_LOG.md) development logs preserve the original entries, implementation commits and evidence, with an index of historical PRs by version.

### Verification

On 2026-12-29, using macOS 27.3.1 arm64 and Node.js 26.15.1, we checked 62 items per language against GitHub release dates and `macos/Info.plist` from each of the seven tags. Version 1.0.4 first shipped as build 6 on December 17 and was updated to build 7 on December 18. Comparing `git show` and parsed Markdown against the [previous log](https://github.com/BlankC6874/icon-kiln/blob/5062a92731885c2980599a4667c7209533886764/CHANGELOG_en.md) confirmed that all 152 original entries per language were byte-for-byte identical with every heading anchor intact. Both `npm run check:readme` and `git diff --check` passed.

### Compatibility and migration

Of 308 changelog links in 51 historical PR descriptions, all 305 pinned links matched anchors in the referenced files. Three others referred to deleted branches. The index provides permanent links for #2, #3 and #4. The three replacements and both logs from the unmerged #48 were retrieved from GitHub and matched local Git objects. The original PR descriptions are unchanged.

## 2026-12-23 · Archive 1.0.5 and 1.0.6 release checks and advance the test directory to 1.0.7 · [869c9ab](https://github.com/BlankC6874/icon-kiln/commit/869c9ab44ab1e80ced2f9463ca360b43117b310d)

### Changes

The [test script](../Scripts/NewTestRun.mjs) now saves new runs under `test-results/test-results-1.0.7/`. The [English](../README_EN.md#build-from-source) and [Chinese](../README.md#从源码构建和检查) examples use the same path. Existing directories keep their names. The app remains at 1.0.6 build 11.

### Verification

On 2026-12-23, `node Scripts/NewTestRun.mjs cycle-start` created a new directory under 1.0.7 on macOS 27.3.1 arm64 with Node.js 26.15.0. All 15 tests in `npm test`, `npm run check:readme` and `git diff --check` passed.

Downloaded all four assets for each of [1.0.5](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.5) and [1.0.6](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.6) again with `gh release download`. All SHA-256 digests matched. Each source ZIP identified the tagged commit and matched all its files byte for byte, 91 and 99 respectively. Each tag’s [package check](../Scripts/CheckMacOSPackage.sh) verified arm64, the macOS 14 minimum, signature and resources.

The original release checks ran on macOS 27.3. Fresh installation, upgrade from the preceding version and rollback passed in temporary directories. The sample project and backup stayed unchanged. The update results below reflect what was live on each release date.

- **2026-12-18 · 1.0.5 build 8**. The [release CI run](https://github.com/BlankC6874/icon-kiln/actions/runs/50250465920) and [verification in #48](https://github.com/BlankC6874/icon-kiln/pull/48) correspond to local run `release-build-8-nCYPWi`. The update check offered 1.0.5 to 1.0.4 build 7. A simulated 1.0.5 build 7 saw build 8, which reported it was current.
- **2026-12-22 · 1.0.6 build 11**. The [release CI run](https://github.com/BlankC6874/icon-kiln/actions/runs/50998789886) and [#49](https://github.com/BlankC6874/icon-kiln/pull/49) correspond to local run `release-build-11-tEsFkk`. The live check offered 1.0.6 to 1.0.5 build 8 and build 11 to 1.0.6 builds 9 and 10. Build 11 reported it was current. Version 1.0.5 rejected v5 and v6 projects as expected. After clearing the extension, switching to Plain Document and unlocking layers, copies opened in both versions and rendered identical pixels.

Automated tests and packaging passed on macOS 15 and 26 for both releases. Interaction on physical Macs running macOS 14 and 26, a physical 1× display, a full spoken VoiceOver walkthrough and icon display in third-party apps remain unverified.

## 2026-12-22 · Open commit diffs from the changelog · [371e79e](https://github.com/BlankC6874/icon-kiln/commit/371e79e6303ae47fdcaefce4d9a2df126e01b1d9)

### Changes

Click a short commit ID in either changelog to see the files and lines changed on GitHub. The [changelog check](../Scripts/CheckChangelog.mjs) follows the [contribution guide](../AGENTS.md#changelog-条目验收) and verifies that each heading links to the full commit matching its ID.

### Verification

On macOS 27.3 with Node.js 26.15.0, all 15 tests passed with `npm test`. All 150 existing headings and six references in the body of each changelog linked to the matching Git commits. Existing entry anchors stayed the same. Both `npm run check:readme` and `git diff --check` passed.

## 2026-12-22 · Update download and upgrade instructions for 1.0.6 · [d2a582c](https://github.com/BlankC6874/icon-kiln/commit/d2a582c4617d37e9c8a3d77ecee650a0b22b4a0b)

### Changes

The [installation guide](../README_EN.md#install-update-and-roll-back) links to 1.0.6 build 11 and covers project compatibility, rollback and same-build replacement. The [Chinese guide](../README.md#安装更新与回退) and both Adaptive Document links are up to date.

### Verification

Checked [Info.plist](../macos/Info.plist) against the packaged app on macOS 27.3. All 14 Node tests, both README tree checks and the diff check passed. Public downloads and update detection are checked after publication.

### Compatibility and migration

Use **Settings → Updates** in 1.0.5. Replace the 1.0.6 build 11 test app manually because it shares the release build number. To keep editing in 1.0.5, clear the Adaptive Document extension, switch to Plain Document, unlock all layers and save a copy.

## 2026-12-22 · Export adaptive document icons and explain their limits · [9764dcb](https://github.com/BlankC6874/icon-kiln/commit/9764dcb434dd3ad46257af96c0aa4628f09b1d30)

### Changes

Choose **Document → Style → Adaptive Document** and enter an optional extension. The [renderer](../Sources/IconKilnCore/AdaptiveDocument.swift) enlarges artwork and hides the label at 16 and 32 points. Larger sizes leave room for the label. [Export](../Sources/IconKilnCore/ClassicExport.swift) and Multiple Sizes share all ten images. The editor, save panel, batch window and [offline help](../Sources/IconKiln/HelpTopic.swift) explain image selection, pasting in Finder and file associations. See the [usage guide](USER_GUIDE_EN.md#export-an-adaptive-document-icon-106).

### Verification

On Apple silicon with macOS 27.3 and Xcode 27.3, 121 Swift and 14 Node tests passed. Unzipped build 11, double-clicked a project in Finder and checked the editor, narrow windows and export guidance in both languages. All ten images in ICNS and iconset ZIP matched pixel for pixel. After applying ICNS and a single PNG to separate test copies, only ICNS retained both layouts when read back through NSWorkspace. The native project icon passed 36 size checks and 10 Quick Look comparisons. Other apps, physical 1× screens, macOS 14 and 26 and a full VoiceOver walkthrough remain unverified.

### Compatibility and migration

Adaptive Document and any retained extension label require v6. To open a copy in 1.0.5, clear the label, switch to Plain Document, unlock all layers and save a copy. The native .iconkiln icon and file association are unchanged.

## 2026-12-22 · Recheck project icons after macOS refreshes them · [cdeaf6a](https://github.com/BlankC6874/icon-kiln/commit/cdeaf6a735e52f22f3d1822c46350abc955eea8a)

### Changes

The new [project icon check](../Scripts/CheckProjectIcon.swift) verifies the default editor, captures the first draw and retries missing badges or stale standard sizes for a limited time. Follow the [local instructions](../README_EN.md#build-from-source) to compare the first and final images with Quick Look. The app’s opening behavior and icon declarations are unchanged.

### Verification

On macOS 27.3 the earlier probe exited before the icon refreshed. Isolated types reproduced cached blank and static pages. Both updated after redrawing, and a persistent blank correctly failed. Two fresh processes each found a badge on the first read of all 36 `.iconkiln` sizes. A separate comparison against Quick Look passed at ten standard sizes. The same reader sampled Preview STL files, Xcode Swift files and Xcode projects. Other macOS versions and third-party attachment views remain unverified.

## 2026-12-22 · Let macOS adapt project icons to the display size · [5bacebe](https://github.com/BlankC6874/icon-kiln/commit/5bacebe221bf4c9d5bda7066cd672790b7a69770)

### Changes

Version 1.0.6 build 10 keeps the [project type and Finder editor](../macos/Info.plist). macOS combines the app badge, folded page and extension at the requested size. The [packaging script](../Scripts/PackageMacOS.sh) drops the static document icon. The [archive check](../Scripts/CheckMacOSPackage.sh) rejects the old overrides and resource. The [editor’s Plain Document template](DESIGN.md#原生操作) is unchanged.

### Verification

On macOS 27.3 with Apple silicon and Xcode 27.3, `swift test` passed 110 tests and `npm test` passed 14. After running `bash Scripts/PackageMacOS.sh` and extracting the app, double-clicking a legacy project in Finder launched the editor at 128 px. A second double-click restored a locked layer at 256 px in the same window. Finder hid the text at 16, 24 and 32 pt and showed ICONKILN at 48, 64 and 128 pt. Quick Look also adapted the icon to its size. A separate command-line probe using `NSWorkspace.icon(forFile:)` still returned a blank folded page. Other apps, a physical 1× display and Macs running macOS 14 and 26 remain unverified.

### Compatibility and migration

The project format and identifier are unchanged. Existing files need no resave. See [opening projects in Finder](USER_GUIDE_EN.md#saving-projects-and-using-icons) to select this build.

## 2026-12-21 · Keep the displayed app icon background in presets · [c3dd906](https://github.com/BlankC6874/icon-kiln/commit/c3dd90687bf5d5a649a2af965be611ef4868d550)

### Changes

[App Icon presets](../Sources/IconKilnCore/IconProject.swift) now capture the displayed None or Color setting. Switching from a fitted app icon to a PNG previously risked adding a background.

### Verification

All seven tests passed with `swift test --filter CompositionPresetsTests` on macOS 27.3. Both swap directions kept the preset background and the destination artwork and bounds.

## 2026-12-21 · Distinguish the 1.0.6 test build from the release · [219dfc6](https://github.com/BlankC6874/icon-kiln/commit/219dfc6fa6a3faf17b9ebeef6599abc9b4c0b6c2)

### Changes

The [app bundle](../macos/Info.plist) identifies itself as 1.0.6 build 9. Follow the [source build instructions](../README_EN.md#build-from-source) to test it. The release download still offers 1.0.5.

### Verification

Ran `swift test` and `bash Scripts/PackageMacOS.sh` from clean sources on macOS 27.3 with Apple silicon and Xcode 27.3. Checked the unpacked version, arm64 binary, signature, association and ten sizes per icon. All 110 Swift and 14 Node tests passed after integration. Physical Macs on macOS 14 and 26, a physical 1× display and full VoiceOver speech remain unverified.

### Compatibility and migration

This build is for testing. No new release was published.

## 2026-12-21 · Save and apply local composition presets · [c63ebae](https://github.com/BlankC6874/icon-kiln/commit/c63ebae3f81f7d9da8e8d7acb3b6a60b0e7e4997)

### Changes

Use [Presets](../Sources/IconKiln/CompositionPresets.swift) beside Canvas to save a named [layout](../Sources/IconKilnCore/IconProject.swift). Match the image and text layers in order or save a canvas-only preset without layers. Undo in one step with ⌘Z. Deleting a preset requires confirmation.

### Verification

Saved a preset in the unpacked app on macOS 27.3 and reused a photo layout with a logo after relaunching. Verified the template, position, 128 px size, original artwork, undo and redo. Mismatched stacks and changes to locked layers were rejected without partial edits.

### Compatibility and migration

Presets stay on this Mac and omit images, text content, layer names and app icon backups.

## 2026-12-21 · Lock layers and protect batch replacement targets · [c388e8f](https://github.com/BlankC6874/icon-kiln/commit/c388e8f78e82368f60f8ae9a5e98f428d6c67856)

### Changes

Click the [padlock](../Sources/IconKiln/IconKilnApp.swift) or press ⌘L. Locked layers render normally and cannot be edited, deleted or crossed when reordering. [Batch replacement](../Sources/IconKilnCore/BatchExport.swift) skips locked images and prompts for an unlock if all visible images are locked.

### Verification

On macOS 27.3, reopened a photo project from 1.0.5, toggled the lock, undid, redid, saved and reopened. PNGs matched byte for byte. Version 1.0.5 rejected the locked file, then read the unlocked copy and exported the original pixels. Batch input selection was disabled with all visible images locked.

### Compatibility and migration

[Projects](../Sources/IconKilnCore/IconProject.swift) use v5 while any layer is locked. Older files open unlocked. To return to 1.0.5, unlock every layer and save a copy in the applicable v1–v4 format.

## 2026-12-21 · Reopen recent projects from the File menu · [b0744db](https://github.com/BlankC6874/icon-kiln/commit/b0744dbba6e36121e2bf452d217bf7d84c287c16)

### Changes

File → Open Recent keeps a [local list](../Sources/IconKiln/RecentProjects.swift) of the ten most recently opened or saved projects. Folders disambiguate identical names. Reopening uses the [existing unsaved-changes prompt](../Sources/IconKiln/EditorSession.swift). Choose Clear Menu to remove the list.

### Verification

Switched between two projects in the unpacked app on macOS 27.3. Cancelling kept a duplicate layer, undo allowed switching, and entries survived relaunch. `swift test` covered duplicate paths and names, missing and corrupt files, failed saves and clearing the list.

### Compatibility and migration

Only local project paths are stored. Clearing the list leaves files intact.

## 2026-12-21 · Reveal finished exports in Finder · [cc0a60d](https://github.com/BlankC6874/icon-kiln/commit/cc0a60d8f2eab31d332612b0950b99d7df5998bb)

### Changes

After exporting one icon or saving a [batch ZIP](../Sources/IconKiln/BatchView.swift), click [Show in Finder](../Sources/IconKiln/IconKilnApp.swift) to select it. A message explains when the file has moved.

### Verification

On macOS 27.3 exported a PNG in a 650-point window and verified the selection in Finder. Moving the file produced a missing-file message. Retrying hid the previous shortcut and saving selected the new ZIP on request. `swift test` covered failed writes and stale results after edits.

## 2026-12-21 · Suggest filenames from projects and artwork · [e84d2de](https://github.com/BlankC6874/icon-kiln/commit/e84d2de33c2a524b401f56d867bd0da76c789c6d)

### Changes

The [save panel](../Sources/IconKiln/EditorSession.swift) uses the current project name or the lowest visible image layer for new work. [Filename suggestions](../Sources/IconKiln/ExportNames.swift) add PNG sizes and distinguish ZIP contents. Both name and location remain editable.

### Verification

On macOS 27.3 the packaged app suggested `logo.iconkiln` for `logo.png`. After saving as `studio.iconkiln` it suggested `studio-128.png` at 128 px. `swift test` covered all five export formats, batch ZIPs, long names and path separators.

## 2026-12-21 · Use the Plain Document template for project icons · [51fd96e](https://github.com/BlankC6874/icon-kiln/commit/51fd96e2e89d762ff2851f9b867cc0091f1045ce)

### Changes

In Icon Kiln, select **Document → Plain Document**, import the current app and export the [project icon](https://github.com/BlankC6874/icon-kiln/blob/51fd96e2e89d762ff2851f9b867cc0091f1045ce/macos/IconKilnProject.icns) at 100% scale. The complete app icon sits on a white page with a folded corner. The [packaging script](../Scripts/PackageMacOS.sh) copies the ten-size ICNS unchanged. See the [design notes](https://github.com/BlankC6874/icon-kiln/blob/51fd96e2e89d762ff2851f9b867cc0091f1045ce/DESIGN.md#原生操作) for the settings.

### Verification

On macOS 27.3 with Apple silicon and Xcode 27.3, all 94 tests passed with `swift test` from a clean source copy. After `bash Scripts/PackageMacOS.sh`, the unzipped app reopened the icon project and exported an ICNS byte-identical to the bundled resource. Independently decoded pixels matched the iconset at all ten sizes and the standalone PNG at 1024 px.

The default handler opened both the legacy project and the new artwork. macOS displayed the new icon when the same ICNS was first registered for an isolated test type. This Mac still displayed the early test artwork for `.iconkiln`. Cache refresh and real-device checks on macOS 14 and 26 remain unverified.

### Compatibility and migration

The project format and file type identifier are unchanged. Use the app bundle with the new icon. Existing projects need no resaving.

## 2026-12-21 · Open projects from Finder with a kiln document icon · [50bc53a](https://github.com/BlankC6874/icon-kiln/commit/50bc53a51b186b7a10a77540c83e88b3aa3c9e06)

### Changes

Previously, the app declared a project type without registering a handler for Finder. The [packaged app](../macos/Info.plist) now registers as the editor for `.iconkiln`. Double-click one project to [start or bring back the editor](../Sources/IconKiln/IconKilnApp.swift). [Project loading](../Sources/IconKiln/EditorSession.swift) keeps the existing save, discard and cancel choices. Projects have a [folded-page kiln icon](https://github.com/BlankC6874/icon-kiln/blob/50bc53a51b186b7a10a77540c83e88b3aa3c9e06/macos/project-icon.svg). See the [opening instructions](USER_GUIDE_EN.md#saving-projects-and-using-icons).

### Verification

On macOS 27.3 with Apple silicon and Xcode 27.3, all 94 tests passed with `swift test` from a clean source copy. `bash Scripts/PackageMacOS.sh` verified the signature, file association and ten representations of each icon. Double-clicking a legacy project in Finder loaded its layers in the unzipped app at launch and while running. Checked both languages, a 650-point window, restoring a minimized or closed editor, saving before switching, cancellation, undo after a corrupt file and keyboard focus in sheets. Alpha samples were 0, 0, 128 and 255. Reopening the classic project preserved PNG pixels and all ten ICNS and iconset sizes matched.

Finder showed the kiln icon but retained the first test design in its local cache. The final ICNS was decoded and verified independently. A Finder refresh to the final artwork, physical Macs on macOS 14 and 26 and a full VoiceOver listening pass remain unverified.

### Compatibility and migration

The project format is unchanged. Existing files need no conversion. Use an app bundle with this change. If Finder still launches another app, choose the new Icon Kiln build under **Get Info → Open with**.

## 2026-12-18 · Update download and upgrade instructions for 1.0.5 · [432aa71](https://github.com/BlankC6874/icon-kiln/commit/432aa71d50912a7bb1d1d99677e01977582939fe)

### Changes

The [English](../README_EN.md#install-update-and-roll-back) and [Chinese](../README.md#安装更新与回退) guides link to the 1.0.5 (build 8) app ZIP, checksums and source. They explain how to check for updates from 1.0.4 and replace test copies with the same build number.

### Verification

On macOS 27.3 with Node 26.15.0, checked versions and filenames against the [bundle metadata](../macos/Info.plist) and [packaging script](../Scripts/PackageMacOS.sh). All 14 tests in `npm test`, both trees in `npm run check:readme` and `git diff --check` passed. The four GitHub assets still need download verification after publication.

### Compatibility and migration

Project formats remain v1–v4. Both test and release copies report build 8. Test users should download the release manually and quit running copies before replacing the app.

## 2026-12-18 · Unify dark Icon Kiln accents in amber · [f6d4f2b](https://github.com/BlankC6874/icon-kiln/commit/f6d4f2bf5590effc6a73ebf337543bbe20481310)

### Changes

The dark Icon Kiln [window palette](../Sources/IconKiln/WindowAppearance.swift) now uses sRGB `#FFAE41` for selected segments and the Export button, matching sliders, checkmarks and theme previews. Light mode and native macOS colors are unchanged. See the [appearance guidelines](DESIGN.md#原生操作).

### Verification

On macOS 27.3 arm64 with Xcode 27.3, a clean source build passed 93 Swift tests, 14 Node tests and packaging checks using `swift test`, `npm test` and `bash Scripts/PackageMacOS.sh`. [Palette assertions](../Tests/IconKilnTests/AppSettingsTests.swift) cover system and manual modes. In an isolated copy of the extracted app, checked Appearance, Single Size, Multiple Sizes, zoom, Folder and App Icon segments, the padding slider and Export. Active selected segments and Export showed dark text on amber. Label colors on other macOS versions still need visual checks.

## 2026-12-18 · Improve dark theme control contrast · [a560b7c](https://github.com/BlankC6874/icon-kiln/commit/a560b7cfe1ccaa16f73603158120ef8f8f3ce380)

### Changes

Regular buttons in the dark Icon Kiln theme now use [amber text](../Sources/IconKiln/WindowAppearance.swift). The [Export button and segmented pickers](../Sources/IconKiln/IconKilnApp.swift) and [multi-size zoom picker](../Sources/IconKiln/MultiSizePreview.swift) retain white labels on deep orange fills.

### Verification

On macOS 27.3, all seven tests in `swift test --filter AppSettingsTests` passed. Checked Settings, the inspector and buttons in a dark test build. With VoiceOver on, Tab moved from the scale field to its slider and both reported 120% through accessibility. Audio capture did not confirm the spoken values. A full spoken walkthrough remains open.

## 2026-12-18 · Expand offline help for appearance, pasting and batch selection · [ef600dd](https://github.com/BlankC6874/icon-kiln/commit/ef600dd3e3f6e5eb18a1506a2c42d97e6e775cfd)

### Changes

[English](../Sources/IconKilnCore/Resources/en.lproj/Localizable.strings) and [Chinese help](../Sources/IconKilnCore/Resources/zh-Hans.lproj/Localizable.strings) distinguish window settings from Icon Appearance and cover pasting images and choosing inputs. The [batch instructions](USER_GUIDE_EN.md#batch-export) explain when Next Batch is available.

### Verification

On macOS 27.3, all seven tests in `swift test --filter AppSettingsTests` passed. [Search coverage](../Tests/IconKilnTests/AppSettingsTests.swift) checks the topics returned for Appearance, ⌘V, Choose Inputs and Option. Third-party input methods remain untested.

## 2026-12-18 · Commit edits before layer commands and recheck snapping on release · [dca52e3](https://github.com/BlankC6874/icon-kiln/commit/dca52e3b2b76122a0a7211a755e62e6b2ede4d46)

### Changes

[Menu and drag handling](../Sources/IconKiln/IconKilnApp.swift) commits pending edits before changing selection or centering, ignores stale bindings and checks Option again on mouse-up.

### Verification

On macOS 27.3, changing layers from the menu kept 26% on the intended layer. Centering after entering −14% and undoing restored both offsets. Option on release preserved a two-point offset on Original and Folder. Other physical trackpads remain untested.

## 2026-12-18 · Choose a batch replacement layer and browse completed icons · [90ebc97](https://github.com/BlankC6874/icon-kiln/commit/90ebc9737b07da17ada8d2aa0e292efac2b99bc6)

### Changes

Select a visible image by row and name in the [batch panel](../Sources/IconKiln/BatchView.swift). Each [input](../Sources/IconKilnCore/BatchExport.swift) retains its layer ID. Arrow keys in the [enlarged preview](../Sources/IconKiln/BatchSession.swift) skip unfinished items. See [batch export](USER_GUIDE_EN.md#batch-export).

### Verification

On macOS 27.3, all 13 tests in `swift test --filter Batch` passed. With three identically named images, one hidden, selected row 2 and checked navigation, Esc, ⌘W, save prompts and retry after repair. `node Scripts/CheckBatchExports.mjs "$run"` verified two unchanged results and one addition. Outputs matched two 256 px references with the same layer replaced manually. Also cancelled and retried 12 items. A full 32-item run remains untested.

### Compatibility and migration

The lowest visible image remains the default. Inputs add a bottom layer when none is visible. Next Batch leaves retries unchanged. Selection stays out of project files.

## 2026-12-18 · Paste an image as a new layer · [3f43c81](https://github.com/BlankC6874/icon-kiln/commit/3f43c81409974179f84a8ec0c5620339160acb45)

### Changes

The [editor](../Sources/IconKiln/IconKilnApp.swift) reads image data only on Paste, then adds and selects a new layer. Text fields retain normal paste. [Import](../Sources/IconKiln/EditorSession.swift) preserves transparency and applies the existing format, byte, pixel and project limits. See [pasting images](USER_GUIDE_EN.md#editing-and-previewing).

### Verification

On macOS 27.3, `swift test --filter EditorSessionTests` passed 25 tests covering PNG, JPEG, static SVG, TIFF, invalid input and stale results. A test copy wired to an isolated pasteboard passed ⌘V, undo, redo and v1 save and reopen. The 256 px exports matched pixel for pixel. Text, rename and numeric fields routed paste to NSTextView. The general pasteboard was untouched. Universal Clipboard remains untested.

### Compatibility and migration

[TIFF](../Sources/IconKilnCore/Artwork.swift) becomes PNG for storage. The existing v1–v4 selection rules apply without migration.

## 2026-12-18 · Snap and center layers in the template artwork frame · [27f41a0](https://github.com/BlankC6874/icon-kiln/commit/27f41a0d5393ddaf0619d512a1e2985bf26161d3)

### Changes

[Centering commands](../Sources/IconKiln/LayerDrag.swift) reset either or both offsets while preserving scale. The [canvas](../Sources/IconKiln/IconKilnApp.swift) uses the [renderer’s](../Sources/IconKilnCore/Artwork.swift) frame center and displayed size. Hold Option to drag freely. See the [interaction notes](DESIGN.md#原生操作).

### Verification

On macOS 27.3, `swift test --filter EditorSessionTests` passed. Checks with Original, Folder and System Drive retained 120% scale and covered centering, nudges, single-drag undo, narrow actual-size previews and Option. Independently decoded 128 px PNGs differed after a move and matched exactly after snapping back. A physical 1× display remains untested.

## 2026-12-18 · Edit five percentages and reset them individually · [c215e71](https://github.com/BlankC6874/icon-kiln/commit/c215e71df94db78750f27d50b28b4fee8ae4074f)

### Changes

Click a [percentage](../Sources/IconKiln/PercentageField.swift) in the [inspector](../Sources/IconKiln/IconKilnApp.swift), enter an integer and step with ↑ or ↓. Press Return or leave the field to commit, Esc to cancel. Double-click to reset only that field. Sliders and the full reset remain. See the [editing guide](USER_GUIDE_EN.md#editing-and-previewing).

### Verification

On macOS 27.3, `swift test --filter EditorSessionTests` passed. Entered 120% scale, −27% and 21% offsets, 72% opacity and 15% padding. Verified Tab, Esc, invalid input, the 400% limit, double-click, single undo and a 650-point window. Accessibility values matched the display. Other regional number formats remain untested.

## 2026-12-18 · Choose the window theme and display mode independently · [102b9d8](https://github.com/BlankC6874/icon-kiln/commit/102b9d80ac86f4cd91f54308066bd64f8f0719c7)

### Changes

In [Settings](../Sources/IconKiln/AppSettings.swift) → Appearance, select macOS Native or Icon Kiln and separately choose System Default, Light or Dark. The [palette and previews](../Sources/IconKiln/WindowAppearance.swift) draw on the [app icon](../macos/AppIcon.icon) and keep the checkerboard neutral. See [preferences](USER_GUIDE_EN.md#inputs-language-and-help).

### Verification

On macOS 27.3, `swift test --filter AppSettingsTests` passed. Checked all six combinations across English and Chinese windows, 650-point width, the batch sheet and persistence on restart. Fixed and retested a stale background when returning from Dark to System Default. Scheduled system transitions remain untested.

### Compatibility and migration

The default is native with System Default. Preferences stay out of projects and history and do not affect Icon Appearance, copying or exports.

## 2026-12-18 · Identify the local 1.0.5 build 8 candidate · [0516358](https://github.com/BlankC6874/icon-kiln/commit/051635865271b9ee56a29ad11decbefe182c1f7d)

### Changes

[Candidate metadata](../macos/Info.plist) specifies 1.0.5 build 8. The [English](../README_EN.md) and [Chinese instructions](../README.md) retain the public 1.0.4 build 7 download.

### Verification

On macOS 27.3 arm64 with Xcode 27.3 and Node 26.15.0, ran `swift test`, `npm test`, `npm run check:readme`, `node --test Scripts/CheckChangelog.test.mjs` and `bash Scripts/PackageMacOS.sh` from a clean source snapshot and the checkout. Passed 93 Swift tests, 14 Node tests, 8 changelog examples, both trees, signing and resource checks. The extracted app exported the legacy fixture with 128 px alpha samples 0, 0, 128, 255. All ten classic sizes matched. Physical Macs running macOS 14 and 26 and a 1× display remain untested.

### Compatibility and migration

Version 1.0.4 build 7 and candidate sources exchanged v1–v4 projects with identical 256 px readback renders. Ad hoc signed, unnotarized and unreleased.

## 2026-12-18 · Detect newer builds of the same release · [1255ce4](https://github.com/BlankC6874/icon-kiln/commit/1255ce4f30c0696cc127c5597e4278a849a9e6cc)

### Changes

[Update checks](../Sources/IconKiln/AppSettings.swift) compare versions first. When they match, Icon Kiln reads [Info.plist](../macos/Info.plist) from the release tag, verifies the bundle identifier and version, and compares numeric build components. Settings → Updates and the [editor footer](../Sources/IconKiln/IconKilnApp.swift) show the available version and build and link to the release. Users can retry if the build cannot be verified. See the [update guide](USER_GUIDE_EN.md#inputs-language-and-help) and [interaction notes](DESIGN.md#原生操作).

### Verification

On macOS 27.3 (arm64, Xcode 27.3), `swift test`, `npm test`, `npm run check:readme`, `bash Scripts/PackageMacOS.sh` and `git diff --check` passed, including 84 Swift tests, 14 Node tests and package verification. [Update tests](../Tests/IconKilnTests/AppSettingsTests.swift) covered version precedence, build 9 to 10, equal and older builds, invalid metadata, startup checks and retrying after a network failure.

Temporary copies of the unpacked app ran the new code with a simulated version of 1.0.4 (build 6) against the live release. A manual check in Chinese and a startup check in English both offered build 7. Settings and the footer at minimum window width linked to the correct release. A build 7 copy reported that it was up to date. Accessibility labels were checked. Spoken VoiceOver output, a physical 1× display and Macs running macOS 14 and 26 remain unverified.

### Compatibility and migration

Published 1.0.4 builds 6 and 7 still compare version numbers only. Install a version containing this change to receive same-version build notifications. Startup checks remain off by default. For future replacement builds, the release tag and the downloadable app must carry the same version and build numbers.

## 2026-12-18 · Ship VoiceOver fixes in 1.0.4 build 7 · [0990627](https://github.com/BlankC6874/icon-kiln/commit/099062705886f1ff956dafff124c57aa3f089a5c)

### Changes

Incremented the [app build number](../macos/Info.plist) from 6 to 7 while keeping version 1.0.4. Build 7 includes the [VoiceOver percentage and preview fixes](https://github.com/BlankC6874/icon-kiln/pull/45). The [installation guide](../README_EN.md#install-update-and-roll-back) explains how to update manually and confirm the running build.

### Verification

On macOS 27.3 (arm64, Xcode 27.3), all 81 tests in `swift test` and the packaging checks in `bash Scripts/PackageMacOS.sh` passed from a clean source copy. The unpacked app opened the [v1 project](../Tests/fixtures/alpha-bands-v1.iconkiln) and showed 1.0.4 (build 7) in **Settings → Updates**. The accessibility labels included PNG, 128 px, 100% scale and 0% for the centered position. The app sources match the commit used for the [bilingual VoiceOver walkthrough](#2026-12-17--read-the-displayed-percentages-and-icon-preview-details-with-voiceover--cb06b29) on 2026-12-17. All 14 tests in `npm test`, `npm run check:readme` and `git diff --check` passed. A physical 1× display and Macs running macOS 14 and 26 remain untested.

### Compatibility and migration

The [update check](../Sources/IconKiln/AppSettings.swift) compares version numbers only. Build 6 users need to download build 7 and its new checksum manually. If you already fetched the `v1.0.4` tag, check the commit ID. Build 6 corresponds to [`7c876f9`](https://github.com/BlankC6874/icon-kiln/commit/7c876f92b00fab76689d47480a39507407e2b1d8). Project formats and export settings are unchanged.

## 2026-12-17 · Read the displayed percentages and icon preview details with VoiceOver · [cb06b29](https://github.com/BlankC6874/icon-kiln/commit/cb06b29bf567b605e8b8b051a35f8efec8adfb2d)

### Changes

All five [inspector sliders](../Sources/IconKiln/IconKilnApp.swift) share their spoken percentages with the visible text. The main image label includes composition, format and applicable size or appearance. Each [multiple-size preview](../Sources/IconKiln/MultiSizePreview.swift) identifies the composition and pixel size. See the [walkthrough](DESIGN.md#工作台界面走查) and [percentage tests](../Tests/IconKilnTests/EditorSessionTests.swift).

### Verification

On 2026-12-17 we reproduced the issue in the published 1.0.4 build on macOS 27.3. VoiceOver read 23.1% and 28.1% at 100% and 120% scale, reported a centered horizontal position as 50% and omitted the details of the main preview. We ran `bash Scripts/PackageMacOS.sh`, unpacked the fixed build and used the keyboard with VoiceOver in both Chinese and English. Scale read 100% and 120%, the center read 0%, the main preview identified PNG at 256 px and all five sizes from 16 to 256 px were distinguishable.

The walkthrough covered hiding, duplicating and renaming layers, trimming and restoring bounds, undo and redo, reopening projects, canceling a close, inspecting batch previews and retrying. `node Scripts/CheckBatchExports.mjs` confirmed that the first two images kept identical pixels and one result was added. All 81 tests passed with VoiceOver enabled in `swift test`. These results apply to the fixed build. The public release at that time was still 1.0.4 (build 6). A physical 1× display and Macs running macOS 14 and 26 remain untested.

## 2026-12-17 · Complete batches safely without a VoiceOver notification window · [4d7979f](https://github.com/BlankC6874/icon-kiln/commit/4d7979f3bdc31742b1003735e9373befbadb6ab5)

### Changes

The [batch session](../Sources/IconKiln/BatchSession.swift) checks for an application and a key window before posting a completion announcement. If either is missing, the session keeps the outputs and status message.

### Verification

With VoiceOver enabled on macOS 27.3, `swift test` crashed in the [hostless batch tests](../Tests/IconKilnTests/BatchSessionTests.swift) when the application instance was nil. All three batch session tests and the full suite of 81 Swift tests passed after the fix. In the unpacked app, VoiceOver reported two of three completed with a retry suggestion and three of three after correcting the input.

## 2026-12-17 · Center the title and navigation in both READMEs · [ac549da](https://github.com/BlankC6874/icon-kiln/commit/ac549da97da99b641fc1b0112436d7bcf21768db)

### Changes

The Icon Kiln title and the language and changelog navigation now align with the centered icon in the [Chinese README](../README.md) and [English README](../README_EN.md).

### Verification

The GitHub Markdown API preserved center alignment on both level-one headings and navigation rows. The text and all four link destinations stayed the same. Only lines 3 and 5 changed in each README. All 14 tests in `npm test`, `npm run check:readme` and `git diff --check` passed.

## 2026-12-17 · Verify the 1.0.4 release and advance the test archive · [19eb6bb](https://github.com/BlankC6874/icon-kiln/commit/19eb6bb75162595eaf50e3b487c4ebe19765eecd)

### Changes

The [test directory script](../Scripts/NewTestRun.mjs) places new runs under 1.0.5. Existing 1.0.4 runs keep their names. The app version at the time was 1.0.4 (build 6).

### Verification

[Release CI](https://github.com/BlankC6874/icon-kiln/actions/runs/50023808245) passed tests and packaging on macOS 15 and 26. Tag `v1.0.4` then pointed to [`7c876f9`](https://github.com/BlankC6874/icon-kiln/commit/7c876f92b00fab76689d47480a39507407e2b1d8). We downloaded all four [1.0.4 assets](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.4) again and verified SHA-256 digests and the arm64 app’s ad hoc signature. All 89 source ZIP files matched the tagged commit byte for byte. On macOS 27.3 we checked installation, upgrade and rollback. A manual update check offered 1.0.4 in 1.0.3 and reported 1.0.4 as current. Running `node Scripts/NewTestRun.mjs cycle-start` created a directory under 1.0.5. The commands `npm test`, `npm run check:readme` and `git diff --check` passed. See the [release changelog](https://github.com/BlankC6874/icon-kiln/blob/7c876f92b00fab76689d47480a39507407e2b1d8/CHANGELOG_en.md) for remaining platform checks.

## 2026-12-17 · Improve contrast for hidden layer names · [ba429e4](https://github.com/BlankC6874/icon-kiln/commit/ba429e4a113b971a49afe6a6e487051facb5aba8)

### Changes

A hidden layer name was difficult to read on a selected row in light mode. The [layer list](../Sources/IconKiln/IconKilnApp.swift) now uses the primary text color for all names and retains the slashed eye and accessibility state. See the [workspace design](DESIGN.md#原生操作).

### Verification

On arm64 macOS 27.3 with Xcode 27.3, `swift test` passed all 80 tests and `bash Scripts/PackageMacOS.sh` passed. In the unpacked app, toggling visibility and undoing in 650-point Chinese and English windows showed selected name contrast improving from about 3.78∶1 to at least 12.61∶1. A separate SwiftUI host tested dark mode, increased contrast and reduced motion. All 36 layer names across 18 screenshots met 4.5∶1. Global accessibility settings and a full VoiceOver walkthrough remain untested.

## 2026-12-17 · Update the 1.0.4 download and installation guide · [78b2abc](https://github.com/BlankC6874/icon-kiln/commit/78b2abc64c619a45fe189a26cba516c6ff288043)

### Changes

The [installation and rollback guide](../README_EN.md#install-update-and-roll-back) points to the 1.0.4 Apple silicon package and explains how to verify build 6 and keep older projects for rollback. The [layered icon guide](USER_GUIDE_EN.md#layered-app-icons) covers Icon Composer bundled with Xcode.

### Verification

On arm64 macOS 27.3, checked the version, build number and ZIP name against the [app metadata](../macos/Info.plist) and packaging script. `npm run check:readme` and `git diff --check` passed. The published download and attachment digests will be checked after release.

## 2026-12-17 · Inspect batch results before saving · [a8c9856](https://github.com/BlankC6874/icon-kiln/commit/a8c9856bd2c5549bde200f302835366743eab778)

### Changes

Click a completed thumbnail in [Batch Export](USER_GUIDE_EN.md#batch-export) to enlarge it under the final unique filename. Press Esc or ⌘W to return to the list. [Static exports](../Sources/IconKilnCore/ClassicExport.swift) supply the actual PNG or the 1024 px member of a multi-size icon. Both layered ZIPs show **Approximate Preview** in the [list and detail view](../Sources/IconKiln/BatchView.swift) and remain independent of Apple rendering. The [queue](../Sources/IconKiln/BatchSession.swift) retains thumbnails up to 96 px and loads larger images on demand from the current batch. The summary now identifies the App Icon template correctly.

### Verification

On arm64 macOS 27.3 with Xcode 27.3 and Node.js 26.15.0, a clean build passed 80 tests with `swift test`, 14 with `npm test`, `npm run check:readme` and `bash Scripts/PackageMacOS.sh`. [Tests for all five formats](../Tests/IconKilnCoreTests/BatchExportTests.swift) compared previews to output. Additional checks covered cache failure, cancellation, retries, filename reuse across batches, quotas and save protection. The unpacked app showed thumbnails and enlarged previews in Chinese and English. After repairing a broken input and retrying, `node Scripts/CheckBatchExports.mjs "$run"` confirmed two pixel-identical original results with colliding names and one additional result. Cancelling after one of 12 app icons and retrying the remaining 11 produced 12 pixel-identical results from the same source. A physical macOS 14 check and full VoiceOver walkthrough remain open.

### Compatibility and migration

The [preview cache](../Sources/IconKilnCore/BatchExport.swift) stays outside the archived directory. Input handling, naming, the 256 MiB output limit and unsaved-result prompts remain unchanged. No migration is needed.

## 2026-12-17 · Trim transparent edges and restore the original bounds · [c6f3ddf](https://github.com/BlankC6874/icon-kiln/commit/c6f3ddf3e4ba235069f381bbd259d6938228b5d9)

### Changes

Select a PNG or static SVG and click [Trim Transparent Edges](USER_GUIDE_EN.md#editing-and-previewing) to fit its visible pixels. Use **Restore Original Bounds** to bring back the margins. [Image processing](../Sources/IconKilnCore/Artwork.swift) preserves translucent edges, interior holes and the original source. Replacing a trimmed layer and processing batch inputs measure each new image. App icons retain their separate fitting behavior. [Layer Assets ZIP](../Sources/IconKilnCore/LayeredExport.swift) keeps the original source and measured bounds.

### Verification

Ran `swift test` on arm64 macOS 27.3 with Xcode 27.3. [Regression cases](../Tests/IconKilnCoreTests/IconProjectTests.swift) cover alpha 1 edges, a single pixel, blank and unpadded images, replacements and app snapshots. In the unpacked app, replacing a trimmed PNG with an SVG and reopening the project reproduced the same PNG pixels. Restoring the PNG bounds matched the initial export pixel for pixel. The legacy 128 px export yielded alpha 0, 0, 128 and 255 with `node Scripts/CheckNativePNG.mjs`. Differences in SVG antialiasing across operating systems remain untested.

### Compatibility and migration

[Projects](../Sources/IconKilnCore/IconProject.swift) need v4 only while a layer is trimmed or hidden. Restore all bounds and show all layers to save as v1–v3 according to the remaining features. Older projects retain their framing. Legacy snapshots without app metadata are treated as PNGs.

## 2026-12-17 · Show, hide, duplicate and rename layers · [60645ca](https://github.com/BlankC6874/icon-kiln/commit/60645ca1255c2bc6049d2199db85daf6e89bee91)

### Changes

Click an eye in the [layer list](../Sources/IconKiln/IconKilnApp.swift) to change visibility. Press ⌘D to duplicate, then double-click a name or press ⇧⌘R to rename. [Undo and redo](../Sources/IconKiln/EditorSession.swift) restore selection. Hidden layers stay in the project but are excluded from previews, copying and all exports, including original assets in layered archives. Batch jobs replace the lowest visible image layer. See the [editing guide](USER_GUIDE_EN.md#editing-and-previewing) and [workspace design](DESIGN.md#原生操作).

### Verification

Ran `swift test` on arm64 macOS 27.3 with Xcode 27.3. Checked Chinese and English, a 650-point window, duplication, renaming, drag reordering, reset, visibility, undo, redo and reopening in the unpacked app. A hidden duplicate and a project round trip left all 256 px PNG pixels unchanged. All ten classic sizes passed `node Scripts/CheckClassicExports.mjs`. Both layered ZIPs, six Apple renders and compilation passed `bash Scripts/CheckLayeredExports.sh`. After changing the front fill from Solid to Automatic and reopening in Composer, the editing canvas measured 1024 px. The compiled icon face measured 824 px at 1024 px. Physical macOS 14 and 26 editor walkthroughs remain open.

### Compatibility and migration

[Legacy layers start visible](../Sources/IconKilnCore/IconProject.swift). Hidden layers use v4 and preserve the first imported app icon backups. Round trips with 1.0.3 for v1 and v2 and the earlier 1.0.4 development build [`5baec16`](https://github.com/BlankC6874/icon-kiln/commit/5baec164ecbf35aacc7c1cd4f2a1afea31ad8c87) for v3 produced identical 256 px images. Both older readers rejected v4 projects with hidden layers or trimmed bounds.

## 2026-12-17 · Restore the default app icon or the first imported icon · [82b9ddc](https://github.com/BlankC6874/icon-kiln/commit/82b9ddce9ee88adc592b524528a495cad326d03d)

### Changes

Under File → Restore App Icon, choose Restore Default App Icon… to remove a custom Finder icon without a project. Restore Imported Icon… uses the [first 1024 × 1024 PNG snapshot](../Sources/IconKilnCore/AppIconBackup.swift), including any custom icon present on import. Backups survive replacement or removal of all layers and a project save and reopen. Both actions require [choosing and confirming an app](../Sources/IconKiln/EditorSession.swift) and [recheck its identity and icon before writing](../Sources/IconKiln/AppIconRestoration.swift). See the [user guide](USER_GUIDE_EN.md#saving-projects-and-using-icons) and [design notes](DESIGN.md#恢复应用图标).

### Verification

On arm64 macOS 27.3 with Xcode 27.3, `swift test` passed 66 tests, `npm test` passed 14, and `npm run check:readme` and `bash Scripts/PackageMacOS.sh` passed. Checked both languages in the extracted app, including 650-point windows, Escape to cancel, Return without accidental writes, mismatched targets and both restore actions. Restored snapshots matched the temporary apps’ imported icons pixel for pixel at 1024, 256 and 32 px. Default restoration cleared the custom flag and resource fork. System redraws varied by up to 5/255 in RGB with identical alpha. Contents hashes stayed unchanged. A 128 px PNG exported from a legacy project sampled 0, 0, 128 and 255 alpha. No installed apps were modified. Full VoiceOver and physical macOS 14 checks remain outstanding.

### Compatibility and migration

[Projects](../Sources/IconKilnCore/IconProject.swift) with backups use v3 and require 1.0.4 or later. Version 1.0.3 and the new build exchanged v1 and v2 projects with matching compositions. Version 1.0.3 rejected v3. Older projects cannot recover unrecorded icons. Sharing a project includes backups from removed layers. Snapshots are static. On a signed copy, normal signature checks passed with a custom icon, but strict verification failed on Finder metadata until the default icon was restored.

## 2026-12-17 · Check bilingual changelog links before updating a PR · [7473e5a](https://github.com/BlankC6874/icon-kiln/commit/7473e5afe5ab80e2f6c7c66e1069607bd0b949ed)

### Changes

Pushing new entries before editing an open PR caused CI to read a description that lacked their links. The [contributor guide](../AGENTS.md#changelog-条目验收) and [instructions](../README_EN.md#build-from-source) now call for retaining existing links and adding new ones before pushing. The [changelog script](../Scripts/CheckChangelog.mjs) checks the proposed description against the current remote head and local HEAD, then reads back the published description for a second check. This local check covers both languages. CI still checks the triggering event.

### Verification

On arm64 macOS 27.3 with Node.js 26.15.0, `npm test` and `npm run check:readme` passed all 14 tests, including the [new cases](../Scripts/CheckChangelog.test.mjs), and both README tree checks. Replayed eight combinations of three PR #42 revisions and their descriptions. Pairing a new revision with the previous description reproduced both missing links on line 5, for [`41b9edf`](https://github.com/BlankC6874/icon-kiln/commit/41b9edf355a1a8147b21d20fa598b83e91f10e25) and [`182f4d4`](https://github.com/BlankC6874/icon-kiln/commit/182f4d45d97c2954d89a99ef5c07f8332193e945). Keeping the original links and adding the new ones passed on both sides of each push. The local check requires an authenticated GitHub CLI. Running `git push` alone bypasses it.

## 2026-12-17 · Use a checkerboard for all multi-size previews · [182f4d4](https://github.com/BlankC6874/icon-kiln/commit/182f4d45d97c2954d89a99ef5c07f8332193e945)

### Changes

Folder, Document and Storage Media now use a fixed checkerboard in [Multiple Sizes](../Sources/IconKiln/MultiSizePreview.swift). The preview background menu and its light and dark options are gone. All four templates retain 1×, 2× and 4× zoom. Folder tint, Icon Appearance and export settings are unchanged. Updated the in-app help, [user guide](USER_GUIDE_EN.md#editing-and-previewing) and [design notes](DESIGN.md#预览和验收).

### Verification

On arm64 macOS 27.3 with Xcode 27.3, `swift test`, `npm test` and `bash Scripts/PackageMacOS.sh` passed all 55 Swift tests, 12 Node tests and package checks. Checked both languages at window widths of 990 and 650 points in the extracted app. All four templates showed a checkerboard at all five sizes at 1× with no background menu. Checked image dimensions at each zoom level and sampled only visible checkerboards at 4×. Reverting folder tint and dark icon appearance restored the original previews. Checked accessibility labels without a full VoiceOver walkthrough.

## 2026-12-17 · Label preview modes and keep app icon previews on a checkerboard · [41b9edf](https://github.com/BlankC6874/icon-kiln/commit/41b9edf355a1a8147b21d20fa598b83e91f10e25)

### Changes

After import, [Preview Mode](../Sources/IconKiln/IconKilnApp.swift) offers **Single Size** and **Multiple Sizes** above the canvas. Single Size replaces Edit and still supports dragging layers. [Multiple Sizes](../Sources/IconKiln/MultiSizePreview.swift) uses a fixed checkerboard for App Icon and keeps the zoom controls. Other templates retain their choice of checkerboard, light or dark when switching templates. Updated the [user guide](USER_GUIDE_EN.md#editing-and-previewing) and [design notes](DESIGN.md#预览和验收).

### Verification

On arm64 macOS 27.3 with Xcode 27.3, all 55 tests passed under `swift test` and `bash Scripts/PackageMacOS.sh` verified the archive. Opened a two-layer project and separately imported a transparent PNG in the extracted app. Checked both languages, a 650-point window and 1×, 2× and 4× zoom. After switching from light or dark backgrounds, all five App Icon samples matched the initial checkerboard preview pixel for pixel. The two 1024 px PNG exports were byte-identical. Checked accessibility labels and menu navigation by keyboard without a full VoiceOver walkthrough.

## 2026-12-17 · Use one Style label across all four templates · [990b5c3](https://github.com/BlankC6874/icon-kiln/commit/990b5c332d9bdebfcbf22d0972e32afed1fbf0c3)

### Changes

[Canvas](../Sources/IconKiln/IconKilnApp.swift) now uses **Style** for App Icon, Folder, Document and Storage Media. The choices, segmented controls and menus are unchanged. Updated [Help](../Sources/IconKilnCore/Resources/en.lproj/Localizable.strings), the [user guide](../README_EN.md) and the [design notes](DESIGN.md#预览和验收).

### Verification

On arm64 macOS 27.3 with Xcode 27.3, all 55 tests passed under `swift test` and `bash Scripts/PackageMacOS.sh` verified the archive. In the extracted app, all four templates displayed **Style** or **样式** in English and Simplified Chinese at 990 × 810 and 650 × 560 points, covering 16 views. Segments and menus could switch choices and return to the original selection. The menus accepted arrow keys and Return. Accessibility labels were checked without a full VoiceOver walkthrough.

## 2026-12-17 · Prefer Icon Composer bundled with Xcode for app icons · [15f4278](https://github.com/BlankC6874/icon-kiln/commit/15f427895ffe4c8af68141c2e0c8abc9c76792ac)

### Changes

Removing standalone Icon Composer prevented 1.0.3 from generating a new Apple preview even when Xcode included a working copy. In [1.0.4 (build 6)](../macos/Info.plist), the [renderer](../Sources/IconKilnCore/AppleIconPreview.swift) tries the selected Xcode, the standard Xcode installation and then standalone Composer. A failed version probe, invalid image or timeout allows the next available tool to run. Each attempt writes a separate output.

The [layered archive check](../Scripts/CheckLayeredExports.sh) and [appearance experiment](../Experiments/AppleIcon/Verify.sh) run the [same rendering check](../Scripts/CheckIconComposer/CheckIconComposer.swift). Updated the [usage guide](USER_GUIDE_EN.md#layered-app-icons), [editor feedback](DESIGN.md#预览和验收) and [experiment matrix](../Experiments/AppleIcon/README.md#104-的-xcode-内置版回读).

### Verification

On arm64 macOS 27.3 with Xcode 27.3, bundled Icon Composer 27.3 (151) and Node.js 26.15.0, a clean build passed all 55 tests under `swift test`, all 12 under `npm test` and `bash Scripts/PackageMacOS.sh`. The extracted app rendered all three appearances for generations 26 and 27. Checks covered both interface languages, keyboard controls and narrow windows. Both layered ZIPs, six renders and the sample build passed. All 18 PNGs from the three experiments matched the December 8, 2026 baseline from 27.0 pixel for pixel.

The legacy 128 px PNG had alpha samples of 0, 0, 128 and 255. Independent decoding checked margins and pixels across all ten ICNS and iconset representations. Reopening, an isolated pasteboard and batch output matched the single PNG. Batch cancellation, retry after repair and duplicate names passed. Temporary layouts using the real 27.3 tool selected the expected path with both copies, standalone only and a broken bundled copy.

NSWorkspace matched Finder at seven sizes with separate temporary apps and in descending order. In ascending order on one temporary app, the 1024 px image peaked at alpha 34. A 1.0.2 export and a system iconutil control reproduced this result. The cause remains unknown. Standalone 27.0 was not reinstalled. Physical Macs on macOS 14 and 26, a complete VoiceOver walkthrough and Dock inspection remain unverified.

### Compatibility and migration

Existing projects and exports require no migration. A compatible Xcode installation is sufficient. Standalone Composer in Applications remains supported. Use `swift run IconKiln` to launch the editor and `swift run --quiet CheckIconComposer` to check local rendering. Only verification commands honor `ICTOOL`.

## 2026-12-17 · Find contributor checks by change type · [2b76775](https://github.com/BlankC6874/icon-kiln/commit/2b76775b9ebfd7ede38bc4119bd46149f374d9d3)

### Changes

The [contributor guide](../AGENTS.md#贡献者工作方式) pairs each kind of change with the commands to run and the expected results. It covers Mac app icon imports and layered ZIP exports and explains which changelog checks require a bilingual review. Existing headings and the original release milestones remain in place.

### Verification

On arm64 macOS 27.3 with Node.js 26.15.0, all 12 tests passed under `npm test`. Both README trees covered all 85 tracked files under `npm run check:readme`, and `git diff --check` passed. A Markdown parser confirmed that all 17 original headings and the 32 existing section links from both changelogs still resolve. This documentation change did not require a local app build or export walkthrough, so we skipped both.

## 2026-12-15 · Verify the 1.0.3 release files and advance the test archive · [ab6ffbf](https://github.com/BlankC6874/icon-kiln/commit/ab6ffbf9ba674f2f4ecdf8e0d4116fa123fbb87d)

### Changes

The [test directory script](../Scripts/NewTestRun.mjs) groups new runs under 1.0.4. Existing 1.0.3 results stay in place. The app remains at version 1.0.3 (build 5).

### Verification

[CI for the release commit](https://github.com/BlankC6874/icon-kiln/actions/runs/49503669592) passed tests and packaging on macOS 15 and 26. Tag `v1.0.3` points to [`3852500`](https://github.com/BlankC6874/icon-kiln/commit/3852500df03c66f66106da039e4842df9d736ab0). We downloaded all four [1.0.3 release assets](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.3) again and verified the SHA-256 digests and the arm64 app’s ad hoc signature. All 85 files in the source ZIP matched that commit byte for byte. On macOS 27.3, a manual update check in 1.0.2 offered 1.0.3. The unpacked 1.0.3 reported it was up to date. `node Scripts/NewTestRun.mjs cycle-start` created a directory under `test-results-1.0.4` and preserved earlier runs. Both `npm test` and `npm run check:readme` passed.

The [archived 1.0.3 changelog](https://github.com/BlankC6874/icon-kiln/blob/v1.0.3/CHANGELOG_en.md) records the release checks and remaining platform coverage.

## 2026-12-15 · Set version 1.0.3 and document how to verify the upgrade · [08094ab](https://github.com/BlankC6874/icon-kiln/commit/08094aba552cc679180958201e086d3709c88ee3)

### Changes

Set the [app version](../macos/Info.plist) to 1.0.3 (build 5) and updated the [download and installation instructions](../README_EN.md). Earlier test builds still reported 1.0.2. Replacing the app on disk leaves existing windows running the previous binary. Settings → Updates now shows the running version.

### Verification

On Apple silicon with macOS 27.3 (26C62) and Xcode 27.2, a clean source build passed all 53 tests with `swift test` and package checks with `bash Scripts/PackageMacOS.sh`. The unpacked app showed 1.0.3 (build 5) in Updates. At a single temporary installation path, we upgraded a verified 1.0.2 copy to 1.0.3 and rolled back to 1.0.2. All three runs exported byte-identical 128 px PNGs from the same v1 alpha fixture. `node Scripts/CheckNativePNG.mjs` read alpha values of 0, 0, 128 and 255. Physical Macs running macOS 14 and 26 remain untested.

### Compatibility and migration

Back up projects and quit all running copies with ⌘Q before replacing the app. Existing v1/v2 projects need no migration. The Apple silicon build targets macOS 14 and uses an ad hoc signature without Apple notarization.

## 2026-12-15 · Clarify color edits, icon appearance and batch replacement · [cbd5e6b](https://github.com/BlankC6874/icon-kiln/commit/cbd5e6ba24692824b316990c1196c9ab24f7d2cd)

### Changes

The [editor](../Sources/IconKiln/IconKilnApp.swift) distinguishes Folder Color from a layer tint. The hint for Remove Top-Left Color Everywhere explains that matching pixels inside the artwork can disappear too. Icon Appearance identifies the setting used for copies and static exports. [Batch Export](../Sources/IconKiln/BatchView.swift) names the layer to replace and shows the image count. [Settings](../Sources/IconKiln/AppSettings.swift) includes a 128 px preview example and the running version. Both languages have updated help, instructions and screenshots.

### Verification

On macOS 27.3, we checked both languages in a 650-point-wide editor and inspected Folder Color, Icon Appearance, Batch Export and Settings in the unpacked app. The ICNS batch summary showed 10 images. All 300 localization keys and format placeholders matched across languages. All 53 tests in `swift test`, 12 tests in `npm test`, `npm run check:readme` and package checks passed. A full VoiceOver walkthrough remains untested.

## 2026-12-15 · Organize settings into four tabs · [b4018d7](https://github.com/BlankC6874/icon-kiln/commit/b4018d7117ddb88282dd257e4575fff58519d32d)

### Changes

Press ⌘, to open [Settings](../Sources/IconKiln/AppSettings.swift) and choose Language, Import, Preview or Updates. Each tab shows its own controls and instructions. Existing language, app icon fitting and update preferences carry over.

### Verification

On Apple silicon with macOS 27.2.1 and Xcode 27.2, `swift test` passed all 53 tests and `bash Scripts/PackageMacOS.sh` verified the archive. We checked all four tabs in English and Simplified Chinese in the unpacked app. Restart Now remained available after switching tabs and disappeared when we selected the original language. A manual update check retained its result across tab switches.

## 2026-12-15 · Make actual-size PNG previews optional · [8569e1d](https://github.com/BlankC6874/icon-kiln/commit/8569e1d106188ef00a590e6616814d56b7dbd4dc)

### Changes

Show PNG previews at actual size is on by default in [Preview settings](../Sources/IconKiln/AppSettings.swift). Turn it off to immediately fit Folder, Document and Storage Media PNGs to the [editing canvas](../Sources/IconKiln/IconKilnApp.swift). Icon Kiln remembers the preference locally. Projects, undo history, export size and Multiple Sizes remain unchanged.

### Verification

On Apple silicon with macOS 27.2.1, `swift test` covered both settings across templates, formats and sizes. On a 2× display, a 128 px project in the packaged app measured 128 screen pixels by default. With the setting off, it measured 814 and 554 pixels in windows 910 and 650 points wide. The setting stayed off after relaunch. Turning it back on restored the 128 px preview. A physical 1× display remains untested.

## 2026-12-15 · Keep PNG previews at actual size for three template families · [89f2c85](https://github.com/BlankC6874/icon-kiln/commit/89f2c854d1fe4f0d2509b8070edc866de21ed6c0)

### Changes

Resizing the window used to scale the PNG preview for Folder, Document and Storage Media. The [editor](../Sources/IconKiln/EditorSession.swift) now accounts for display scale so the [canvas](../Sources/IconKiln/IconKilnApp.swift) shows one screen pixel per image pixel. Scroll to see the rest of a large icon. Dragging still uses the full canvas dimensions. App Icon, other formats and Multiple Sizes retain their previous behavior. Projects and exports need no migration.

### Verification

On Apple silicon with macOS 27.2.1 and Xcode 27.2, `swift test` passed all 53 tests including 1× and 2× sizing. The archive passed `bash Scripts/PackageMacOS.sh`. On a 2× display, a three-layer project in the unpacked app measured 128 × 128 screen pixels at the 128 px setting in all three templates, at window widths of 650 and 1120 points. We also checked the four other folder sizes, divider movement, scrolling a 1024 px image, layer dragging and undo. The 256 px PNGs exported at both widths were byte-identical. A physical 1× display remains untested.

## 2026-12-15 · Show Finder instructions for the active workflow · [f46f52d](https://github.com/BlankC6874/icon-kiln/commit/f46f52d9beef21773b6a09eb0c69c3cf9111f483)

### Changes

The [editor and batch sheet](../Sources/IconKiln/IconKilnApp.swift) share instructions with the [help guide](../Sources/IconKiln/HelpTopic.swift). The editor starts with Copy Icon. Batch export explains how to use saved PNGs and App Icon ZIPs. The copy confirmation can wrap to three lines in narrow windows.

### Verification

On Apple silicon with macOS 27.2.1 and Xcode 27.2, `swift test` passed all 52 tests and `bash Scripts/PackageMacOS.sh` verified the archive. At a width of 650 points, ⇧⌘C showed the English instructions through ⌘V. Opening both help popovers confirmed that only the batch sheet described using a ZIP.

## 2026-12-15 · Reset the selected layer’s position and scale · [ce50544](https://github.com/BlankC6874/icon-kiln/commit/ce505441e2a7bd6f6be4f2c29573ab57b8587ea0)

### Changes

Use Reset Position and Scale in the [inspector or Edit menu](../Sources/IconKiln/IconKilnApp.swift) to center a layer at 100% scale. The [editor](../Sources/IconKiln/EditorSession.swift) keeps cropping, tint, opacity and all other layers intact. One undo restores the previous transform.

### Verification

On Apple silicon with macOS 27.2.1, `swift test` covered images, text, repeated resets, undo and redo. In the unpacked app, resetting the foreground of a three-layer project changed its 70% scale and 10% and −10% offsets to 100% and zero. Opacity stayed at 80%. Undo and redo each restored the expected values in one step.

## 2026-12-15 · Reorder layers by dragging · [1dc82e9](https://github.com/BlankC6874/icon-kiln/commit/1dc82e9149de3f243425a42c3b8dd47cbf4eb75e)

### Changes

Drag a layer onto another row in the [inspector](../Sources/IconKiln/IconKilnApp.swift) to move it to that position. Move Up and Move Down remain available. The [local drag](../Sources/IconKiln/LayerDrag.swift) carries only identifiers and a revision. The [editor](../Sources/IconKiln/EditorSession.swift) ignores stale drops and drops from other documents.

### Verification

On Apple silicon with macOS 27.2.1, `swift test` and `bash Scripts/PackageMacOS.sh` passed. In the unpacked app, dragging a photo above two SVG layers, undoing, redoing and dragging it back produced the expected order. Escape cancelled a drag without reordering. Move Up and Move Down still worked.

## 2026-12-15 · Replace artwork without losing layer settings · [2ac4ec6](https://github.com/BlankC6874/icon-kiln/commit/2ac4ec639370db77c2a75b3ac6e02b5ea84147fe)

### Changes

Choose Replace Artwork… in the [image inspector or File menu](../Sources/IconKiln/IconKilnApp.swift). The [layer model](../Sources/IconKilnCore/IconProject.swift) and [batch exporter](../Sources/IconKilnCore/BatchExport.swift) share the replacement logic. It keeps layer order and adjustments while updating the filename and app icon fitting bounds.

### Verification

On Apple silicon with macOS 27.2.1, `swift test` covered replacement at the 16-layer limit, invalid inputs, stale requests and file versions. In the unpacked app, cancelling left the original intact. Replacing the alpha bands with a photo retained a 1/1024 horizontal offset. After undo, redo, save and reopen, Pillow decoded identical RGBA pixels in both 128 px PNGs.

### Compatibility and migration

The existing v1/v2 rules apply. Replacing the last fitted layer permits v1 if no other feature requires v2. An explicit None background still requires v2. No migration is needed.

## 2026-12-15 · Inspect small icons at their exported sizes · [04b8e2e](https://github.com/BlankC6874/icon-kiln/commit/04b8e2e1e7f19d986f3df631de8a5e862cc7a5e1)

### Changes

Switch the [canvas](../Sources/IconKiln/IconKilnApp.swift) to [Multiple Sizes](../Sources/IconKiln/MultiSizePreview.swift) to compare 16, 32, 64, 128 and 256 px images. Checkerboard, light and dark backgrounds and 1×, 2× and 4× zoom affect only the preview. App Icon waits for the current Apple render.

### Verification

On Apple silicon with macOS 27.2.1, `swift test` matched all five sizes for eight styles byte for byte against the unzipped iconset members. The app icon test used a fixture. A separate device check used ictool 27.0 (129) for Default and Dark. After changing zoom and background in a narrow window, `node Scripts/CheckNativePNG.mjs` verified a 128 px PNG from the legacy project with alpha samples of 0, 0, 128 and 255.

## 2026-12-15 · Copy a 1024 px icon directly for Finder · [f6e05a6](https://github.com/BlankC6874/icon-kiln/commit/f6e05a68eaa40de9c215e5a5c45711d523d4b5f1)

### Changes

Click Copy Icon in the [editor](../Sources/IconKiln/IconKilnApp.swift) or press ⇧⌘C to copy the current appearance at 1024 px. The [session](../Sources/IconKiln/EditorSession.swift) preserves the PNG setting and discards a pending copy if the project or clipboard changes. Select the target icon in Finder’s Get Info window and paste.

### Verification

On Apple silicon with macOS 27.2.1, `swift test` used a private pasteboard to check a 64 px PNG setting, stale operations and missing Apple renders. In the unpacked app, copying the legacy 128 px alpha project and pasting onto a temporary folder preserved transparent, translucent and opaque regions in the 1024 px image. A copied 1024 px app icon had an 824 px face with 100 px on each side.

## 2026-12-14 · Focus macOS checks and release support on Apple silicon · [bdd1b13](https://github.com/BlankC6874/icon-kiln/commit/bdd1b138cb46903a1b388e7711c04b08895c2354)

### Changes

The [macOS workflow](../.github/workflows/macos.yml) verifies arm64 on macOS 15 and 26, runs the complete Swift test suite and checks the app archive on both runners. The [installation guide](../README_EN.md) and [contributor guide](../AGENTS.md) describe the same support policy. The original 1.0.2 build and troubleshooting records remain in the release archive.

### Verification

On Apple silicon with macOS 27.2.1 and Xcode 27.2, all 43 tests passed with `swift test` in a clean source copy. Running `bash Scripts/PackageMacOS.sh` verified the arm64 archive, signature and bundled resources. The executable still targets macOS 14. Both README trees passed `npm run check:readme`.

### Compatibility and migration

No application or project migration is required. The macOS 26 and 27 icon styles and importing artwork from existing Mac apps are unchanged.

## 2026-12-14 · Verify the 1.0.2 release and advance the test archive · [51fa130](https://github.com/BlankC6874/icon-kiln/commit/51fa130a87aee5850cf0eb52e9b859900077a45c)

### Changes

The [test run script](../Scripts/NewTestRun.mjs) now files new runs under 1.0.3. The application stays at 1.0.2 (build 4).

### Verification

[Release CI](https://github.com/BlankC6874/icon-kiln/actions/runs/49267977971) passed tests and packaging on hosted Macs running macOS 15 and 26. Downloaded all four [release assets](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.2) and verified their digests and the app signature. All 83 archived source files matched the release commit byte for byte. Checking for updates in 1.0.1 offered 1.0.2. The downloaded build reported that it was up to date. Running `node Scripts/NewTestRun.mjs cycle-start` created a directory under 1.0.3 and left earlier runs in place.

The [1.0.2 archive](https://github.com/BlankC6874/icon-kiln/blob/v1.0.2/CHANGELOG_en.md) preserves the original build matrix and troubleshooting records for that release.

## 2026-12-14 · Prepare 1.0.2 build 4 and document upgrades · [bd75f39](https://github.com/BlankC6874/icon-kiln/commit/bd75f3947f0936d6d14a2299c2feb10e65076b84)

### Changes

Set the [app version](../macos/Info.plist) to 1.0.2 (build 4). Update the [install and rollback guide](../README_EN.md), [project format rules](../AGENTS.md) and [editor feedback](DESIGN.md). The [Apple icon experiment](../Experiments/AppleIcon/README.md) covers no-fill designs, Mono contrast and an Icon Composer round trip.

### Verification

Ran `swift test` and `bash Scripts/PackageMacOS.sh` from a clean copy on Apple silicon with macOS 27.2.1 and Xcode 27.2. All 43 tests passed. Verified the version, arm64 executable, signature, icon, both localizations and license in the extracted app. All 12 tests passed with `npm test` and both trees passed `npm run check:readme`.

Installed 1.0.1, upgraded to 1.0.2 and restored 1.0.1 at the same test location using the production bundle identifier. The legacy transparency and drive projects each produced byte-identical PNGs across all three installs. The 128 px transparency sample yielded alpha values of 0, 0, 128 and 255.

Imported a photo into the packaged app, added text, tested undo and redo, then saved, cleared and reopened the project. The restored PNG matched pixel for pixel and all ten ICNS and iconset slots agreed. Manually exporting an imported app to all three static formats produced an 824 px icon face at 1024 px. Sixteen 4000 × 4000 layers rendered successfully. Inputs over the layer, pixel and byte limits were rejected.

After changing a fill in Icon Composer, saving and reopening preserved the three original assets and the no-fill background. Xcode built the sample app and its running icon matched Finder.

### Compatibility and migration

Back up projects before upgrading. Format v2 projects require 1.0.2 or later. The arm64 build targets macOS 14, is ad hoc signed and has not been notarized. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-14 · Describe previews for VoiceOver and outline selected items · [4414533](https://github.com/BlankC6874/icon-kiln/commit/4414533d3ce4c24e8376251b92034991888ac3d7)

### Changes

The [preview](../Sources/IconKiln/IconKilnApp.swift) exposes an image role with its template, format and applicable size or appearance. Save status and render errors can trigger VoiceOver announcements. Increased contrast adds outlines to selected [templates](../Sources/IconKiln/TemplateBrowser.swift) and layers.

### Verification

On macOS 27.2.1, dragged a cutout into a 700 × 536 window. The accessibility tree reported an image with App Icon, App Icon ZIP and Default. Checked horizontal scrolling controls, background selection, undo and redo. Both the system Help menu and the Help window found artwork tips in Chinese and English. Pressing ⌘W returned to the editor. Offscreen light, dark and increased-contrast renders measured at least 10.08∶1 for solid text pixels against selected backgrounds and 13.45∶1 for increased-contrast outlines. Spoken VoiceOver remains untested.

## 2026-12-14 · Verify update preferences and recovery after going offline · [b1d7e1d](https://github.com/BlankC6874/icon-kiln/commit/b1d7e1d830ee8d8d0a313d9d794c72df387327eb)

### Changes

Added [offline regression tests](../Tests/IconKilnTests/AppSettingsTests.swift) for [update checks](../Sources/IconKiln/AppSettings.swift), covering manual checks, opt-in checks at launch and recognition of stable releases.

### Verification

Both tests passed with `swift test --filter AppSettingsTests` on Apple silicon running macOS 27.2.1. After a simulated outage, retrying correctly identified 1.0.10 as newer than 1.0.2. The app made no request at launch by default and checked once per launch when enabled. Prereleases, unexpected destinations and invalid responses produced no update prompts.

## 2026-12-14 · Reject stale export commands after rapid edits · [7d74a61](https://github.com/BlankC6874/icon-kiln/commit/7d74a619e4c1e0cd9be70db0de83737eef0ae097)

### Changes

Each [export command](../Sources/IconKiln/IconKilnApp.swift) records the canvas revision. The [editor](../Sources/IconKiln/EditorSession.swift) checks the revision and preview before opening the save panel so a keyboard shortcut cannot export an earlier size or appearance.

### Verification

Ran [EditorSessionTests](../Tests/IconKilnTests/EditorSessionTests.swift) on Apple silicon running macOS 27.2.1. After 60 changes to size and padding and 20 undo and redo cycles, the final preview matched a direct 128 px render byte for byte. Switching to Dark invalidated the previous ICNS command. The new command waited for the Apple render while both layered ZIPs remained available.

## 2026-12-14 · Protect unsaved work when closing, quitting or switching projects · [18f9b5a](https://github.com/BlankC6874/icon-kiln/commit/18f9b5a32c33bf88bcf4ab179e817fd2d1f03c0c)

### Changes

The [main window](../Sources/IconKiln/IconKilnApp.swift) offers to save, discard or cancel when closing, quitting or opening another project. The [editor](../Sources/IconKiln/EditorSession.swift) resets undo history only after the new project opens successfully. Finish or close open batch and text sheets before quitting.

### Verification

Tested the close button, ⌘W, ⌘Q and dragging in another project in the packaged app on Apple silicon running macOS 27.2.1. Cancelling kept the canvas intact. Discarding opened the new project with a fresh undo history. A project saved on quit reopened successfully. [Session tests](../Tests/IconKilnTests/EditorSessionTests.swift) confirmed that failed writes and missing files preserved the canvas and that a stale confirmation could not overwrite newer edits.

## 2026-12-14 · Distinguish incompatible Icon Composer tools from render failures · [63d8215](https://github.com/BlankC6874/icon-kiln/commit/63d821564bbec59eb6468ace42a79e7e6a871e83)

### Changes

The [Apple preview](../Sources/IconKilnCore/AppleIconPreview.swift) identifies missing or incompatible tools, failed renders and timeouts separately. The version check and render share a 20-second limit. Static app icon exports require a valid Apple render. Both layered ZIPs can be saved independently.

### Verification

All three [LayeredExportTests](../Tests/IconKilnCoreTests/LayeredExportTests.swift) passed on Apple silicon running macOS 27.2.1. Tests simulated a missing tool, malformed version data, process failure, invalid image output, timeout and cancellation. PNG, ICNS and iconset exports left existing files intact. Both layered ZIPs extracted with readable manifests. After a successful retry the PNG matched the preview.

## 2026-12-14 · Preserve holes and translucent artwork in nearly square app icons · [3645680](https://github.com/BlankC6874/icon-kiln/commit/364568016bd49e0e949bab6abc36112cfdb6772c)

### Changes

The [app icon importer](../Sources/IconKilnCore/Artwork.swift) uses gaps in the silhouette, aspect ratio and opacity to recognize nearly square artwork and prevent Finder’s backplate from filling its holes. Standard rounded squares retain their Finder appearance.

### Verification

Tested [compiled asset catalogs](../Tests/IconKilnCoreTests/IconProjectTests.swift) with automatic fitting on and off on Apple silicon running macOS 27.2.1. The near-square, cutout, narrow and translucent samples retained the same source pixels with either setting. The center of a 44 × 44 px hole had an alpha value of 0, the 40% opacity sample measured 102 and the narrow icon kept its 768 px width.

### Compatibility and migration

Saved projects keep their original snapshots. To remove a system backplate from an older layer, import the app again and replace that layer.

## 2026-12-14 · Preserve batch results across name collisions, cancellation and retries · [dc067e3](https://github.com/BlankC6874/icon-kiln/commit/dc067e3ea7d49120983fab69074da8ec0b2ebeee)

### Changes

[Batch naming](../Sources/IconKilnCore/BatchExport.swift) adds a number to Unicode names the file system treats as identical. The [queue](../Sources/IconKiln/BatchSession.swift) moves a file into the ZIP folder only after rendering and checking cancellation and the output limit. Failed attempts and retries leave earlier results intact.

### Verification

Seven tests passed with `swift test --filter Batch` on Apple silicon running macOS 27.2.1. An [independent check](../Scripts/CheckBatchExports.mjs) confirmed that two 256 px icons from a PNG and SVG sharing a base name stayed pixel-identical after fixing and retrying a third input. Cancelled a batch of 32 PNGs, JPEGs, SVGs and apps after five successes. Retrying completed all 32 with the first five unchanged byte for byte.

Eight styles produced 52 exports. Across 160 pairs of ICNS and iconset images, iconutil, pngjs and sips confirmed matching alpha and premultiplied colors in a common color space.

## 2026-12-14 · Version projects by feature to preserve layouts on rollback · [50d6fb9](https://github.com/BlankC6874/icon-kiln/commit/50d6fb9911240bf2ba4ea3fc99a7fa553af92c27)

### Changes

[Project files](../Sources/IconKilnCore/IconProject.swift) use format version 2 for the DMG style, new drive face alignment, fitted app icons or an explicit choice of no background color. Other projects retain format version 1.

### Verification

Ran [project tests](../Tests/IconKilnCoreTests/IconProjectTests.swift) and exchanged files between the 1.0.1 and current source builds on Apple silicon running macOS 27.2.1. Five older projects covering a plain document, folder, system drive, removable media and app icon rendered identically at 256 px after saving in the new build and reopening in 1.0.1. Before the fix, 1.0.1 changed the layout or background of four samples. It now rejects all six samples that require new features.

### Compatibility and migration

1.0.2 opens older projects directly. Format version 2 requires 1.0.2 or later. Keep a backup before upgrading and use that copy if you return to 1.0.1.

## 2026-12-14 · Preserve the folder silhouette and shadow opacity when tinting · [eb7b880](https://github.com/BlankC6874/icon-kiln/commit/eb7b880a22aff3588cd3dc17d7e3e9369f93dae3)

### Changes

Choosing Folder → Tinted used to build up opacity along translucent edges and shadows. [Folder rendering](../Sources/IconKilnCore/TemplateArtwork.swift) now restores the system image’s alpha after tinting. Artwork placement and the tint in fully opaque areas remain unchanged.

### Verification

Independently decoded static exports on Apple Silicon running macOS 27.2.1. The number of pixels with different alpha values from the system folder at 1024 px fell from 99,645 to zero. All three folder layouts, both document styles and both drive styles matched their system backgrounds at seven sizes, including with enlarged and offset artwork. Exports of nine legacy styles were unchanged.

[Regression tests](../Tests/IconKilnCoreTests/IconProjectTests.swift) cover tinted folder transparency and app icon margins at every size. All 34 Swift tests and 12 Node tests passed. Both README trees passed `npm run check:readme` and both localization files passed `plutil -lint`. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-14 · Match Finder margins in static app icon exports · [284c9f7](https://github.com/BlankC6874/icon-kiln/commit/284c9f7c2e1fc897e3a8e1b4e9a34da7c02bbee5)

### Changes

The edge-to-edge ictool render used to fill PNG, ICNS and iconset files, making icons look oversized beside system apps. [Each output size now centers the icon face](../Sources/IconKilnCore/AppleIconPreview.swift) with the same margins as Finder. A 1024 px file has an 824 × 824 px face and 100 px on each side. Preview, single export and batch export share this framing. [Canvas dragging](../Sources/IconKiln/IconKilnApp.swift) uses the visible face for offsets. Both layered ZIPs retain the full design for Icon Composer and Xcode.

### Verification

On Apple Silicon running macOS 27.2.1, dragged two apps into the packaged editor and chose ICNS, PNG and iconset ZIP in the format menu. All ten ICNS slots previously filled the canvas. After decoding with iconutil, the 16, 32, 64, 128, 256, 512 and 1024 px slots had face widths of 14, 26, 52, 104, 206, 412 and 824 px, matching Finder and Calculator. Applied the icons to temporary folders to check the displayed bounds at 16–512 px. A 44 × 34 point drag on a 422 point canvas moved the artwork by 88 × 68 Retina pixels. Undo restored the preview.

Checked an existing app and a layered design for all three appearances across generations 26 and 27. Verified 60 PNGs, 120 pairs of ICNS and iconset members and 24 layered ZIPs. Compiled an exported .icon with Xcode 27.2. The sample app matched Finder at all seven sizes. Physical Macs running macOS 14 and 26 remain untested.

### Compatibility and migration

Existing projects keep their layers, scale and edge padding. Export again to include the outer margin. If you previously scaled down artwork as a workaround, check the preview and adjust its scale as needed.

## 2026-12-14 · Preserve transparency in irregular app icons from asset catalogs · [28710be](https://github.com/BlankC6874/icon-kiln/commit/28710bed91982f47c675cf0aea8c13f128d6b838)

### Changes

Some Mac apps ship both a standalone icon and a named asset. Importing the Finder rendition embedded the system’s gray backplate in the layer. The [importer](../Sources/IconKilnCore/Artwork.swift) now uses the named image’s alpha silhouette to recognize circles and other cutouts, preserving gray artwork, shadows and transparent holes. Standard rounded squares retain their Finder appearance and custom Finder icons still take priority. Added [tests with compiled asset catalogs](../Tests/IconKilnCoreTests/IconProjectTests.swift) and [app import checks](../AGENTS.md).

### Verification

On Apple Silicon running macOS 27.2.1, imported a circular icon into the packaged app by dragging and via the Open panel. Previously, 24,255 fully transparent pixels in the 1024 px original became opaque gray. That count fell to zero and every saved pixel matched the original. The fitted bounds were 900 × 900 and the folder badge revealed the blue folder around the icon. Checked 12 apps, including standalone ICNS, modern rounded icons and a custom Finder icon. Both layered ZIPs contained identical foregrounds. All three appearances rendered with ictool for generations 26 and 27. The generation 27 Default render matched the exported PNG byte for byte. The icon compiled with actool.

A local test harness exported 52 files across eight styles with fitting both on and off. Checked sizes, alpha and premultiplied colors in a common color space for 160 ICNS and iconset pairs using iconutil, pngjs and sips. All 32 tests passed with `swift test`, all 12 passed with `npm test` and `npm run check:readme` passed. Physical Macs running macOS 14 and 26 remain untested.

### Compatibility and migration

Existing projects retain their saved pixels. If a layer already has a gray background, import the app again, check the new layer and remove the old one. Apple previews and static exports of app icons may still show a system backplate. Inspect the foreground in either layered ZIP to check transparency.

## 2026-12-14 · Keep appearance and background labels visible in narrow inspectors · [9a03cd9](https://github.com/BlankC6874/icon-kiln/commit/9a03cd9fb76881fadd3859a380196b5ec5976454)

### Changes

The [App Icon canvas](../Sources/IconKiln/IconKilnApp.swift) attaches hover hints to the segmented controls. When the inspector narrows, the labels move above the controls and the color swatch stays beside the background options.

### Verification

Checked the packaged app in English and Simplified Chinese on Apple Silicon running macOS 27.2.1 at window sizes of 940 × 690 and 700 × 536 points. At an inspector width of 248 points, both labels remained clear of the controls. Clicked both background options and all three appearances and checked the hover hint. Dropped the sample again and exported a 1024 px PNG identical to the one from before the layout adjustment.

## 2026-12-14 · Fit newly imported Mac app icons to the frame by default · [9b5b56c](https://github.com/BlankC6874/icon-kiln/commit/9b5b56c1a6621c45c9ed11ed6d4c1d9ee575e151)

### Changes

Drag a Mac app onto the App Icon canvas to [fit the artwork proportionally without its transparent margins or faint outer shadow](../Sources/IconKilnCore/Artwork.swift). Background defaults to None. Selecting App Icon after importing works the same way. To keep the original margins, turn off [Automatically fit app icons](../Sources/IconKiln/AppSettings.swift) in Settings → Import. The option is on by default. The Open panel and [batch imports](../Sources/IconKilnCore/BatchExport.swift) use the same preference. Other templates keep the complete snapshot.

### Verification

Dragged two apps into the unpacked editor on Apple Silicon running macOS 27.2.1. The 824 px and 768 px faces in the 1024 px snapshots each filled the 1024 px layer. Saving and reopening reproduced the PNG byte for byte. With fitting off on a fresh canvas, on reopening a legacy project and after switching to Folder, each PNG matched its pre-change counterpart. Turned off fitting in English and verified that it stayed off after relaunching in Simplified Chinese. Ordinary PNG imports and manually selected colors were preserved.

Checked all ten ICNS and iconset slots with iconutil and pngjs. The two legacy sizes had identical premultiplied colors and alpha after conversion to sRGB. The other eight matched in raw RGBA. Ran `node Scripts/CheckNativePNG.mjs` on a legacy project's 128 px PNG and sampled alpha values of 0, 0, 128 and 255. All 30 tests passed with `swift test`, including off-center translucent artwork, invalid snapshots and batch replacement. All 12 tests passed with `npm test`. Physical Macs running macOS 14 and 26 remain untested.

### Compatibility and migration

[Projects](../Sources/IconKilnCore/IconProject.swift) store the complete PNG and its fitted bounds. The preference applies to future imports. Older layers retain their framing. Reimport an app with the setting enabled to fit its icon.

## 2026-12-14 · Allow app icons without a custom background color · [76fd00e](https://github.com/BlankC6874/icon-kiln/commit/76fd00ea4c8b01c3cb30f7a95b46686f0be29ef7)

### Changes

Under [Canvas](../Sources/IconKiln/IconKilnApp.swift), set Background to None or choose Color and click the swatch. The choice supports undo and redo and persists in the project. With None selected, [App Icon ZIP and Layer Assets ZIP](../Sources/IconKilnCore/LayeredExport.swift) both omit the custom background color. Apple may still render a system backplate.

### Verification

Switched backgrounds and checked undo and redo on Apple Silicon running macOS 27.2.1. Both exported manifests, `icon.json` and `layers.json`, omitted the background fill for None and restored the gradient for Color. Used Icon Composer's ictool 27.0 (129) to render Default, Dark and Mono for both generations 26 and 27. The generation 27 Default render matched the editor's 1024 px PNG byte for byte. Xcode 27.2 actool compiled the exported `.icon`. Both generations were rendered on the same Mac.

### Compatibility and migration

Older projects keep their background colors. The Original template still stores its transparency option separately.

## 2026-12-14 · Add visual advice on choosing artwork to import · [04a7550](https://github.com/BlankC6874/icon-kiln/commit/04a7550592823bc442d3a070615f8f0b688b9ad2)

### Changes

Open Help → Choose Artwork to Import to [compare three versions of a camera logo](../Sources/IconKiln/FolderLayoutExamples.swift) and see how a white background or wide transparent margins affect a folder badge. [Five short tips](../Sources/IconKiln/HelpTopic.swift) cover choosing images for covers, documents, drives and app icons, then checking legibility with a 64 px PNG.

### Verification

Opened the unpacked app in English and Simplified Chinese on Apple Silicon running macOS 27.2.1. Searching for “transparent PNG” or “透明 PNG” in the system Help menu and the guide window found the logo tip. Read Entire Topic restored all three examples and five sections. Scrolled to the last section in a 640 × 422 point window, returned to the first guide and confirmed that all three folder layouts were visible. Checked the names and descriptions of the three images in the accessibility tree. All 26 tests passed with `swift test` and all 12 passed with `npm test`. Both localization files, both README trees and the test app signature passed verification. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-14 · Refresh the default drive card in both editor screenshots · [0d3f3c9](https://github.com/BlankC6874/icon-kiln/commit/0d3f3c97bd8949e58cdd161d59ce571d306258a1)

### Changes

The editor screenshots in the [English README](../README_EN.md) and [Chinese README](../README.md) now show System Drive as the default Storage Media artwork.

### Verification

Opened the same bowl photo project in both languages in the packaged app. Verified all four cards, the folder cover and the default drive artwork in the two 2040 × 1300 captures. Both README trees passed validation.

## 2026-12-14 · Show full style names in narrow inspectors · [92cbe15](https://github.com/BlankC6874/icon-kiln/commit/92cbe1576d834402ef6793d637d0fb95143fc013)

### Changes

The [inspector](../Sources/IconKiln/IconKilnApp.swift) places the Document Style and Media Style labels above their menus when space is tight and beside them in wider panes.

### Verification

At the minimum inspector width of 248 points in the packaged English app, DMG Installer and Removable Media both fit in full where they were previously truncated. In a wider inspector the labels and menus shared one row. Default, Dark and Mono were all selectable in App Icon. All 12 tests passed with `npm test`. Both `npm run check:readme` and `plutil -lint` on the two localization files passed.

## 2026-12-14 · Center artwork on the faces of both drive styles · [e9bf811](https://github.com/BlankC6874/icon-kiln/commit/e9bf81123df197483bb258e16d8de9ba3a9863f8)

### Changes

The [drive frame](../Sources/IconKilnCore/TemplateArtwork.swift) centers artwork on the face above the thick bottom edge. The 374 × 374 frame moves up 47 px on a 1024 × 1024 canvas. The clipping region moves with the artwork, and layers remain draggable in the preview.

### Verification

On both Finder icons the top of the face was 73 px from the top of the image. The lower seam was 843–844 px down. Exported the same square SVG on both drive styles from the packaged app. Independent decoding of the 1024 px PNGs placed the artwork center at (512, 458), up from (512, 505). Every pixel within the frame matched after compensating for the 47 px shift. The background outside the combined frames also matched. After saving, clearing and reopening each project, the PNGs matched byte for byte. All 26 tests passed with `swift test`, including a legacy project with manual offsets, cropping and padding.

### Compatibility and migration

The [project reader](../Sources/IconKilnCore/IconProject.swift) preserves the frame used by existing drive compositions. The 512 px PNG exports from System Drive and External Drive projects saved in 1.0.1 each matched the original byte for byte. New projects use the face center.

## 2026-12-14 · Move DMG Installer into Document Style · [3a04fee](https://github.com/BlankC6874/icon-kiln/commit/3a04fee213e7075f93853a2e6b3ff02447d8d0f4)

### Changes

[Document](../Sources/IconKilnCore/SystemIcon.swift) offers Plain Document and DMG Installer. Storage Media offers System Drive and Removable Media. The cards default to Plain Document and System Drive. The [editor](../Sources/IconKiln/EditorSession.swift) remembers both selections independently on the same canvas. Batch summaries and the bilingual guide reflect the new categories.

### Verification

On Apple Silicon running macOS 27.2.1, tested the empty canvas, photo import, category switching, undo, redo and clear in the unpacked app. Used [CheckClassicExports.mjs](../Scripts/CheckClassicExports.mjs) to compare 256 px PNGs before and after reopening a DMG project and verify all ten ICNS and iconset slots. Batch and single PNGs matched pixel for pixel. Checked the 128 px transparency fixture with [CheckNativePNG.mjs](../Scripts/CheckNativePNG.mjs). Physical Macs running macOS 14 and 26 remain untested.

### Compatibility and migration

Existing DMG projects reopen with DMG Installer selected under Document. A project saved by the previous source build produced the same 256 px PNG byte for byte.

## 2026-12-10 · Scroll through one row of template cards · [07286b2](https://github.com/BlankC6874/icon-kiln/commit/07286b21be90a899b335de681784713a5a977d91)

### Changes

The [template row](../Sources/IconKiln/TemplateBrowser.swift) keeps all four cards on a single line. In a narrow inspector, scroll horizontally with a trackpad or drag the native scrollbar. When opening a project or using Undo changes the selected category, its card scrolls into view. The [README](../README_EN.md#edit-and-save) shows the updated editor.

### Verification

In the unpacked app on Apple Silicon running macOS 27.2.1, narrowed the window to 650 points. Scrolled the 228-point template row to either end and dragged the thumb to reveal Storage Media. With automatic scrollbars, the thumb faded after scrolling stopped. With the test process using the system’s Always setting, the thumb was visible and draggable at rest. Opening a legacy System Drive project and undoing a switch away from Storage Media both brought the selected card into view. At a window width of 1080 points, all four cards were visible. Arrow keys and Return worked in the media style menu. Tab traversal of gallery cards with system keyboard navigation enabled remains unverified.

## 2026-12-10 · Choose DMG Installer, System Drive or Removable Media in Storage Media · [4e407a4](https://github.com/BlankC6874/icon-kiln/commit/4e407a4a9aa9fb922f06e413648544c64634e732)

### Changes

Select Storage Media, then choose a [Media Style under Canvas](../Sources/IconKiln/IconKilnApp.swift). The card starts with the [standard Finder icon for a .dmg file](../Sources/IconKilnCore/SystemIcon.swift). System Drive and Removable Media use their original drive faces. The chosen style is reflected in the card, preview and static exports. The editor remembers it when switching categories on the same canvas. The batch panel names the style it will apply. [Editing guide](../README_EN.md#edit-and-save)

### Verification

On Apple Silicon running macOS 27.2.1, created a regular DMG with hdiutil. Its Finder icon matched the template’s 1024 px source byte for byte. Checked all three empty canvases in the unpacked app and imported the same photo on each to compare their compositions. Clearing the canvas restored the default card artwork. Saved and reopened an edited DMG project and compared its 256 px PNG pixel for pixel. The batch and single PNGs also matched. Used [CheckClassicExports.mjs](../Scripts/CheckClassicExports.mjs) to compare all ten ICNS and iconset slots and [CheckNativePNG.mjs](../Scripts/CheckNativePNG.mjs) to verify the 128 px transparency fixture. All 25 Swift tests passed. Physical Macs running macOS 14 and 26 remain untested.

### Compatibility and migration

System Drive and External Drive projects saved in 1.0.1 reopen with the corresponding style selected in Storage Media. The 512 px PNG from each two-layer legacy project matched its 1.0.1 export byte for byte. Projects saved with DMG Installer need a version that supports the new style.

## 2026-12-10 · Commit each completed change locally · [5ed4206](https://github.com/BlankC6874/icon-kiln/commit/5ed4206505a723fa6b8b73f335b8a57695c31d46)

### Changes

The [local Git convention](../AGENTS.md#本地-git-提交) calls for a local commit after each independently verifiable change, before starting the next. Push the commits together and open a PR once all changes requested in the session are complete and verified locally.

### Verification

Reviewed the branch history. The Git convention, storage styles and horizontal template row each have their own local commit, and each changelog entry references the corresponding implementation.

## 2026-12-10 · Move Preview Appearance into Canvas and align the render caption · [f35b8c9](https://github.com/BlankC6874/icon-kiln/commit/f35b8c995c3926eb8deecf8e8238476bcd0b9566)

### Changes

Select App Icon and add a layer to switch between Default, Dark and Mono in the [Canvas inspector](../Sources/IconKiln/IconKilnApp.swift), between Style and Background. When the inspector is narrow, the full label appears above the three segments. The Apple render status shares its position at the bottom of the preview pane with the Finder caption for Folder. Hover over the control or read the [guide](USER_GUIDE_EN.md#layered-app-icons) for how appearance affects static exports and layered icons.

### Verification

Switched all three appearances on one two-layer project in the packaged app and observed distinct Apple renders. The App Icon and Folder captions shared the same vertical position. Triggered a render timeout and used Retry at the bottom to restore the preview at the same size and position. In the 248-point English inspector, the full label fit on its own line and all three segments responded. In a wider inspector the label and segments shared one row. The accessibility tree exposed one Preview Appearance radio group with three options.

## 2026-12-10 · Let the editor divider reach the window midpoint · [f35b8c9](https://github.com/BlankC6874/icon-kiln/commit/f35b8c995c3926eb8deecf8e8238476bcd0b9566)

### Changes

The [editor](../Sources/IconKiln/IconKilnApp.swift) constrains its native divider using the current window width. Drag left to expand the inspector to half the window, or right to give the preview more space. The square follows the middle of the left pane and keeps its side length as the divider moves.

### Verification

In the unpacked app on macOS 27.2.1 arm64, dragged past the midpoint in windows 650, 864 and 1080 points wide. The divider stopped at 325, 432 and 540 points. Dragging back to the right reached 401, 615 and 831 points respectively, with the same preview size as at the midpoint of each window.

## 2026-12-10 · Keep the preview square centered and equally sized across templates · [f35b8c9](https://github.com/BlankC6874/icon-kiln/commit/f35b8c995c3926eb8deecf8e8238476bcd0b9566)

### Changes

The [preview](../Sources/IconKiln/IconKilnApp.swift) centers the square in the entire left pane. Render status, Retry and the folder caption use a separate bottom margin. Switching template or appearance preserves the square’s space. Both READMEs show the updated editor. [Design conventions](DESIGN.md#原生操作)

### Verification

With the same bowl photo in an 864 × 536 point window in 1.0.1, the Document, Folder and App Icon previews measured 374, 339 and 309 points. In the new build all four templates measured 370 points and shared the pane center. At the narrow and wide window sizes the four templates measured 278 and 493 points respectively. Switched between Default, Dark and Mono, and dragged a layer on the canvas. Tested on macOS 27.2.1 arm64. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-10 · Show four template choices without an inner scroll bar · [f35b8c9](https://github.com/BlankC6874/icon-kiln/commit/f35b8c995c3926eb8deecf8e8238476bcd0b9566)

### Changes

The [template chooser](../Sources/IconKiln/TemplateBrowser.swift) shows App Icon, Folder, Document and External Drive. Cards wrap to the available width and the section fits its rows. Removed the fixed-height scroll area and System Drive thumbnail generation. Updated the first-use guide in both languages.

### Verification

Checked all four template buttons in the packaged app and its accessibility tree, including a narrow inspector. Opened a two-layer System Drive project saved with 1.0.1 and exported a 512 px PNG that matched the earlier output byte for byte. All 23 Swift tests and 12 Node tests passed. Both localization files passed `plutil -lint`.

### Compatibility and migration

Existing projects using the [`systemDisk` template](../Sources/IconKilnCore/SystemIcon.swift) can be opened, edited and exported with their saved composition. No conversion is required.

## 2026-12-09 · Remove unused suffix and enumeration APIs from classic exports · [742f544](https://github.com/BlankC6874/icon-kiln/commit/742f5448a71748bb55232fc0b39c024e8047b66a)

### Changes

Removed the unused `suffix` property and `CaseIterable` conformance from the [classic exporter](../Sources/IconKilnCore/ClassicExport.swift). The editor save panel and batch filename builder continue to get extensions from [ExportFormat](../Sources/IconKilnCore/ExportFormat.swift).

### Verification

All 23 Swift tests passed on macOS 27.2.1 arm64. Opened a legacy project in the packaged app and exported a 128 px PNG. It was byte-identical to the 1.0.1 release baseline, with alpha samples of 0, 0, 128 and 255. Imported a photo, added text, used undo and redo, saved the project and reopened it. Independent decoding with `Scripts/CheckClassicExports.mjs` found identical pixels in the 256 px PNG before and after reopening, and matching names, sizes and pixels across all ten ICNS and iconset ZIP slots.

## 2026-12-09 · Clarify layer ordering and canvas movement in the design guide · [742f544](https://github.com/BlankC6874/icon-kiln/commit/742f5448a71748bb55232fc0b39c024e8047b66a)

### Changes

The [design guide](DESIGN.md#原生操作) describes Move Up and Move Down as the controls for changing stacking order. Dragging on the canvas repositions the selected layer. The guide retains keyboard-accessible buttons as a requirement for any future list reordering by drag.

### Verification

Checked the layer buttons and drag gesture in the [editor](../Sources/IconKiln/IconKilnApp.swift) against the [session implementation](../Sources/IconKiln/EditorSession.swift). The buttons swap adjacent layers and the gesture updates coordinates on the selected layer. `git diff --check` passed.

## 2026-12-09 · Standardize GitHub release titles and bilingual notes · [9d0fa2b](https://github.com/BlankC6874/icon-kiln/commit/9d0fa2b9cf8b8555b79900ee7ad51de1ef4a8621)

### Changes

The [release guidelines](../AGENTS.md#github-release-发布规范) specify the app name and version as the release title. The notes open with “发布说明/Release Notes”. Chinese comes first, followed by a horizontal rule and the English text.

### Verification

Parsed a sample with the repository’s Markdown parser and confirmed one level-two heading, a Chinese paragraph, a horizontal rule and an English paragraph. The example release title was `Icon Kiln 1.0.2`.

## 2026-12-09 · Collect new acceptance runs under 1.0.2 · [90735a5](https://github.com/BlankC6874/icon-kiln/commit/90735a52d87dda19588693dd2ef6d87a6ce65383)

### Changes

Following the 1.0.1 release, the [directory script](../Scripts/NewTestRun.mjs) now creates an independent directory for each new run under `test-results/test-results-1.0.2/`. The 1.0.1 package, screenshots and upgrade and rollback records remain in their original archive.

### Verification

Ran `node Scripts/NewTestRun.mjs cycle-start` on macOS 27.2.1 and verified the new directory under `test-results-1.0.2`. The 1.0.1 release ZIP in the earlier archive and the copy downloaded from the public release still had matching SHA-256 digests.

## 2026-12-09 · Save canvas changes before clearing the undo history · [d8b0ce8](https://github.com/BlankC6874/icon-kiln/commit/d8b0ce8f1ce3a79d7ef5eccc9dfa808370650f8e)

### Changes

When a canvas differs from its last opened or saved project, the [editor](../Sources/IconKiln/IconKilnApp.swift) offers Save Project and Clear…, Clear Without Saving, and Cancel. Saving clears the canvas and undo history once the write succeeds. Undoing back to a saved state allows an immediate clear. Exporting a finished icon leaves project edits available to save.

### Verification

In the unpacked app on macOS 27.2.1 arm64, changed a folder cover to a badge and cancelled both the alert and the save panel. Each kept the layer and badge layout. Saving and clearing produced a project that reopened with the original artwork and the badge. An unchanged reopened project cleared immediately. Clear Without Saving emptied an edited canvas. [Session tests](../Tests/IconKilnTests/EditorSessionTests.swift) also exercised failed writes, a new edit while saving and undo/redo across the saved state.

## 2026-12-09 · Check batch sizes and replacement layers and save new results before leaving · [d8b0ce8](https://github.com/BlankC6874/icon-kiln/commit/d8b0ce8f1ce3a79d7ef5eccc9dfa808370650f8e)

### Changes

[Batch Export](../Sources/IconKiln/BatchView.swift) shows the template, folder layout, PNG dimensions or size slots, and the image layer each input will replace. A text-only template identifies the input as a new bottom layer. Users can save partial successes and save again after a successful retry. Closing or picking another batch prompts for outstanding icons. The [batch session](../Sources/IconKiln/BatchSession.swift) records a save once the ZIP write succeeds.

### Verification

In the unpacked app on macOS 27.2.1 arm64, selected two valid inputs and one damaged image. ⌘W, Esc, Close and Choose New Batch all prompted about outstanding results. Cancelling preserved the queue. Saving the partial ZIP allowed the next batch to be selected. Repairing the input and retrying took the queue from 2/3 to 3/3 and prompted again. Independent decoding with `node Scripts/CheckBatchExports.mjs` found two pixel-identical earlier outputs and one additional image, all 256 × 256 with transparent corners. [Session tests](../Tests/IconKilnTests/BatchSessionTests.swift) covered a write failure, another failed retry and updating a previously saved ZIP.

## 2026-12-09 · Give the app a three-layer kiln icon · [d8b0ce8](https://github.com/BlankC6874/icon-kiln/commit/d8b0ce8f1ce3a79d7ef5eccc9dfa808370650f8e)

### Changes

The [editable Icon Composer source](../macos/AppIcon.icon) separates the kiln arch, firelight and glazed tile into original vector layers. The [packaging script](../Scripts/PackageMacOS.sh) compiles layered artwork with the macOS 27 SDK or later and includes a ten-slot ICNS of the same Apple render in every build. Both READMEs share the [classic artwork](../macos/app-icon.png).

### Verification

Opened and saved the project in Icon Composer 27.0 (129) on macOS 27.2.1 arm64 with Xcode 27.2. Rendered Default, Dark and Mono for both design generations and inspected 16, 32, 48 and 64 px thumbnails. NSWorkspace returned the new kiln icon from the unpacked app. The [package check](../Scripts/CheckMacOSPackage.sh) verified the signature, ten ICNS slots and three appearances in the compiled assets. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-09 · Prepare the 1.0.1 release overview with real editor screenshots and downloads · [d8b0ce8](https://github.com/BlankC6874/icon-kiln/commit/d8b0ce8f1ce3a79d7ef5eccc9dfa808370650f8e)

### Changes

The [English](../README_EN.md) and [Chinese](../README.md) release overviews link the Apple Silicon package and source. Actual editor screenshots show a ceramic bowl photograph on a folder cover. The guides explain the three layouts, exporting icons, saving editable projects, first launch, upgrades and rollback. Developer verification steps and the complete file tree are expandable. Updated the [contributor guide](../AGENTS.md), [design conventions](DESIGN.md), and app version to 1.0.1 (build 3).

### Verification

Checked both screenshots, UI labels and walkthroughs on macOS 27.2.1 arm64. All 23 Swift tests and 12 Node tests passed. `npm run check:readme` checked all 82 tracked files. Ran `bash Scripts/PackageMacOS.sh` from an isolated source copy with Xcode 27.2 and verified the version, architecture, signature, license and icon resources in the extracted package.

### Compatibility and migration

1.0.1 reads existing projects. Before updating, save the project and keep the 1.0.0 ZIP and a project backup. Quit the app before replacing it. The arm64 package is ad hoc signed and has not been notarized by Apple.

## 2026-12-09 · Search offline icon-making instructions from the Help menu · [fbf64fb](https://github.com/BlankC6874/icon-kiln/commit/fbf64fb7b3d2df73e0a4e915b41b94957cf9af3c)

### Changes

Help → Icon Kiln Help opens six [task guides](../Sources/IconKiln/HelpTopic.swift). The first compares Badge, Tinted and Cover using [the same landscape](../Sources/IconKiln/FolderLayoutExamples.swift), then walks through exporting a PNG and saving an editable project. The other guides cover layers and cropping, formats and sizes, layered app icons, batch export and changing an icon in Finder. Both the [system Help menu search](../Sources/IconKiln/HelpMenuSearch.swift) and the guide sidebar search titles and instructions. Select a result to see the matching steps, or choose Read Entire Topic to see them in context.

### Verification

In the previous unpacked arm64 app on macOS 27.2.1, choosing Icon Kiln Help displayed the system’s missing-help alert. Built with `bash Scripts/PackageMacOS.sh` and launched the unpacked app in Chinese and English. All six menu entries led to the corresponding topic in a single help window. Searching the system Help menu for “左上角纯色” or “top-left pixel” opened the background removal instructions. Searching for “1024” and choosing Show All Help Topics listed three matching topics. The first guide displayed three distinct folder layouts with an accessible label and description for each. Using the arrow keys in the sidebar changed the displayed topic. All 19 Swift tests and 12 Node tests passed. Testing on physical Macs running macOS 14 and 26 and spoken VoiceOver checks remain pending.

## 2026-12-09 · Return to the current project when closing Help · [fbf64fb](https://github.com/BlankC6874/icon-kiln/commit/fbf64fb7b3d2df73e0a4e915b41b94957cf9af3c)

### Changes

The [File menu](../Sources/IconKiln/IconKilnApp.swift) provides Close Window (⌘W). Editor commands such as Export and Delete Selected Layer are disabled while the help window has focus. Closing Help returns to the canvas.

### Verification

Opened the archived transparent bands project in the unpacked arm64 app on macOS 27.2.1. Closing Help using File → Close Window or ⌘W returned to the selected image layer with PNG still set to 128 px. Reopening Help allowed another search. Closing Settings with ⌘W also returned to the same canvas.

## 2026-12-09 · Preview icons at the resolution used by each export format · [cc093b0](https://github.com/BlankC6874/icon-kiln/commit/cc093b0ed00f4634ea2c24fa6a5f8a2718015b77)

### Changes

Every template now previews PNG at the selected output size. Switching to ICNS or iconset ZIP shows the largest 1024-pixel slot. The suggested filenames are `icon.icns` and `iconset.zip`. For App Icon, the canvas scales the current Apple render to the selected PNG size and reuses the master when that size changes. Both layered ZIP formats use the full 1024 × 1024 canvas. Switching back to PNG restores the last size. See the [editor preview](../Sources/IconKiln/IconKilnApp.swift) and [export size rules](../Sources/IconKilnCore/ExportFormat.swift).

### Verification

In the previous packaged arm64 app on macOS 27.2.1, selected 64- and 1024-pixel PNG in turn for the same photo on the Folder template, switching to ICNS each time. The canvas showed different levels of detail. The two exported ICNS files were byte-identical. Repeated the sequence with Folder and App Icon in the fixed, unpacked app. In a 496 × 384-pixel crop from each canvas, the two PNG previews differed. Both ICNS previews matched the 1024-pixel PNG preview pixel for pixel.

Compared 100 single exports from each build across 16 current and legacy compositions using saved PNG sizes of 64 and 512 pixels. Decoding with `iconutil` and Pillow confirmed identical pixels before and after the fix for every PNG and every multi-size slot. In the fixed build, all 15 non-app compositions showed the exact pixels from the 1024-pixel slot for both ICNS and iconset ZIP. Both layered archives retained the same assets and manifests. All 36 batch outputs from the six current static compositions matched their corresponding single exports at every size. All 19 tests passed with `swift test`. Physical Macs running macOS 14 and 26 remain untested.

### Compatibility and migration

Existing projects retain their saved PNG size. Previously exported ICNS, iconsets and layered assets can still be used.

## 2026-12-09 · Export the current app icon appearance to ICNS, PNG and iconset · [38587e2](https://github.com/BlankC6874/icon-kiln/commit/38587e2eb2e9f594c2caef3eefc7672fd0b7088e)

### Changes

[Static exports](../Sources/IconKilnCore/ClassicExport.swift) use one 1024-pixel Apple render for the selected style and appearance. ICNS and iconset include ten standard slots. The editor enables static export when the current render is ready. [Batch export](../Sources/IconKilnCore/BatchExport.swift) renders each input with the same settings.

### Verification

Opened the legacy transparency fixture in the unpacked arm64 app on macOS 27.2.1. Exported macOS 27 Default, 27 Dark and 26 Mono ICNS files. After extraction with `iconutil -c iconset`, the largest PNG from each file matched the SHA-256 of the independent ictool 27.0 (129) render from the exported .icon. The ten Dark ICNS slots matched the iconset in size and alpha. After conversion to sRGB, the two legacy slots differed by less than one premultiplied channel level. The 128-pixel PNG matched its slot pixel for pixel. Single and batch 26 Mono ICNS files were identical. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-09 · Keep the selected template when changing export formats · [38587e2](https://github.com/BlankC6874/icon-kiln/commit/38587e2eb2e9f594c2caef3eefc7672fd0b7088e)

### Changes

The [editor](../Sources/IconKiln/IconKilnApp.swift) lists the formats supported by the selected template. All five offer static formats. App Icon also offers App Icon ZIP and Layer Assets ZIP.

### Verification

In the packaged app, selected Folder, Document, System Drive and External Drive in turn. Each stayed selected when switching between PNG and ICNS. Reopening a saved app icon project restored macOS 26, Mono and ICNS. All 17 Swift tests and 12 npm tests passed.

### Compatibility and migration

The [project reader](../Sources/IconKilnCore/IconProject.swift) restores the app icon template from the layered export format in older projects. New projects store the template, format, style and preview appearance. Reopen newly saved app icon projects with this build or later.

## 2026-12-09 · Align the restart button within the language settings group · [743159f](https://github.com/BlankC6874/icon-kiln/commit/743159f043949ac6f5eb7a81e2ad4c340fe4bec1)

### Changes

[Language settings](../Sources/IconKiln/AppSettings.swift) keeps the picker, explanation and conditional Restart Now button in one group. The restart button aligns with the right edge of Check Now in Updates.

### Verification

Opened Settings with ⌘, in the unpacked arm64 app on macOS 27.2.1. Switched from Chinese to English and back. Both interfaces displayed three rows in one rounded group with the two buttons aligned at their right edges. After restarting in English, the language group returned to two rows.

## 2026-12-09 · Restart from language settings and resume editing a saved project · [7fd065f](https://github.com/BlankC6874/icon-kiln/commit/7fd065f5f766d70a7680ce76227c47ba82f3d534)

### Changes

[Settings](../Sources/IconKiln/AppSettings.swift) shows Restart Now when the selected language preference differs from the one at launch. With canvas content or edit history, users can cancel, save and restart, or discard the canvas. After saving, the [editor](../Sources/IconKiln/EditorSession.swift) reopens the project in the new language.

### Verification

Opened the v1 transparency fixture in the unpacked arm64 app on macOS 27.2.1. Returning to the original language hid the button. Closing and reopening Settings retained the pending restart. Cancelled once, then chose Save and Restart. The Chinese editor restored the layer and exported a 128 × 128 PNG with independently verified alpha samples of 0, 0, 128 and 255. Cleared the canvas and restarted directly into English, where the restart button was hidden. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-09 · Rename the removable device template to External Drive · [c9e57b5](https://github.com/BlankC6874/icon-kiln/commit/c9e57b5a43c995785ab24ee32e1fef5c84006b52)

### Changes

The orange device card uses the [English label](../Sources/IconKilnCore/Resources/en.lproj/Localizable.strings) External Drive.

### Verification

Checked the template browser in the unpacked arm64 app on macOS 27.2.1. The card read External Drive in English and 可移动介质 in Simplified Chinese.

## 2026-12-09 · Shorten the settings window title · [c9e57b5](https://github.com/BlankC6874/icon-kiln/commit/c9e57b5a43c995785ab24ee32e1fef5c84006b52)

### Changes

The [settings window](../Sources/IconKiln/AppSettings.swift) uses the title Settings or 设置.

### Verification

Launched the same packaged app in English and Simplified Chinese and pressed ⌘, to verify each window title.

## 2026-12-09 · Add Chinese and English settings for the editor and system menus · [feded1f](https://github.com/BlankC6874/icon-kiln/commit/feded1f73578d4bc07562b9522db4c5f2cc35aa1)

### Changes

Open [language settings](../Sources/IconKiln/AppSettings.swift) from Icon Kiln → Settings… (⌘,). Choose System Default, Simplified Chinese or English. After relaunch, the system menus, file panels, editor, batch sheet and help use the selected language. The [packaging script](../Scripts/PackageMacOS.sh) includes both translations in the application bundle.

### Verification

Checked the Chinese system menus, application menu and settings in the unpacked arm64 app on macOS 27.2.1. Selected English and relaunched, then verified the editor, File menu, batch sheet, app icon export label and Settings shortcut. Returning to System Default restored Chinese on the test Mac. All 16 native and 12 Node tests passed. Physical Macs running macOS 14 and 26 remain untested.

### Compatibility and migration

Saved projects retain their export identifiers and user-provided layer names. Opening the repository’s v1 project in English and exporting it produced a 128 × 128 PNG. Independent alpha samples were 0, 0, 128 and 255.

## 2026-12-09 · Check for official releases manually or at launch · [feded1f](https://github.com/BlankC6874/icon-kiln/commit/feded1f73578d4bc07562b9522db4c5f2cc35aa1)

### Changes

[Update settings](../Sources/IconKiln/AppSettings.swift) show the installed version. Check Now queries the latest official release. Users can also enable checking at launch. When an update is available, the editor and settings link to its release page for download.

### Verification

A manual check in the packaged app reported that the installed 1.0.0 was current. A separate local test copy reporting version 0.9.9 with launch checking enabled displayed the official v1.0.0 release link in both the editor and settings.

### Compatibility and migration

Launch checking is off by default. Editing and exporting continue to work offline.

## 2026-12-09 · Manage layers, saving and export from the File menu · [240ec8e](https://github.com/BlankC6874/icon-kiln/commit/240ec8ecb2f548ab4b323225c057e7fa344fcc52)

### Changes

The [File menu](../Sources/IconKiln/IconKilnApp.swift) offers Add Layers (⌘O), Add Text Layer (⌥⌘N), Delete Selected Layer (⌘⌫), Save Project (⇧⌘S), Export (⌘S) and Batch Export (⇧⌘B). The menu and inspector share an undoable deletion action.

### Verification

Checked the unpacked arm64 app on macOS 27.2.1. Delete, Save Project and Export were disabled on an empty canvas. Imported a PNG from File, then used shortcuts to add text, delete the layer and undo. Pressing ⌘⌫ in the text field preserved the canvas layers. In the batch sheet, ⌘O opened its input picker. Independent reads found two layers in the saved project and a 256 × 256 RGBA PNG export. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-09 · Move layer selection and nudging to the Edit menu · [240ec8e](https://github.com/BlankC6874/icon-kiln/commit/240ec8ecb2f548ab4b323225c057e7fa344fcc52)

### Changes

The [Edit menu](../Sources/IconKiln/IconKilnApp.swift) lists layer selection and horizontal nudging after the system clipboard commands. Their existing Option-Command arrow shortcuts remain available.

### Verification

Invoked Nudge Right from Edit in the unpacked app and confirmed all four commands appeared there. Pressing ⌥⌘↑ selected the text layer above the base image. The standalone Layer menu was gone.

## 2026-12-09 · Remove the persistent render label from the app icon card · [c9f0973](https://github.com/BlankC6874/icon-kiln/commit/c9f0973654de8d7116dcccd7cc57970fd3e99f91)

### Changes

Once the preview is ready, the [app icon card](../Sources/IconKiln/IconKilnApp.swift) shows only the template name. Updates and failures still appear on the card, and the canvas retains the render tool and style information.

### Verification

Imported a transparent PNG in the packaged arm64 app on macOS 27.2.1 and verified that the finished card showed only its name. Used the Layer menu to nudge right and then left, exporting and independently decoding the layer at each step. The first nudge moved the artwork one canvas pixel. The second restored the original pixels.

## 2026-12-09 · Move undo and redo before the title and reorder trailing actions · [5697421](https://github.com/BlankC6874/icon-kiln/commit/569742136ef7a948f47462aaa67f3fedc121d4b9)

### Changes

The [editor toolbar](../Sources/IconKiln/IconKilnApp.swift) places the history capsule between the window controls and title. Its trailing actions are Open (Add Layers when populated), Batch Export and Save Project, in that order.

### Verification

Imported a PNG in the unpacked arm64 app on macOS 27.2.1 and used the capsule to undo and redo. Checked the title position, action order and import label in a 650-point-wide window. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-09 · Simplify the app icon render caption · [5697421](https://github.com/BlankC6874/icon-kiln/commit/569742136ef7a948f47462aaa67f3fedc121d4b9)

### Changes

The [preview canvas](../Sources/IconKiln/IconKilnApp.swift) drops the small image and repeated appearance name from the caption. It shows the Apple tool version and macOS style, with the appearance indicated by the segmented control.

### Verification

Selected the macOS 26 style and Mono appearance in the unpacked app. The caption showed ictool 27.0 (129) and macOS 26 with Mono selected below. The app icon ZIP exported from the app passed an integrity check.

## 2026-12-09 · Group undo and redo in one capsule · [049b68b](https://github.com/BlankC6874/icon-kiln/commit/049b68b07a66b31f60efa76e91506663beafcd50)

### Changes

The two arrows in the [toolbar](../Sources/IconKiln/IconKilnApp.swift) share one glass background and remain individually actionable.

### Verification

Imported a PNG in the unpacked arm64 app on macOS 27.2.1. The left arrow removed the imported layer and the right arrow restored it. A screenshot confirmed the shared capsule and center divider. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-09 · Label the import button according to canvas contents · [049b68b](https://github.com/BlankC6874/icon-kiln/commit/049b68b07a66b31f60efa76e91506663beafcd50)

### Changes

The [import button](../Sources/IconKiln/IconKilnApp.swift) reads 打开… (Open) on an empty canvas and 添加图层… (Add Layers) when it contains layers.

### Verification

Opened a transparent PNG in the packaged app, undid and redid the import, then cleared the canvas. The label followed the layer state at each step.

## 2026-12-09 · Add Finder icon instructions to the export footer · [049b68b](https://github.com/BlankC6874/icon-kiln/commit/049b68b07a66b31f60efa76e91506663beafcd50)

### Changes

A question mark at the lower left of the [editor](../Sources/IconKiln/IconKilnApp.swift) and [batch export sheet](../Sources/IconKiln/BatchView.swift) opens instructions for applying exported artwork to an app, file or folder.

### Verification

Opened the help in both views and checked the steps. A PNG exported from the editor independently decoded as 256 × 256 RGBA.

## 2026-12-09 · Align the empty canvas across all five templates · [bac03c9](https://github.com/BlankC6874/icon-kiln/commit/bac03c9ba74fceaa3b3818fb13e4f44119716509)

### Changes

Switching [empty canvas templates](../Sources/IconKiln/IconKilnApp.swift) keeps the import button and drop instructions in place. The application icon is scaled proportionally to compensate for transparent padding in the system artwork. The app icon appearance picker appears when the canvas contains a layer and disappears when the last layer is removed.

### Verification

Switched through all five templates in the unpacked app on Apple Silicon running macOS 27.2.1. The import button and instructions were pixel-identical across five screenshots of the same window size. Importing a transparent PNG revealed all three appearances. Removing the last layer hid the picker. The exported app icon ZIP passed an integrity check, and its layer decoded independently as 1024 × 1024 RGBA. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-09 · Rename the canvas style, background and edge padding controls · [261c44e](https://github.com/BlankC6874/icon-kiln/commit/261c44eb87c664c82354788b8786480f6e1a0407)

### Changes

The [canvas inspector](../Sources/IconKiln/IconKilnApp.swift) now uses **样式**, **背景** and **边缘留白（适用所有图层）**. Both READMEs use the new labels.

### Verification

Selected the app icon template in the unzipped arm64 build and checked all three visible labels and accessibility names. The full padding label and its percentage fit in a 650-point-wide window. Package verification and both README tree checks passed.

## 2026-12-09 · Show layer scope in the padding and scale slider labels · [1dd065e](https://github.com/BlankC6874/icon-kiln/commit/1dd065e0053c5d09bbed5690e29f3da5437b5929)

### Changes

The [inspector](../Sources/IconKiln/IconKilnApp.swift) labels padding as applying to all layers and scale as applying only to the selected layer. Both sliders use the same wording for accessibility.

### Verification

Imported FMOD Studio.app in the unzipped build on arm64 macOS 27.2.1. Both labels and their percentages were fully visible in a 650-point-wide window. Set padding to 10% and the selected layer’s scale to 80%, then exported an app icon ZIP. The archive passed an integrity check and contained a 1024 × 1024 foreground PNG.

## 2026-12-09 · Move preview appearance below the canvas and explain its export behavior · [c93db6d](https://github.com/BlankC6874/icon-kiln/commit/c93db6d979b70992e26693b3e43e52520d22ceaa)

### Changes

The [appearance selector](../Sources/IconKiln/IconKilnApp.swift) sits below the main app icon preview. Hovering explains that Default and Dark export the same design. The same text is available to accessibility tools.

### Verification

Imported FMOD Studio.app into the unzipped build on arm64 macOS 27.2.1. The entire explanation was visible in the narrow window and disappeared when the pointer left. Exported one ZIP each from Default and Dark. The extracted icon.json and foreground PNG were byte-identical across exports. The foreground decoded as a 1024 × 1024 image with alpha.

## 2026-12-09 · Retain the last Apple render while editing an app icon · [c93db6d](https://github.com/BlankC6874/icon-kiln/commit/c93db6d979b70992e26693b3e43e52520d22ceaa)

### Changes

The [editor](../Sources/IconKiln/IconKilnApp.swift) requests Apple rendering automatically. The canvas and [template card](../Sources/IconKiln/TemplateBrowser.swift) retain the previous image and indicate when an update is pending. The first render shows progress. Failures explain the issue and offer a retry.

### Verification

Changed padding from 0% to 10% on the dark FMOD icon in the unzipped build. A 528 × 528 region of the canvas matched the preceding frame pixel for pixel while updating. After completion, 179,874 pixels differed. A separate instance with ictool execution restricted showed the tool requirement and a retry button. Export remained available. All 16 Swift and 12 script tests passed. This walkthrough used macOS 27.2.1.

## 2026-12-09 · Check that first-time users can tell what controls affect · [c93db6d](https://github.com/BlankC6874/icon-kiln/commit/c93db6d979b70992e26693b3e43e52520d22ceaa)

### Changes

The [contributor guide](../AGENTS.md) and [design guidance](DESIGN.md) call for controls next to the content they affect and clear distinctions between preview and export settings. Both READMEs describe the app icon workflow.

### Verification

Checked the labels, placement and export behavior in the packaged app against both READMEs. The README tree check and git diff --check passed.

## 2026-12-09 · Show hover help beside the disabled crop option · [f75bc40](https://github.com/BlankC6874/icon-kiln/commit/f75bc40ac4464eaefbe463ec195ecbccdf3e1a00)

### Changes

The [inspector](../Sources/IconKiln/IconKilnApp.swift) tracks the pointer across the entire crop row while the checkbox stays disabled. Entering the row displays the reason beside it inside the inspector. Leaving dismisses the text. The checkbox exposes the same explanation to accessibility tools.

### Verification

Imported REAPER.app in the unzipped application on arm64 macOS 27.2.1 and confirmed the disabled checkbox in the app icon template. All 16 Swift tests, 12 script tests and both README tree checks passed. XCTest timed out while enabling UI automation. Visible pointer entry and exit remain to be confirmed.

## 2026-12-09 · Preserve transparent edges when importing legacy app icons · [d5fd4a6](https://github.com/BlankC6874/icon-kiln/commit/d5fd4a6da3bf673bc92c9362780678fb7243b810)

### Changes

[App icon import](../Sources/IconKilnCore/Artwork.swift) reads the largest available representation in the app’s declared legacy icon file and fits it onto a transparent layer. This omits the gray plate the system adds to icons such as REAPER’s. Finder custom icons take precedence. Apps with named asset catalog icons or no readable standalone artwork keep their Finder appearance.

### Verification

Opened REAPER.app in the unzipped application on arm64 macOS 27.2.1, saved a project and exported a folder PNG and an app icon ZIP. Independent decoding found opaque gray (190, 190, 190) at (145, 785) in the 1024 × 1024 Finder snapshot and full transparency there in both the imported layer and the ZIP foreground. The ZIP foreground matched the imported pixels, and the folder PNG matched after reopening the project. A custom Finder icon matched its previous snapshot pixel for pixel. All 16 Swift tests passed, including a regression case for transparent edges and semitransparent gray artwork. This run used macOS 27.2.1.

### Compatibility and migration

Existing projects retain their saved pixels. To replace an older gray-backed layer, reimport the source app, position the new layer and remove the old one.

## 2026-12-09 · Disable fill and crop for matching aspect ratios · [1246bf6](https://github.com/BlankC6874/icon-kiln/commit/1246bf6eed345d0b15989ce024ba75b06886ba66)

### Changes

The [layer inspector](../Sources/IconKiln/IconKilnApp.swift) dims **填满并裁切** when an image and its template frame share an aspect ratio. Hover and accessibility help explain why. Switching back to a frame with a different ratio restores the layer’s previous choice. The [renderer](../Sources/IconKilnCore/Artwork.swift) uses the oriented source dimensions for layout so thumbnail rounding cannot change crop availability.

### Verification

On arm64 macOS 27.2.1, imported REAPER.app in the unzipped application. The app icon template dimmed the checkbox and its accessibility help explained the matching ratios. The document template enabled the control and restored its checked state after switching away and back. Exported the wide color-band project with each setting. Independent decoding found 11,712 differing pixels in the two 128 × 128 PNGs. All 15 Swift tests passed, including an oriented JPEG and a nearly square SVG. The system hover tooltip was not captured separately.

## 2026-12-09 · Import the current Finder icon of a Mac app · [7e6c5ba](https://github.com/BlankC6874/icon-kiln/commit/7e6c5bae213f50701aad2edb3ee8b4e235262953)

### Changes

Choose a `.app` in the open panel or drop it onto the canvas. The [importer](../Sources/IconKilnCore/IconProject.swift) captures its current Finder icon as one 1024 × 1024 PNG layer stored in the project. The [batch panel](../Sources/IconKiln/BatchSession.swift) accepts apps as well. Edited artwork uses the existing export formats and save panel.

### Verification

Used the open panel in the unpacked arm64 app on macOS 27.2.1 to import a sample app with a custom Finder icon. Independently decoded the stored PNG and matched the assigned image pixel for pixel. After editing, reopening and exporting, the source app’s file contents, FinderInfo and resource fork fingerprints matched the originals. `node Scripts/CheckClassicExports.mjs <run-directory>` verified PNG restoration and all ten multi-size representations. A batch import of Finder.app produced a 256 × 256 Finder.png. All 13 Swift tests passed, including rejection of an invalid app directory. Cross-window dragging was not separately exercised by hand in this run.

## 2026-12-09 · Shorten the template heading to 模版 · [7e6c5ba](https://github.com/BlankC6874/icon-kiln/commit/7e6c5bae213f50701aad2edb3ee8b4e235262953)

### Changes

The [template panel](../Sources/IconKiln/TemplateBrowser.swift) uses the two-character heading. Both READMEs follow the label shown in the app.

### Verification

Checked the heading in the unpacked app before and after importing an application icon.

## 2026-12-09 · Show five native macOS icons on the empty canvas · [b39f9c6](https://github.com/BlankC6874/icon-kiln/commit/b39f9c64ef347b5357853c25e070d8fa28b5e254)

### Changes

The [template browser](../Sources/IconKiln/TemplateBrowser.swift) shows unmodified [system artwork](../Sources/IconKilnCore/SystemIcon.swift) for applications, folders, documents, the system disk and removable media. Selecting a card shows the system icon on the empty canvas. Importing adds the current layers to the previews. The folder has one card with badge, tint and cover compositions. The catalog drops the original-image template and hand-drawn styles.

### Verification

All 12 Swift tests passed on arm64 macOS 27.2.1. Built with `bash Scripts/PackageMacOS.sh`, launched from the extracted ZIP and visually checked the five empty-state icons, including the silver system disk and orange removable drive. Imported a photo and saved six distinct 256 px compositions. Switched between Apple rendering and the approximate preview. Clearing restored the native artwork. `CheckClassicExports.mjs` verified project restoration and ten matching ICNS and iconset sizes. `CheckNativePNG.mjs` verified alpha samples from a legacy project. Physical Macs running macOS 14 and 26 remain untested.

### Compatibility and migration

New projects start with the system folder. Existing files retain their saved compositions and layers. The [archived project](../Tests/fixtures/alpha-bands-v1.iconkiln) exercises original-image compatibility.

## 2026-12-09 · Compare current artwork in the template browser · [2d5b519](https://github.com/BlankC6874/icon-kiln/commit/2d5b519f564bbd7dd3c99a52b452a61c43440e1c)

### Changes

The [template browser](../Sources/IconKiln/TemplateBrowser.swift) builds scrollable thumbnails from the current layers. Selecting the app icon enters layered export. A static template restores the classic format. Version 1 projects can store the selected template and export format.

### Verification

Ran `swift test` on arm64 macOS 27.2.1. All 11 tests passed. Built with `bash Scripts/PackageMacOS.sh`, unpacked the ZIP, opened the full-bleed photo in the app and exported individual templates. After clearing and reopening the tinted badge project, the PNG pixels matched. Opening an archived M2 project reproduced the historical PNG pixel for pixel.

### Compatibility and migration

All four original templates retain their compositions. Older projects without a stored format open in PNG mode. Continue editing projects that use the new templates with this build or later.

## 2026-12-09 · Compare two generations of Liquid Glass app icons · [2d5b519](https://github.com/BlankC6874/icon-kiln/commit/2d5b519f564bbd7dd3c99a52b452a61c43440e1c)

### Changes

The [Apple preview](../Sources/IconKilnCore/AppleIconPreview.swift) and [layered exports](../Sources/IconKilnCore/LayeredExport.swift) use the same document builder. A compatible local Icon Composer renders current artwork for macOS design generations 26 and 27 in Default, Dark and Mono. The canvas includes the tool version and a 32-point preview. Disabling the tool or a rendering failure displays an approximate composition.

### Verification

Viewed all six combinations in the unpacked app. Each displayed ictool 27.0 (129), the selected generation and appearance. Switching Apple rendering off and on updated both the canvas and thumbnail labels. Edited the front layer tint of a two-SVG composition and saved both ZIP formats. Running `bash Scripts/CheckLayeredExports.sh <run-directory>` verified six Apple renders and the Xcode build. Finder and Dock on a physical macOS 26 system remain untested.

## 2026-12-09 · Add Finder folder, document, storage and photo templates · [2d5b519](https://github.com/BlankC6874/icon-kiln/commit/2d5b519f564bbd7dd3c99a52b452a61c43440e1c)

### Changes

The [template renderer](../Sources/IconKilnCore/TemplateArtwork.swift) uses the current system folder image for a plain badge, tinted badge or cover. Additional templates include an external drive, USB stick, SD card and photo stack. The [full-page document](../Sources/IconKilnCore/Artwork.swift) crops artwork around its folded corner. Folder previews and static exports use the same compositing rules.

### Verification

Exported three Finder-style folders, two documents, three devices and a photo stack from the packaged app. Independent decoding found nine distinct 256 × 256 PNGs with transparent corners. Checked all three custom folder icons in Finder icon view on macOS 27.2.1. Ran `node Scripts/CheckClassicExports.mjs <run-directory>` to verify PNG restoration and the names, dimensions, transparency and matching pixels of all ten ICNS and iconset representations.

## 2026-12-09 · Check both README trees in CI · [1456b4c](https://github.com/BlankC6874/icon-kiln/commit/1456b4c93bcbc136275a898e723145b2e26a96d0)

### Changes

The [readme-tree workflow](../.github/workflows/readme-tree.yml) runs on pull requests targeting main and pushes to main. The [checker](../Scripts/CheckReadmeTree.mjs) compares full paths against the Git index, including parent directories and exact casing. It flags duplicates, missing descriptions and misaligned comment markers with the README filename and line number. Stage new paths before running `npm run check:readme` locally.

### Verification

Ran `npm ci`, `npm test` and `npm run check:readme` in a clean checkout on macOS 27.2.1. All 12 tests passed and both trees covered 60 tracked files and their parent directories. In a temporary copy, staged an undocumented file, changed a directory’s case, removed a description and moved one English comment marker from column 45 to 46. The checker exited with a failure and reported all four issues.

## 2026-12-08 · Align resource descriptions in both README trees · [8a929d7](https://github.com/BlankC6874/icon-kiln/commit/8a929d77e3fffc27e43deb60a8cc2258ba318a98)

### Changes

The [Chinese](README.md#仓库结构) and [English](README_EN.md#repository-structure) trees place every description in a single column with space after the longest path. The [contributor guide](../AGENTS.md#文档随行为更新) describes how to maintain the alignment.

### Verification

Compared the path and description text on all 76 rows in each tree. Every `#` starts in column 45, with a minimum gap of six spaces. `git diff --check` passed.

## 2026-12-08 · Append implementation commit IDs to change titles · [1880a18](https://github.com/BlankC6874/icon-kiln/commit/1880a18668c960949da5c469b7703d82f7b6e261)

### Changes

Each change title ends with a middle dot and its implementation commit ID. The 21 historical entries in each language now identify the corresponding changes in Git. The [contributor instructions](../AGENTS.md#changelog-条目验收) explain how to record the ID after committing the change. The [PR check](../Scripts/CheckChangelog.mjs) compares dates and IDs across languages and verifies that each commit is reachable from the branch.

### Verification

Traced all 21 earlier headings to their changes in Git. All six `npm test` cases passed, including migration of old headings, mismatched dates or IDs, missing IDs and unreachable commits.

### Compatibility and migration

Use the new heading anchors, including the commit ID, in PR descriptions and bookmarks to the current changelog. Permalinks to older revisions retain the headings from those revisions.

## 2026-12-08 · Describe every repository resource in the README trees · [90c942b](https://github.com/BlankC6874/icon-kiln/commit/90c942be211a2d54a6fff9f2aed4fb1fa9f84f60)

### Changes

The [Chinese](README.md#仓库结构) and [English](README_EN.md#repository-structure) trees show where to find each source file, tool, sample, test, project manifest and document, with its purpose beside the name. The [contributor instructions](../AGENTS.md#文档随行为更新) require updating both trees when a path or responsibility changes.

### Verification

Reconstructed the full paths from each README tree and compared them with `git ls-files` and its parent directories. Both trees cover 57 files, 18 subdirectories and the repository root, with a description on every line.

## 2026-12-08 · Simplify the AppleIcon sample project layout · [98b6061](https://github.com/BlankC6874/icon-kiln/commit/98b606162eae7e978a88dbf8f67ac66040de1cf0)

### Changes

The [sample source](../Experiments/AppleIcon/IconProbe/IconProbe.swift) and [Xcode project](../Experiments/AppleIcon/IconProbe.xcodeproj) now sit side by side under AppleIcon. The [generator](../Experiments/AppleIcon/Generate.ts) and [layered export check](../Scripts/CheckLayeredExports.sh) copy both into each standalone project. The [experiment guide](../Experiments/AppleIcon/README.md#复跑) uses the new sample, reference and script paths.

### Verification

On Apple Silicon with macOS 27.2.1 and Xcode 27.2, ran `node Experiments/AppleIcon/Generate.ts` followed by `bash Experiments/AppleIcon/Verify.sh "$run"` on its output. All three sample projects compiled and all 18 renders passed independent decoding. The layered export check validated six more renders and compiled its sample. A clean source build passed ten Swift tests and four npm tests. The packaged app passed signature verification and launched from the extracted ZIP.

### Compatibility and migration

Remove `probe/` from local project paths and use `Reference/`, `Samples/`, `CheckRenders.mjs`, `Generate.ts` and `Verify.sh` in commands and bookmarks. Existing run directories can still be passed to the renamed verification script.

## 2026-12-08 · Rename the experiment directories to Experiments/AppleIcon · [1cb0f2f](https://github.com/BlankC6874/icon-kiln/commit/1cb0f2f6bbe4f6624406c25e620fabc491d84ad5)

### Changes

The [Apple icon experiment](../Experiments/AppleIcon/README.md) now lives at `Experiments/AppleIcon/`. The [naming guide](../AGENTS.md#文件与目录命名) applies PascalCase to these two directories. Packaging, layered export checks, native tests and artwork credits use the new location.

### Verification

On Apple Silicon running macOS 27.2.1, compared all 16 tracked paths relative to the experiment directory. Ran the documented generator and verification commands. All three sample projects compiled and all 18 PNGs passed independent decoding. The layered export check verified six renders and compiled its sample. A clean source build passed ten Swift tests and four npm tests. The package passed signature verification and launched after extraction.

### Compatibility and migration

Update the `experiments/apple-icon/` prefix in local commands and bookmarks to `Experiments/AppleIcon/`. For example, run the generator with `node Experiments/AppleIcon/generate.ts`.

## 2026-12-08 · Use PascalCase for Scripts and its files · [1d7c516](https://github.com/BlankC6874/icon-kiln/commit/1d7c5162485c14a9936280659bc43c0558694e60)

### Changes

The [Scripts directory](../Scripts/) and its file stems now use PascalCase. Extensions and the `.test.mjs` suffix follow the existing [naming convention](../AGENTS.md#文件与目录命名). npm, GitHub Actions, the Apple icon experiment and the [build instructions](../README_EN.md#build-from-source) use the new paths.

### Verification

On Apple Silicon with macOS 27.2.1, exported a clean source tree from the Git index and checked the exact spelling of all nine script paths. All four npm tests and ten Swift tests passed. Ran `bash Scripts/PackageMacOS.sh`, verified the signature and launched the app from the extracted ZIP. The renamed PNG, classic and batch checks passed against archived outputs. The layered check produced six Apple renders and compiled the sample app with Xcode. The experiment generator also created three sample packages under the versioned results directory.

### Compatibility and migration

Update both the directory and filenames in local commands, bookmarks and automation. For example, replace `bash scripts/package-macos.sh` with `bash Scripts/PackageMacOS.sh`. Commands in historical verification entries retain their original spelling.

## 2026-12-08 · Show captions below glass toolbar buttons · [f7ae30e](https://github.com/BlankC6874/icon-kiln/commit/f7ae30e37e522ccd7b33eacb02a82459469dd7bb)

### Changes

Each of the five [toolbar actions](../Sources/IconKiln/IconKilnApp.swift) has a symbol with its name underneath. The [packaging script](../Scripts/PackageMacOS.sh) records the build SDK in the executable so supported systems draw the native Liquid Glass controls. The minimum deployment target is macOS 14.

### Verification

On Apple Silicon with macOS 27.2.1 and Xcode 27.2, a clean source build passed all ten `swift test` cases. Ran `bash scripts/package-macos.sh` and launched the extracted app. The executable reported SDK 27.2 and minimum OS 14.0 in `vtool -show-build`. All five captions were visible in a 650-point-wide window. Opened the transparency fixture, undid the import to return to an empty canvas, then restored the layer with Redo. The batch button opened the queue and Save Project wrote a project file. The [independent PNG check](../Scripts/CheckNativePNG.mjs) confirmed a 128 × 128 export with alpha samples of 0, 0, 128 and 255. Physical Macs running macOS 14 and 26 remain untested.

## 2026-12-08 · Archive local test runs by release version · [f7ae30e](https://github.com/BlankC6874/icon-kiln/commit/f7ae30e37e522ccd7b33eacb02a82459469dd7bb)

### Changes

The [run directory script](../Scripts/NewTestRun.mjs) creates a separate directory for each run under its target release. The [Apple icon experiment](../Experiments/AppleIcon/README.md#复跑) uses the same script. The [archive convention](../AGENTS.md#本地验收归档) specifies when to advance the version after a release.

### Verification

Moved ten historical runs to `test-results/test-results-1.0.0/` and verified that each directory retained its inode. Ran `node scripts/new-test-run.mjs toolbar` and `node experiments/apple-icon/generate.ts`. Both created runs under `test-results-1.0.1/`. All three sample ZIPs passed integrity checks and their manifests matched the extracted copies.

### Compatibility and migration

Historical runs can be found by appending their original directory names to `test-results/test-results-1.0.0/`. Update paths in local commands that refer to those runs.

## 2026-12-08 · Prepare the first Apple Silicon distribution · [afe7871](https://github.com/BlankC6874/icon-kiln/commit/afe78714a2d64f7d85f9a74b25e44d2bae7c6df0)

### Changes

The [packaging script](../Scripts/PackageMacOS.sh) produces the 1.0.0 arm64 ZIP and SHA-256 file. The app includes [GPL-3.0-only](../LICENSE) and [asset credits](../NOTICE.md). The [installation guide](../README_EN.md#install-update-and-roll-back) covers origin checks, notarization status, upgrades and rollback.

### Verification

On Apple Silicon running macOS 27.2.1 with Xcode 27.2, a clean source tree passed ten Swift tests and four changelog tests. Verified the extracted architecture, version, signature, resources and license. Installed 1.0.0 in an isolated location, rolled back to the retained 0.3.0 test build and upgraded to 1.0.0. Opened the same M2 project in each app and exported three PNGs byte-identical to the historical output. The binary is ad hoc signed and spctl rejected it. Testing on physical Macs running macOS 14 and 26 and first-launch approval on other Macs remain pending.

## 2026-12-08 · Export batches and retry individual items · [001c494](https://github.com/BlankC6874/icon-kiln/commit/001c4940ed9f36f75391525e9093c7175c2165d5)

### Changes

The [batch sheet](../Sources/IconKiln/BatchView.swift) applies the current canvas to multiple inputs, reports each result, and supports cancellation, retry, and saving successful items. The [walkthrough](USER_GUIDE_EN.md#batch-export) covers limits, filename collisions, and keyboard commands.

### Verification

In the extracted app on Apple Silicon and macOS 27.2.1, two inputs with matching stems succeeded alongside one invalid file. Repairing it in place and retrying completed all three. The [independent decoder](../Scripts/CheckBatchExports.mjs) checked three 256 px PNGs and pixel stability across retry. Cancelling a 19-item ICNS queue retained four completed items. Used keyboard shortcuts in the narrow window to select, nudge and save; reopening the project restored its layers. Enabled VoiceOver for list navigation, verified filenames, errors and actions in the accessibility tree, and restored the prior setting. Spoken output was not captured or checked. All ten native tests passed.

## 2026-12-08 · Export editable layered app icons · [df1c14a](https://github.com/BlankC6874/icon-kiln/commit/df1c14a7ebd13f39234a7a20ae7d565d8753d34b)

### Changes

The [native editor](../Sources/IconKiln/IconKilnApp.swift) supports layer tint, an editable app icon background, a Composer package and a separate archive of layers and original artwork. See the [walkthrough](USER_GUIDE_EN.md#layered-app-icons).

### Verification

On Apple Silicon, macOS 27.2.1 and Xcode 27.2, imported two SVGs into the extracted app, tinted the front layer and exported both ZIPs. Checked order, artwork, original files, and Default, Dark and Mono renders for generations 26 and 27. Changed Solid to Automatic in Composer, saved, reopened and compiled. On 27 Default, the overlap sample changed from RGB (61,135,241) to (218,149,104) while the background layer stayed (66,122,121). All eight Swift tests passed.

### Compatibility and migration

An M2 v1 project opened in the app and exported a byte-identical PNG. The 128 px alpha baseline returned 0, 0, 128, 255. Testing on an actual macOS 26 system remains pending.

## 2026-12-08 · Add a native workbench UI review checklist · [4b17c4b](https://github.com/BlankC6874/icon-kiln/commit/4b17c4b71c450caf74d3d6b29b26dd514ad5ef1c)

### Changes

- The [workbench checklist](DESIGN.md#工作台界面走查) gives contributors concrete ways to review export feedback, keyboard focus, contrast in light and dark appearances, and inspector layout in a narrow window.

### Verification

- Checked that both changelog entries link to the new section, verified the upstream checklist reference, and ran `git diff --check` in the local checkout. This documentation change introduces review criteria for future UI changes.

## 2026-12-08 · Edit layers and export classic icons in the native workbench · [81d3734](https://github.com/BlankC6874/icon-kiln/commit/81d373470806c3e86406e7b2a85e24f0a0796238)

### Changes

- The [M2 editor](../Sources/IconKiln/IconKilnApp.swift) imports PNG, JPEG, and static SVG. Compose image and text layers using original, tile, folder, or document templates and undo or redo edits. The [portable project format](../Sources/IconKilnCore/IconProject.swift) embeds original artwork and editing parameters in one versioned file.
- [Classic export](../Sources/IconKilnCore/ClassicExport.swift) renders the same composition to PNG, ten standard iconset members, and ICNS. Dedicated alpha masks preserve translucent edges in the 16 px and 32 px standard-resolution ICNS slots. The [user guide](../README_EN.md) covers input limits, manual Finder use, and verification steps.

### Verification

- On Apple Silicon with macOS 27.2.1, all seven Swift tests passed in a clean source tree. Ran `bash scripts/package-macos.sh`, verified the extracted app’s signature, and used it to import a JPEG, select the folder template, add a text layer, undo, redo, save the project, and export. Reopening the project after clearing the canvas restored its template and layers.
- The [independent format check](../Scripts/CheckClassicExports.mjs) confirmed the edits changed the PNG and the 256 × 256 export after reopening was pixel-identical to the saved composition. Decoding the ICNS with iconutil and reading the ZIP with unzip yielded ten matching names, dimensions, and pixel buffers when decoded with pngjs. Also opened and exported a static SVG through the app. The 128 × 128 PNG baseline returned alpha values of 0, 0, 128, and 255. All four npm tests passed.

### Compatibility and migration

- Existing PNGs open in the original template. ⌘S still exports the result. Use ⇧⌘S for an editable project. The test package stays local. Testing on macOS 14, the minimum deployment target, is still pending.

## 2026-12-08 · Standardize the bilingual changelog filenames · [c109f85](https://github.com/BlankC6874/icon-kiln/commit/c109f858722146141de1ba8f46814bbb3756048c)

### Changes

- The [naming guide](../AGENTS.md#文件与目录命名) specifies `CHANGELOG.md` and `CHANGELOG_en.md`. Both READMEs, the language switchers, and the [PR checker](../Scripts/CheckChangelog.mjs) now use the new names.

### Verification

- Checked the exact case of the filenames in Git and the relative links in the documentation. All `npm test` cases passed, including a PR link that uses the old spelling and should be rejected.

## 2026-12-08 · Standardize native project paths and test package names · [1ea7f40](https://github.com/BlankC6874/icon-kiln/commit/1ea7f40691d904407d2a59bbc78b2a6ef44f8a0b)

### Changes

- Moved the [native tests](../Tests) to the default SwiftPM layout and the packaging resources to [macos](../macos). The [M1 sample source](../Experiments/AppleIcon/IconProbe/IconProbe.swift) now shares its name with the Xcode target. The [naming guide](../AGENTS.md#文件与目录命名) covers directories, source files, assets, documentation, and build outputs.
- The [packaging script](../Scripts/PackageMacOS.sh) now produces a lowercase ZIP name. The existing local ZIP was renamed in place. Files from the two native verification runs now live in `test-results/native-001/` and `test-results/native-002/`.

### Verification

- On Apple Silicon, both Swift tests passed in a clean source tree. Ran `bash scripts/package-macos.sh`, extracted the ZIP, verified the signature, and launched the extracted app. All four `npm test` cases passed.
- Generated three sample projects with `node experiments/apple-icon/generate.ts`, then compiled them with `bash experiments/apple-icon/verify.sh "$run"`. All 18 reference images passed independent decoding checks.

### Compatibility and migration

- The packaging command stays the same. Update scripts that consume the ZIP to read `dist/macos/icon-kiln-macos-<arch>.zip`. Previously generated M1 projects can still be checked with the current verification script.

## 2026-12-08 · Add English documentation and adopt bilingual contributions · [d06faf4](https://github.com/BlankC6874/icon-kiln/commit/d06faf4d5f7190dcd5e186e14517dd1bcd6addaa)

### Changes

- Added an [English README](../README_EN.md) and an English changelog covering all eight previous entries. Appended an English translation to the Chinese GitHub About description. The [contributor guidelines](../AGENTS.md#文档随行为更新) now require contributors to keep both editions in sync and write commits, pull requests, and merge messages in Chinese and English.

### Verification

- Read back the About description from GitHub. Compared dates, sections, and recorded results across both changelogs and checked relative links and heading anchors. All four `npm test` cases and `git diff --check` passed. This change covers documentation and repository metadata.

## 2026-12-08 · Update the repository description and clean up local web artifacts · [bac90f9](https://github.com/BlankC6874/icon-kiln/commit/bac90f99a7215386d211221426b77cfa0ea7564f)

### Changes

- Updated GitHub About to match the [README](../README_EN.md) and describe offline PNG processing in the SwiftUI app. Removed the old web build, browser test artifacts, and the [ignore rule for Playwright reports](../.gitignore). Reinstalled development dependencies from the [current lockfile](../package-lock.json).

### Verification

- Read back the description and topics from GitHub. The dependency tree from `npm ls --all` matched the lockfile. All four `npm test` cases passed.
- Cleanup accidentally removed the local native test artifacts. The ZIP and app were restored from a clean build of the same source, and signature verification passed. A fresh export from the extracted app decoded independently to 128 × 128 pixels with alpha values of 0, 0, 128, and 255.

## 2026-12-08 · Retire the web deployment configuration · [7253180](https://github.com/BlankC6874/icon-kiln/commit/72531804ca6c6ea25134ae06ec6cdad3ca96de80)

### Changes

- Removed the Render setup link from the [migration notes](USER_GUIDE_EN.md#moving-from-the-web-prototype), deleted the merged deployment branch, and removed the empty GitHub production environment. [PR #3](https://github.com/BlankC6874/icon-kiln/pull/3) preserves the configuration and container test results.

### Verification

- Checked the remote branches with `git ls-remote --heads origin` and queried the GitHub API. The old deployment branch was gone, with zero environments and zero deployment records. `gh workflow list --all` listed only Changelog and macOS app.

## 2026-12-08 · Move PNG creation to an offline native Mac app · [75da2d1](https://github.com/BlankC6874/icon-kiln/commit/75da2d1e418bf03e9a781254499476b1c56732cb)

### Changes

- Added the [SwiftUI editor](../Sources/IconKiln/IconKilnApp.swift), [local PNG processing](../Sources/IconKilnCore/PNGIcon.swift), and a [packaging script](../Scripts/PackageMacOS.sh). Users can open a PNG in the system file picker, choose a square output size, preview the result, and export it. The M1 samples and compatibility matrix remain available.
- Updated the [M0–M5 roadmap](../AGENTS.md#实施顺序) for the native app and removed the web entry point and Render release workflow. The first test package stays local. A public GitHub Release is planned after all milestones pass acceptance.

### Verification

- Ran `swift test` and `bash scripts/package-macos.sh` on Apple Silicon with macOS 27.2.1 and Xcode 27.2. Launched the app from the extracted ZIP, opened a 256 × 128 PNG, and exported a 128 × 128 image. An independent pngjs check returned alpha values of 0, 0, 128, and 255. Clearing the image disabled export.
- The packaged app rejected an invalid file with a PNG extension, then opened and exported a valid image. The original file remained byte-for-byte identical. Native tests and packaging also passed from a clean source tree. Testing on macOS 14, the minimum deployment target, is still pending.

### Compatibility and migration

- Existing PNGs can be opened directly. HTTP sessions and temporary links expired with the web prototype. The [last web revision](https://github.com/BlankC6874/icon-kiln/tree/db7827c9bc3e92b0c035c2f2840bde216d41b52e) preserves its behavior and reproduction steps. The local build uses an ad hoc signature. Distribution checks are scheduled for M5.

## 2026-12-08 · Configure a free Render container for the web preview · [c17eda1](https://github.com/BlankC6874/icon-kiln/commit/c17eda1e70c509d54e5b302f5b04471fdb27b84c)

### Changes

- The [Render Blueprint](https://github.com/BlankC6874/icon-kiln/blob/db7827c9bc3e92b0c035c2f2840bde216d41b52e/render.yaml) defined a single free web service. The [release workflow](https://github.com/BlankC6874/icon-kiln/blob/db7827c9bc3e92b0c035c2f2840bde216d41b52e/.github/workflows/render.yml) was configured to check the container and deployed revision, then publish the service URL through GitHub Deployments. The [deployment guide](https://github.com/BlankC6874/icon-kiln/blob/db7827c9bc3e92b0c035c2f2840bde216d41b52e/README.md#在线访问与部署) covered initial setup, free-tier limits, and rollback.

### Verification

- On macOS, `PLAYWRIGHT_CHANNEL=chrome npm test` passed both browser tests covering upload, download, transparency, deletion, session isolation, and invalid input. The [Linux container run](https://github.com/BlankC6874/icon-kiln/actions/runs/48009167469) passed the same suite.
- With a 512 MiB memory limit and half a CPU core, one full-bleed 1024-pixel sample used 0.169 CPU seconds. Peak container memory was 42.2 MiB. Two concurrent samples used 0.186 CPU seconds in total, with peak memory of 53.9 MiB. Verification stopped at the container stage. A public instance was never launched.

### Compatibility and migration

- The web prototype gained a read-only `/api/health` endpoint. Its deployment configuration was later retired when the project moved to the native app.

## 2026-12-08 · Verify three editable icons from generation through compilation · [3b0c127](https://github.com/BlankC6874/icon-kiln/commit/3b0c127f5de5fac842bf848058b3087b4c0cda5a)

### Changes

- Added the [M1 compatibility experiments](../Experiments/AppleIcon/README.md) with the native reference project, original assets, extracted sample projects, Apple rendering comparisons, and outstanding checks. The [README](BUILDING_EN.md#m1-layered-icon-experiments) links to the reproduction steps.

### Verification

- On macOS 27.2.1, ran `node experiments/apple-icon/generate.ts`, then `bash experiments/apple-icon/verify.sh "$run"` with `run` set to the generator’s output directory. All three extracted icon packages opened in Icon Composer 27.0 and compiled with Xcode 27.2. All 18 reference images decoded independently at 256 × 256.
- Recolored the foreground of a layered copy, saved it, reopened it, and compiled it. In the generation 27 Default rendering, the overlap changed from orange to blue while the background sample kept its original value. The original sample app launched and its Finder icon was inspected. Dock appearance, a physical Mac running macOS 26, and custom appearance overrides still needed verification.
- On the same Mac, `PLAYWRIGHT_CHANNEL=chrome npm test -- --output=test-results/m0-browser` passed both M0 browser regression tests. All relative documentation links resolved, and `git diff --check` passed.

## 2026-12-08 · Check changelog entries on pull requests · [84217e5](https://github.com/BlankC6874/icon-kiln/commit/84217e5932a8b6b00088bb5b5375a89f6435bba5)

### Changes

- Added a [workflow](../.github/workflows/changelog.yml) that runs the [changelog checker](../Scripts/CheckChangelog.mjs) when a pull request changes. It checks dates and placement of new entries, section order and content, repository paths, and links from the PR description to each new entry. Errors include the changelog line number.

### Verification

- On macOS, `node --test scripts/check-changelog.test.mjs` passed four groups of cases covering valid entries, invalid dates, misplaced entries, empty sections, missing files, and PR links pointing to an older revision.
- In a [deliberately failing run on PR #2](https://github.com/BlankC6874/icon-kiln/actions/runs/48007637465), removing the entry link from the PR description blocked the merge. The check identified the missing anchor at line 3 of the changelog.

## 2026-12-08 · Establish the PNG resizing baseline and milestone branches · [6c0abbc](https://github.com/BlankC6874/icon-kiln/commit/6c0abbca6736d9fef320bec76ef5f99acd5fcd9b)

### Changes

- The [web prototype and startup guide](https://github.com/BlankC6874/icon-kiln/blob/db7827c9bc3e92b0c035c2f2840bde216d41b52e/README.md) covered upload, preview, download, and deletion. From M1 onward, each milestone starts on a branch from the latest `main` and merges through a pull request after the [merge checks](../AGENTS.md#pr-合并验收) pass.

### Verification

- The [M0 browser checks](https://github.com/BlankC6874/icon-kiln/blob/db7827c9bc3e92b0c035c2f2840bde216d41b52e/README.md#复现浏览器验收) on 2026-12-08 verified the alpha channel of a downloaded 128 × 128 PNG, invalid-file feedback, isolation between anonymous sessions, and invalidation of the download link after deletion.

## 2026-12-08 · Document how contributors record and verify changes · [6c0abbc](https://github.com/BlankC6874/icon-kiln/commit/6c0abbca6736d9fef320bec76ef5f99acd5fcd9b)

### Changes

- The [contributor guide](../AGENTS.md#贡献者工作方式) assigned responsibilities by file, specified when to check compatibility and update documentation, and tied verification to the scope of each change.
- Added [changelog requirements](../AGENTS.md#changelog-条目验收) and [PR merge criteria](../AGENTS.md#pr-合并验收). Authors record reproducible results. Reviewers check the final diff against the stated scope and evidence.

### Verification

- Checked relative links and target headings between the two Markdown documents locally and ran `git diff --check`. The change touched contributor documentation only. Browser tests were not run.
