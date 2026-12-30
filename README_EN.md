<p align="center"><img src="macos/app-icon.png" width="128" height="128" alt="Icon Kiln app icon"></p>

<h1 align="center">Icon Kiln</h1>

<p align="center"><a href="README.md">简体中文</a> · English · <a href="CHANGELOG_EN.md">Changelog</a> · <a href="Docs/USER_GUIDE_EN.md">User guide</a> · <a href="Docs/README_EN.md">Documentation</a></p>

Icon Kiln is a native Mac app for creating icons. Turn a photo, a transparent logo or a layered design into a Finder icon or an app icon for Mac, iPhone or iPad.

**[Icon Kiln 1.0.7](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.7) · Build 17 · 2026-12-30** · [Compare with 1.0.6](https://github.com/BlankC6874/icon-kiln/compare/v1.0.6...v1.0.7)

Version 1.0.7 adds [app icons for iOS and iPadOS](Docs/USER_GUIDE_EN.md#create-an-appicon-for-iphone-and-ipad). Compare Liquid Glass previews for iOS 26 and 27. Export an editable `AppIcon.icon`, an `AppIcon.appiconset` for an Xcode asset catalog or a single 1024 px PNG.

![Icon Kiln’s iOS app icon template showing an orange circle over a green square](Docs/Images/EditorEn.jpg)

## Install, update and roll back

**Requires a Mac with Apple silicon (arm64) and macOS 14 or later.** We tested the editor and packaged app on macOS 27.3.1. Both iOS icon formats compiled for iPhone and iPad. We haven’t yet tested on physical Macs running macOS 14 or 26 or checked the icons on iPhone and iPad Home Screens.

Save the [1.0.7 app ZIP](https://github.com/BlankC6874/icon-kiln/releases/download/v1.0.7/icon-kiln-macos-arm64.zip) and its [checksum file](https://github.com/BlankC6874/icon-kiln/releases/download/v1.0.7/icon-kiln-macos-arm64.zip.sha256) in the same folder. Run this command in your download folder. Once it prints `OK`, unzip the archive and drag **Icon Kiln.app** to Applications.

```sh
shasum -a 256 -c icon-kiln-macos-arm64.zip.sha256
```

The app is ad hoc signed and has not been notarized by Apple. If macOS blocks the first launch, verify the source and checksum before following [Apple’s instructions](https://support.apple.com/en-us/102445).

**To update from 1.0.6**, choose **Settings… → Updates → Check Now**. Back up your projects and previous ZIP, then quit all running copies with ⌘Q. Replace the app and confirm that **Updates** shows 1.0.7 build 17. **Replace test copies of 1.0.7 build 17 manually.** The update check can’t distinguish them from the release.

**Before rolling back to [1.0.6 build 11](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.6)**, check your projects. Selecting iOS / iPadOS or keeping custom iOS settings saves a v7 project. Version 1.0.6 reads only v1 through v6. To keep your latest edits, [save a compatible copy](Docs/USER_GUIDE_EN.md#share-a-project-with-a-106-user) in 1.0.7 first. Reinstall 1.0.6 and open the copy or a pre-upgrade backup.

## Edit and save

To make the iOS app icon shown above, install a compatible version of Xcode or Icon Composer for Apple previews and static exports.

1. Import the [green square](Experiments/AppleIcon/Samples/back.svg), then the [orange circle](Experiments/AppleIcon/Samples/front.svg). Select **App Icon** and set **Canvas → Platform** to **iOS / iPadOS**.
2. Set **Background** to **Color**. Choose **PNG · 1024 px** at the bottom of the window. Use **OS Version** to compare iOS 26 and 27. Choose **Unprocessed** to see the square image you’ll export.
3. Press **⇧⌘S to save the project** with its layers and iOS settings. Press **⌘S to export the icon**. Both preview options produce the same PNG.

For Mac icons, choose **App Icon**, **Folder**, **Document** or **Storage Media**. Press ⇧⌘C to copy the icon, then [apply it in Finder](Docs/USER_GUIDE_EN.md#saving-projects-and-using-icons).

[Folder covers](Docs/USER_GUIDE_EN.md#make-your-first-folder-icon) · [Adaptive Document icons](Docs/USER_GUIDE_EN.md#export-an-adaptive-document-icon-106) · [Batch export](Docs/USER_GUIDE_EN.md#batch-export) · [Layered app icons](Docs/USER_GUIDE_EN.md#layered-app-icons) · [Inputs, language and help](Docs/USER_GUIDE_EN.md#inputs-language-and-help)

## Build from source

Install Xcode and the macOS SDK on a Mac with Apple silicon. Run `swift test` and `bash Scripts/PackageMacOS.sh` from the repository root. The local test app is always at `dist/macos/Icon Kiln.app`. Each packaging run replaces the app, ZIP and checksum in that folder.

[Contributing](CONTRIBUTING_EN.md) · [Build and verification](Docs/BUILDING_EN.md) · [Repository structure](Docs/README_EN.md#repository-structure) · [Development log](Docs/DEVELOPMENT_LOG_EN.md)

## Credits

- We used [chinese-skill](https://github.com/Zakk-Lab/Chinese-skill) to review Simplified Chinese in the editor, Settings and the Help menu. Its guidelines helped us keep control names consistent and explain how to recover from errors.
- [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) guided the structure of our [changelog](CHANGELOG_EN.md). We group additions, changes and fixes by release so users can review them before updating.

## License and source

Distributed under [GPL-3.0-only](LICENSE). Each release includes corresponding source and build scripts from the same tag. See [NOTICE.md](NOTICE.md) for artwork and dependency credits.
