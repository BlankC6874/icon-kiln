# Icon Kiln changelog

[简体中文](CHANGELOG.md) · English · [Development log](Docs/DEVELOPMENT_LOG_EN.md) · [Install, update and roll back](README_EN.md#install-update-and-roll-back)

Select a version to compare it with the previous release. Version 1.0.0 links to its source. See **Development log** for build and test results and **Post-release checks** for verification of the published downloads. Find past pull requests at the [top of the development log](Docs/DEVELOPMENT_LOG_EN.md).

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). App versions, build numbers and project formats are numbered separately.

## [Unreleased](https://github.com/BlankC6874/icon-kiln/compare/v1.0.7...main)

## [1.0.7](https://github.com/BlankC6874/icon-kiln/compare/v1.0.6...v1.0.7) - 2026-12-30

Build 17 · [Download and release notes](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.7) · [Development log](Docs/DEVELOPMENT_LOG_EN.md#2026-12-30--update-download-and-upgrade-instructions-for-107--69efb06) · [Post-release checks](Docs/DEVELOPMENT_LOG_EN.md#2026-12-30--verify-the-107-release-and-advance-the-test-directory-to-108--ee85dca)

### Added

- Choose **iOS / iPadOS** under **App Icon → Platform**, then select iOS 26 or iOS 27 under **OS Version**. Export a layered `AppIcon.icon` and preview it in Default, Dark, Mono and Tinted. Compare five sample sizes on light and dark backgrounds.
- When exporting `AppIcon.appiconset` for Xcode, use **Icon Appearance** to switch between Default, Dark and Tinted. Adjust dark and tinted brightness separately. **Preview Hue** is shared with the layered icon and affects only the preview. The exported tinted image stays grayscale.
- **Preview Processing** defaults to **Liquid Glass** for the asset catalog ZIP and **PNG · 1024 px**. Apple’s tool renders the selected catalog image as a single layer. For PNG, it renders the default appearance of the layered design. Choose **Unprocessed** to see the image you’ll export. Both formats require a current Apple render and fully opaque default artwork. The standalone PNG matches the default image in the asset catalog and has no alpha channel. [Instructions](Docs/USER_GUIDE_EN.md#create-an-appicon-for-iphone-and-ipad)

### Changed

- With **Show PNG previews at actual size** on, **Single Size** uses the export dimensions for all templates, including Mac app icons and 1024 px iOS / iPadOS PNGs. The English label above the canvas is now **Preview**.
- Both languages now clarify how automatic icon fitting, actual-size PNG previews, presets, and artwork replacement work. Search Help for **Open Recent**, **Add Text Layer**, **Retry Unfinished Items**, or **Reset iOS Settings** to find instructions.
- **Trim Transparent Edges** is now **Fit Artwork to Frame**. It scales the selected layer proportionally to its visible bounds and leaves other layers unchanged.

### Removed

- The **Remove Top-Left Color Everywhere** checkbox and its Help entry are gone. Existing projects keep the effect on the original artwork. Replacing artwork or applying a preset does not transfer the effect to a new image.

### Fixed

- In older app icon projects with color removal enabled, SVG layers with a transparent or translucent top-left corner now stay in vector form to prevent color shifts.

### Compatibility and migration

- Reopening a project restores the platform, iOS format, OS version, the appearance selected for each ZIP format, the shared preview hue and both brightness levels. Selecting iOS or retaining custom iOS options requires v7. Version 1.0.6 and 1.0.7 build 12 can open v1 through v6 only. Switch to macOS, click **Reset iOS Settings** if shown and [save a compatible copy](Docs/USER_GUIDE_EN.md#share-a-project-with-a-106-user).

## [1.0.6](https://github.com/BlankC6874/icon-kiln/compare/v1.0.5...v1.0.6) - 2026-12-22

Build 11 · [Download and release notes](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.6) · [Development log](Docs/DEVELOPMENT_LOG_EN.md#2026-12-22--update-download-and-upgrade-instructions-for-106--d2a582c) · [Post-release checks](Docs/DEVELOPMENT_LOG_EN.md#2026-12-23--archive-105-and-106-release-checks-and-advance-the-test-directory-to-107--869c9ab)

### Added

- Launch Icon Kiln once after installation, then double-click a `.iconkiln` project in Finder to open it. macOS adjusts the project icon’s layout to its display size.
- Find the last 10 projects you opened or saved under **File → Open Recent**. Projects with the same name show their folders.
- Press ⌘L to lock or unlock the selected layer. Locking prevents accidental moves, deletion and batch replacement without affecting exports.
- Save layouts and export settings on this Mac under **Presets**. Projects with matching layer types in the same order can reuse a preset while keeping their own images and text.
- Choose **Document → Style → Adaptive Document** to display an extension on larger icons. At 16 and 32 pt the artwork grows and the label disappears. ICNS and iconset ZIP preserve both layouts. The receiving app decides which image to use. PNG saves a single image. [Manual exports](Docs/USER_GUIDE_EN.md#export-an-adaptive-document-icon-106) leave file associations unchanged.
- Click **Show in Finder** after exporting an icon or saving a batch ZIP to locate the file.

### Changed

- The save panel suggests the project name or, for new work, the name of the lowest visible image layer. PNG filenames include the size, such as `Logo-256.png`.

### Compatibility and migration

- Version 1.0.6 opens existing projects directly. **Version 1.0.5 supports only v1 through v4.** For v5 projects with locked layers, unlock all layers and save a copy without changing templates.
- Selecting Adaptive Document or keeping an extension label requires v6, even with locked layers. To share with someone using 1.0.5, clear the extension in Adaptive Document, then switch to Plain Document or return to your previous non-adaptive template. Unlock all layers, check the layout and save a copy.
- If you installed the 1.0.6 test app (build 11), replace it manually. The release has the same build number, so the app won’t offer an update.

## [1.0.5](https://github.com/BlankC6874/icon-kiln/compare/v1.0.4...v1.0.5) - 2026-12-18

Build 8 · [Download and release notes](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.5) · [Development log](Docs/DEVELOPMENT_LOG_EN.md#2026-12-18--update-download-and-upgrade-instructions-for-105--432aa71) · [Post-release checks](Docs/DEVELOPMENT_LOG_EN.md#2026-12-23--archive-105-and-106-release-checks-and-advance-the-test-directory-to-107--869c9ab)

### Added

- Press ⌘V on the canvas to paste an image as a new layer with transparency intact. When editing text or numbers, paste still goes into the active field.
- Type percentages for scale, horizontal and vertical position, opacity and edge padding. Use ↑ or ↓ to fine-tune a value and double-click it to reset just that setting.
- Center layers horizontally, vertically or on both axes from **Edit** or the inspector. Guides appear as you drag near the center. Hold Option to move freely without snapping.
- Choose which visible image layer to replace before starting a batch. Retries keep that choice. Click a thumbnail to enlarge it, then use ← or → to review the previous or next result.
- Choose a window theme and light or dark mode independently in **Settings → Appearance**. Window colors leave your icon, clipboard copies and exports unchanged.

### Changed

- The update check now offers newer builds even when the version number stays the same.

### Compatibility and migration

- Projects in formats v1 through v4 need no conversion. Replace the 1.0.5 build 8 test app manually because the release has the same build number.

## [1.0.4](https://github.com/BlankC6874/icon-kiln/compare/v1.0.3...v1.0.4) - 2026-12-17

Build 7 · [Download and release notes](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.4) · [Development log](Docs/DEVELOPMENT_LOG_EN.md#2026-12-18--ship-voiceover-fixes-in-104-build-7--0990627) · [Build 6 post-release checks](Docs/DEVELOPMENT_LOG_EN.md#2026-12-17--verify-the-104-release-and-advance-the-test-archive--19eb6bb)

### Added

- Hide, duplicate and rename layers. Hidden layers stay in the project. Previews, clipboard copies and all exports skip them.
- Trim fully transparent margins from PNG and static SVG layers while keeping translucent edges. Choose **Restore Original Bounds** to bring back the margins.
- Use **File → Restore App Icon** to remove a custom Finder icon and restore the app’s default. Restoring the icon captured on first import requires a matching backup in the project. Both actions require you to select and confirm the app again and cannot be undone on the canvas.
- Click a successful batch thumbnail to inspect the result before saving. Layered ZIPs show an approximate preview.

### Changed

- All four template categories now use **Style** for layout choices. Both Single Size and Multiple Sizes show transparency on a checkerboard.
- Icon Kiln looks for Icon Composer in Xcode first. A compatible Xcode installation is enough.

### Fixed

- **[Build 7](https://github.com/BlankC6874/icon-kiln/commit/058be59468410671eac30ec454e5524c30088652), released 2026-12-18.** VoiceOver now reads the correct percentages for all five sliders, the main preview’s format and each image’s pixel size in Multiple Sizes.

### Compatibility and migration

- The original [build 6](https://github.com/BlankC6874/icon-kiln/commit/7c876f92b00fab76689d47480a39507407e2b1d8) checked only the version number. Download the new package from the [1.0.4 release page](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.4) and verify its new checksum. Quit and replace the app, reopen it and confirm build 7 in **Settings → Updates**.
- Hidden layers or trimmed margins require v4. Projects with app icon backups and neither of those features use v3. Anyone you share a project with receives its backups and hidden layers.
- Version 1.0.3 cannot open v3 or v4 projects. If you roll back, open a backup made before the upgrade.

## [1.0.3](https://github.com/BlankC6874/icon-kiln/compare/v1.0.2...v1.0.3) - 2026-12-15

Build 5 · [Download and release notes](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.3) · [Development log](Docs/DEVELOPMENT_LOG_EN.md#2026-12-15--set-version-103-and-document-how-to-verify-the-upgrade--08094ab) · [Post-release checks](Docs/DEVELOPMENT_LOG_EN.md#2026-12-15--verify-the-103-release-files-and-advance-the-test-archive--ab6ffbf)

### Added

- Press ⇧⌘C to copy the current appearance at 1024 px. In Finder’s Get Info window, select the small icon at the top left and press ⌘V to replace it. Your PNG export size stays the same.
- Drag layers to reorder them. **Replace Artwork…** keeps the composition and color settings. **Reset Position and Scale** centers only the selected layer and restores 100% scale.
- Compare 16, 32, 64, 128 and 256 px icons side by side in **Multiple Sizes**. Changing the preview background or zoom leaves exports untouched.

### Changed

- Folder, Document and Storage Media now preview PNGs at actual pixel size by default. Turn off **Show PNG previews at actual size** in **Settings → Preview** to fit the preview to the window.
- Settings now has four tabs for Language, Import, Preview and Updates.

### Compatibility and migration

- Projects in v1 and v2 need no conversion. Regular tests and distribution builds both target Macs with Apple silicon.

## [1.0.2](https://github.com/BlankC6874/icon-kiln/compare/v1.0.1...v1.0.2) - 2026-12-14

Build 4 · [Download and release notes](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.2) · [Development log](Docs/DEVELOPMENT_LOG_EN.md#2026-12-14--prepare-102-build-4-and-document-upgrades--bd75f39) · [Post-release checks](Docs/DEVELOPMENT_LOG_EN.md#2026-12-14--verify-the-102-release-and-advance-the-test-archive--51fa130)

### Added

- Choose **DMG Installer** under **Document**, or **System Drive** and **Removable Media** under **Storage Media**. New designs center artwork on the drive face.
- Save, discard changes or cancel before opening another project, closing the main window or quitting. Canceling or a failed save keeps your work.
- Select **Help → Choose Artwork to Import** for tips on choosing images for icons.

### Changed

- Newly imported Mac app icons fit the frame and default to **None** for the background. To keep the original margins, turn off automatic fitting in **Settings → Import** and import again.
- App icon PNG, ICNS and iconset exports use system margins. A 1024 px image has an 824 × 824 px icon face. Both layered ZIPs retain the full canvas.
- Templates are grouped into four categories. Scroll horizontally in narrow windows. The preview stays centered when switching templates.
- The main preview includes an image description for VoiceOver. With Increase Contrast enabled, selected templates and layers have outlines.
- The Apple preview distinguishes missing or incompatible tools from rendering failures and timeouts. Both layered ZIPs remain available when previewing fails.

### Fixed

- Irregular Mac app icons now retain more of their transparent and translucent areas on import. If an older layer has a gray backplate, import the app again.
- Tinting a folder no longer thickens its edges and shadow.
- Switching sizes or appearances in quick succession no longer exports a stale preview.
- Batch exports number files that the disk treats as duplicates. Canceling and retrying preserve finished results.

### Compatibility and migration

- Existing projects keep their layout. DMG icons, the new drive alignment, fitted app layers and an explicitly selected **None** background require v2, readable in 1.0.2 and later. Open a pre-upgrade backup if you return to 1.0.1.
- If you previously scaled down a layer to compensate for icon size, check the new margins before exporting again.

## [1.0.1](https://github.com/BlankC6874/icon-kiln/compare/v1.0.0...v1.0.1) - 2026-12-09

Build 3 · [Download and release notes](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.1) · [Development log](Docs/DEVELOPMENT_LOG_EN.md#2026-12-09--prepare-the-101-release-overview-with-real-editor-screenshots-and-downloads--d8b0ce8) · [Post-release checks](Docs/DEVELOPMENT_LOG_EN.md#2026-12-09--collect-new-acceptance-runs-under-102--90735a5)

### Added

- Drop a Mac app onto the canvas to import its icon. Custom Finder icons take priority.
- Compare Default, Dark and Mono appearances for macOS 26 and 27 with a compatible Icon Composer. Export the current Apple render as PNG, ICNS or iconset.
- Search the bilingual offline guide in **Help**. In **Settings**, change languages, check for updates manually or enable **Check for updates at launch**.
- Manage layers, nudge artwork, save projects and export icons from the **File** and **Edit** menus.

### Changed

- Switching export formats keeps the composition. PNG previews use the chosen size. ICNS and iconset previews use their largest image.
- Save a project before clearing the canvas. Check the size and replacement layer before a batch, and get a reminder to save new results before closing the panel or starting another batch.
- Preview five system templates on an empty canvas. New projects default to the system folder template with a choice of badge, tint or cover.
- Icon Kiln’s new app icon layers a kiln arch, a flame and a glazed tile.

### Removed

- The template gallery no longer lists Original or the hand-drawn styles. Existing projects retain their templates and layers.

### Compatibility and migration

- Version 1.0.0 projects open directly. Save your work and back up projects and the old installer before upgrading.

## [1.0.0](https://github.com/BlankC6874/icon-kiln/tree/v1.0.0) - 2026-12-08

Build 2 · [Download and release notes](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.0) · [Development log](Docs/DEVELOPMENT_LOG_EN.md#2026-12-08--prepare-the-first-apple-silicon-distribution--afe7871)

### Added

- The first native Mac release imports PNG, JPEG and static SVG offline. Layer images, text and emoji, adjust position, scale, crop and opacity, and undo or redo edits.
- Save original artwork, layer order and editing settings in a single `.iconkiln` project and reopen it to continue editing.
- Export PNG, ICNS and iconset ZIP, an editable `AppIcon.icon` for Icon Composer, or a layered asset ZIP with the original inputs and settings.
- Process 1 to 32 inputs per batch, save successful results first and retry only failed or canceled items.

### Compatibility and migration

- The distribution build requires a Mac with Apple silicon running macOS 14 or later. The app is ad hoc signed and has not been notarized by Apple.
- To move from the web prototype, reopen the original PNG in the Mac app. Temporary web previews and download links have expired.
