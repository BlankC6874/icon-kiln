<p align="center"><img src="macos/app-icon.png" width="128" height="128" alt="Icon Kiln app icon"></p>

<h1 align="center">Icon Kiln</h1>

<p align="center"><a href="README.md">简体中文</a> · English · <a href="CHANGELOG_EN.md">Changelog</a> · <a href="Docs/USER_GUIDE_EN.md">User guide</a> · <a href="Docs/README_EN.md">Documentation</a></p>

Make Mac icons from a photo, a transparent logo or a layered design. Icon Kiln runs natively on Macs with Apple silicon. Give a Finder folder a photographic cover, or build a layered Xcode app icon that adapts to the system appearance.

**1.0.7 is in development.** Build from the current source to [create an AppIcon for iPhone and iPad](Docs/USER_GUIDE_EN.md#create-an-appicon-for-iphone-and-ipad) on your Mac. Export an editable `AppIcon.icon`, an `AppIcon.appiconset` for an Xcode asset catalog or a single 1024 px PNG. Projects retain the platform and iOS options. To reopen them in 1.0.6, [save a compatible copy](Docs/USER_GUIDE_EN.md#share-a-project-with-a-106-user). The download below is the 1.0.6 release.

![Editing a folder cover with a ceramic bowl photograph in Icon Kiln](Docs/Images/EditorEn.jpg)

## Install, update and roll back

**Requires a Mac with Apple silicon (arm64) and macOS 14 or later.** We tested the release on a Mac running macOS 27.3. Testing on physical Macs running macOS 14 and 26 is still pending.

Save the [app ZIP](https://github.com/BlankC6874/icon-kiln/releases/download/v1.0.6/icon-kiln-macos-arm64.zip) and its [checksum file](https://github.com/BlankC6874/icon-kiln/releases/download/v1.0.6/icon-kiln-macos-arm64.zip.sha256) in the same folder. Run this command in your download folder. Once it prints `OK`, unzip the archive and drag **Icon Kiln.app** to Applications.

```sh
shasum -a 256 -c icon-kiln-macos-arm64.zip.sha256
```

The app is ad hoc signed and has not been notarized by Apple. If macOS blocks the first launch, verify the source and checksum before following [Apple’s instructions](https://support.apple.com/en-us/102445).

To update from 1.0.5, choose **Settings… → Updates → Check Now**. **Replace test copies of 1.0.6 build 11 manually.** They share the release’s version and build number. Back up your projects and previous ZIP, quit all running copies with ⌘Q, replace the app and check the version in **Updates**. To roll back, reinstall the previous version and open your backups or [save a compatible copy](Docs/USER_GUIDE_EN.md#project-compatibility-and-rollback).

## Edit and save

Choose from App Icon, Folder, Document and Storage Media. To make the folder cover shown above, start with a photo.

1. Drag a PNG or JPEG photo into the window, select **Folder** and choose **Canvas → Style → Cover**. Select the photo and drag it in **Single Size** to adjust the crop.
2. Press **⇧⌘S to save an editable project**. Press **⌘S to export the icon** as PNG, ICNS or an iconset ZIP.
3. Press ⇧⌘C to copy the icon. Select the folder in Finder, press ⌘I, click the small icon at the top left of Get Info and press ⌘V.

[Adaptive Document icons](Docs/USER_GUIDE_EN.md#export-an-adaptive-document-icon-106) · [Batch export](Docs/USER_GUIDE_EN.md#batch-export) · [Layered app icons](Docs/USER_GUIDE_EN.md#layered-app-icons) · [Inputs, language and help](Docs/USER_GUIDE_EN.md#inputs-language-and-help)

## Build from source

Install Xcode and the macOS SDK on a Mac with Apple silicon. Run `swift test` and `bash Scripts/PackageMacOS.sh` from the repository root. The app and distribution archive appear in `dist/macos/`.

[Build and verification](Docs/BUILDING_EN.md) · [Repository structure](Docs/README_EN.md#repository-structure) · [Development log](Docs/DEVELOPMENT_LOG_EN.md)

## Credits

- We used [chinese-skill](https://github.com/Zakk-Lab/Chinese-skill) to review Simplified Chinese in the editor, Settings and the Help menu. Its guidelines helped us keep control names consistent and explain how to recover from errors.
- [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) guided the structure of our [changelog](CHANGELOG_EN.md). We group additions, changes and fixes by release so users can review them before updating.

## License and source

Distributed under [GPL-3.0-only](LICENSE). Each release includes corresponding source and build scripts from the same tag. See [NOTICE.md](NOTICE.md) for artwork and dependency credits.
