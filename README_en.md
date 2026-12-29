<p align="center"><img src="macos/app-icon.png" width="128" height="128" alt="Icon Kiln app icon"></p>

<h1 align="center">Icon Kiln</h1>

<p align="center"><a href="README.md">简体中文</a> · English · <a href="CHANGELOG_en.md">Changelog</a> · <a href="development-log_en.md">Development log</a></p>

Make Mac icons from a photo, a transparent logo or a layered design. Icon Kiln runs natively on Macs with Apple silicon. Give a Finder folder a photographic cover, or build a layered Xcode app icon that adapts to the system appearance.

**[Download 1.0.6 (build 11) for Apple Silicon](https://github.com/BlankC6874/icon-kiln/releases/download/v1.0.6/icon-kiln-macos-arm64.zip)** · [Release notes, checksums and source](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.6)

![Editing a folder cover with a ceramic bowl photograph in Icon Kiln](docs/images/editor-en.jpg)

## Install, update and roll back

**Upgrading from 1.0.5?** In **Settings → Updates**, click **Check Now** or download the app above. If you tested 1.0.6 build 11, replace that copy manually. The release has the same version and build number.

1. Download the app ZIP and its matching `.sha256` file from the release page. Run the command below in your download folder. Once it prints `OK`, unzip the archive and drag **Icon Kiln.app** to Applications.
2. **The release requires a Mac with Apple silicon (arm64) running macOS 14 or later.** We tested it on a Mac running macOS 27.3. Physical devices running macOS 14 and 26 remain untested. The app is ad hoc signed and has not been notarized by Apple. If macOS blocks the first launch, check the source and checksum before reviewing the exception in Privacy & Security. [Apple’s guide to opening a downloaded app](https://support.apple.com/en-us/102445)
3. Save a copy of your projects and keep your previous app ZIP. Press ⌘Q to quit every running copy of Icon Kiln before replacing the old app. Reopen it and check **Settings → Updates** for version 1.0.6 (build 11). Existing projects open with their original framing. To roll back, reinstall the earlier version and open your pre-upgrade copies.

**Sharing projects with 1.0.5 users.** Version 1.0.5 opens v1 through v4 projects directly. Earlier projects keep their layout and open with all layers unlocked.

- **v6** applies when Adaptive Document is selected or an extension label remains, even with locked layers. Clear the extension in Adaptive Document, then choose Plain Document or return to your previous non-adaptive template. Unlock all layers, check the layout and export format and save a copy.
- **v5** applies when layers are locked and neither v6 feature is in use. Unlock all layers and save a copy without changing templates.

**Earlier project formats.** Hidden layers or trimmed edges require format v4 and Icon Kiln 1.0.4 or later. All layers in older projects start visible. Show all layers, restore original bounds and save a copy to use the following earlier formats. Projects with app icon backups use format v3 and require Icon Kiln 1.0.4 or later. Keep a copy of an older project before importing an app if you need to use 1.0.3. Without backups, DMG Installer, the new drive alignment, fitted app layers and an explicit no-color background use v2 (1.0.2 or later). All other projects keep v1.

```sh
shasum -a 256 -c icon-kiln-macos-arm64.zip.sha256
```

## Edit and save

The four templates are App Icon, Folder, Document and Storage Media. In a narrow window, scroll the template row horizontally to reach the remaining cards. Drag the divider to adjust the pane widths, up to the midpoint when moving left. The preview is centered in the left pane.

**Make your first folder icon.** Drag in a photo and select **Folder**. Under **Canvas**, switch **Style** from **Badge** to **Cover**. The small badge becomes a wide, cropped image across the front of the folder. Select the photo and drag it in **Single Size** to reposition it. Choose **Tinted** and use **Folder Color** to recolor the folder behind the badge.

**Make a document or DMG icon.** Select **Document**. Under **Canvas**, set **Style** to **Plain Document** or **DMG Installer**. The latter places the image on the small drive shown on a Finder `.dmg` file icon. Existing DMG projects open with this style selected.

**Make a drive icon.** Select **Storage Media**, then choose **System Drive** or **Removable Media** under **Style**. Artwork is centered on the drive face above the thick bottom edge. The canvas remembers your choices for Document and Storage Media separately. Existing drive projects retain their saved composition.

| What you want | How to make it |
| --- | --- |
| A transparent PNG | Choose a template, arrange the layers, then select PNG and 64, 128, 256, 512 or 1024 px. The preview and saved image use the selected size. |
| A multi-size Finder icon | Choose ICNS for one file, or iconset ZIP for ten PNGs with standard filenames. Both formats contain ten images ranging from 16 to 1024 px. The canvas shows the largest image. |
| A layered icon for Xcode | Choose App Icon, add images from the back layer to the front and export App Icon ZIP. Unzip it to open `AppIcon.icon` in Icon Composer or add it to Xcode. |
| A matching set of icons | Arrange a photo with a name or emoji and open Batch Export. Inputs replace the lowest visible, unlocked image layer by default. You can pick another eligible layer. If no image is visible, inputs become new bottom layers. Other layers and framing stay in place. |

### Editing and previewing

**Paste an image (1.0.5).** Copy an image or capture a screenshot to the clipboard. Leave any text field and press ⌘V. The editor adds and selects a **Pasted Image** layer, preserving transparency. Undo removes it and saving a project keeps it. PNG, JPEG, static SVG and TIFF image data are supported. TIFF is converted to PNG. The input and layer limits below still apply. The app reads the clipboard only on Paste and never opens paths from it. Text, rename and percentage fields keep standard paste behavior.

**Manage layers.** Click the eye beside a layer to hide or show it. Hidden layers stay in the project and count toward its limits. Previews, copying, batch jobs and exports skip them, including the original assets in layered ZIPs. Show at least one layer to preview and export the canvas. Press ⌘D to create an independently editable copy directly above the selection with the same visibility and settings. Double-click a name or press ⇧⌘R to rename the layer without changing its text. These commands are also available under **Edit**.

**Lock a layer (1.0.6).** Click its padlock or select it and press ⌘L. Repeat to unlock. A locked layer cannot be edited, hidden, renamed, replaced or deleted. Other layers cannot move across it. Press ⌘D to make an unlocked copy. Templates and edge padding still affect the entire canvas. Locks support undo and are saved in the project. They leave previews and exports unchanged.

**Reorder layers.** The top layer appears in front. Drag a layer onto another row to move it to that row’s original position. You can also use **Move Up** and **Move Down**. Press ⌘Z to undo a drag in one step.

**Trim transparent edges.** Select a PNG or static SVG and click **Trim Transparent Edges**. The visible area fits the frame, retaining translucent edges and interior holes. Fully transparent images and images without empty margins stay unchanged. Click **Restore Original Bounds** or press ⌘Z to restore the margins. Replacing a trimmed layer or using it for batch export measures each new input. JPEGs and Mac apps skip this step. App icons keep their own import fitting preference. Older snapshots saved as plain PNGs with no app metadata are treated as images.

**Replace artwork.** Select an image layer, click **Replace Artwork…** and choose an image or Mac app. The layer takes the new filename and keeps its order, scale, position, opacity, crop and tint settings. Check the framing if the aspect ratio changes. Press ⌘Z to restore the previous artwork.

**Reuse a layout (1.0.6).** Next to **Canvas**, choose **Presets → Save Preset…** and enter a name. In another project, arrange the same number of image and text layers in the same order, including hidden layers. Click the name under **Presets** to apply the template, background, padding, export options and layer transforms, cropping and colors. Press ⌘Z to undo in one step. If the layers do not match, the message shows the required order and your project stays unchanged. A preset saved without layers applies only canvas and export settings to any project. Presets stay on this Mac. Images, text, layer names and app icon backups stay in the project. To remove a preset, choose **Delete Preset…**, select the name and confirm. If the preset would change a locked layer, unlock it first. No part of the preset is applied until the conflict is resolved. App Icon presets keep the displayed background choice (None or Color) even when the artwork changes.

**Enter percentages (1.0.5).** Click a value above its slider and type a whole number. Scale accepts 10%–400%, each position −100%–100%, opacity 0%–100% and global edge padding 0%–40%. ↑ and ↓ step by one percentage point. Press Return or move focus to commit, or Esc to cancel. Invalid or out-of-range entries revert. Double-click a value to reset it alone. Press ⌘Z once to undo the entire edit.

**Center a layer (1.0.5).** Choose **Center Horizontally**, **Center Vertically** or **Center Both Axes** in the inspector or Edit menu to retain the scale. Drag near the center of the template’s artwork frame to snap on either axis. Hold Option to drag freely. Guides disappear on release. Use ⌥⌘← or ⌥⌘→ to nudge horizontally.

**Reset a layer.** Select an image or text layer and click **Reset Position and Scale** to center it at 100% scale. The crop, tint, opacity, edge padding and other layers stay the same. Press ⌘Z to restore both the previous position and scale.

**Preview PNGs at actual size.** In **Single Size**, PNG previews for Folder, Document and Storage Media default to one image pixel per screen pixel. Resizing the window or moving the divider keeps the selected size. Scroll horizontally or vertically to view a large icon. Dragging still moves the selected layer. Turn off **Show PNG previews at actual size** in **Settings → Preview** to fit the preview to the window. Icon Kiln applies the change immediately and remembers it. App Icon, Multiple Sizes, other formats and exported files are unaffected.

**Inspect small icons.** After importing artwork, choose **Multiple Sizes** under **Preview Mode** above the canvas to compare the 16, 32, 64, 128 and 256 px static images. Adaptive Document shows all ten icon images or the five available PNG sizes, depending on the selected format. Both preview modes use a checkerboard to show transparent areas in every template. At 1× each image pixel maps to one display pixel. Zoom to 2× or 4× to inspect edges. Choose **Single Size** to drag layers on the canvas. The view and zoom affect only the preview and are never saved in the project.

### Export an Adaptive Document icon (1.0.6)

Import artwork or a Mac app. Choose **Document → Style → Adaptive Document**. Leave **Extension** blank or enter up to 12 characters. For example, `.pdf` displays as `PDF`. The style defaults to ICNS if you haven't selected a format. Choose **Multiple Sizes** to inspect each image.

- **Keep both layouts.** ICNS packs ten images into one file. Unzip an iconset ZIP to access the same ten PNGs. At 16 and 32 points the artwork grows under the fold and the label disappears. The 128, 256 and 512 point images leave room for the label. Each size has 1× and 2× versions. The receiving app chooses which to use and may scale one image to all sizes.
- **Change one file.** PNG exports only the selected pixel size. **Copy Icon** copies one 1024 px image. [Pasting in Finder](https://support.apple.com/guide/mac-help/mchlp2313/mac) affects only the selected item. Text may remain visible or look blurry when scaled down. A standalone 64 px PNG uses the large layout. A 32 pt ICNS image at 2× has the same pixel count but uses the small layout.
- **Compare with native document icons.** [macOS can combine an app icon with a filename extension](https://developer.apple.com/design/human-interface-guidelines/icons#Document-icons), as it does for Icon Kiln’s own `.iconkiln` projects. A manual export fixes the artwork and label in place. It doesn’t register a file type, change the default app or replace icons for every file of that type. Renaming a file, replacing the app icon or changing system appearance won't redraw the design. Save the project, edit it and export again to replace an old icon.

The editor, save panel and batch window explain the selected format's limitations. Click **How does this differ from macOS?** below **Extension** to open the offline guide.

### Saving projects and using icons

**Open Recent (1.0.6).** Choose a project from **File → Open Recent**. Icon Kiln keeps the paths of the last ten `.iconkiln` files you successfully opened or saved on this Mac, including across restarts. Projects with the same name show their folders. If a file is missing, Icon Kiln removes its entry and keeps the current canvas. Use ⌘O to reopen it from its new location. **Clear Menu** clears only the list and leaves the files and canvas intact.

**Open a project from Finder (1.0.6).** Launch the packaged Icon Kiln.app once, then double-click an `.iconkiln` file. macOS displays the Icon Kiln app icon on a folded page. At larger Finder icon sizes, the app icon takes up less of the page and `ICONKILN` appears below it. The editor shows your saved layers and settings. Open one project at a time. If Finder uses another app, select the file, press ⌘I, choose this build of Icon Kiln under **Open with**, then click **Change All…**. With the 1.0.5 release, use ⌘O in the app or drag the project onto the canvas.

**⌘S exports the finished icon. ⇧⌘S saves the editable project.** A project stores the original artwork, layer order and settings. Use ⌘O to open artwork or a saved project, ⌘Z to undo and ⇧⌘Z to redo up to 12 edits. Icon Kiln offers to save your changes before clearing the canvas, opening another project, closing the window or quitting. Cancelling or a failed save keeps your work. Each project starts with its own undo history. Save any completed batch icons and close the batch sheet before quitting.

**The save panel suggests a name.** It uses the last project you successfully opened or saved. For new work it uses the lowest visible image layer’s name without a common artwork extension. For `Logo.iconkiln`, the suggestions are `Logo-256.png` at 256 px, `Logo.icns`, `Logo-iconset.zip`, `Logo-app-icon.zip` and `Logo-layers.zip`. The batch archive defaults to `Logo-batch.zip`. The files inside still use their input names. You can change the name and location before saving. After exporting an icon or saving a batch ZIP, click **Show in Finder** at the bottom to select the file.

**Use an icon in Finder.** Click **Copy Icon** (⇧⌘C) to copy a 1024 px image of the current appearance without changing the PNG export size. For App Icon, wait for the Apple render. If you already have a PNG, open it in Preview, press ⌘A and then ⌘C. Select the destination file, folder or app in Finder, press ⌘I, click the small icon at the top left of Get Info and press ⌘V.

**Restore an app icon (1.0.4).** Choose **File → Restore App Icon**. Select a writable `.app`, verify the full path in the confirmation dialog and click **Restore**. This changes the app’s Finder icon. Canvas Undo cannot reverse it.

- **Restore Default App Icon…** removes the custom Finder icon and reveals the current version’s built-in icon. No project is required.
- **Restore Imported Icon…** uses the complete 1024 × 1024 PNG captured on first import, including any custom icon at that time. This sets a static Finder icon without layered or adaptive appearances. If there are several backups, choose one first. The bundle ID must match. When neither app has one, the filename must match.

On macOS 27.3, a test copy with a custom Finder icon passed ordinary signature verification but failed `codesign --verify --strict --deep` because of Finder metadata. Restoring the default icon cleared the failure. Try a writable copy first and restore the default before distribution.

To keep the backup, add an app as a layer or use **Replace Artwork…**, then press ⇧⌘S and retain the `.iconkiln` file. The first snapshot survives edits, replacement, reimport and deletion of the last layer. Saving is available even with only backups left. Projects can store up to 16 backups totaling 32 MiB, separate from the layer quota. Anyone you share the project with receives the backups, including icons from removed layers. Batch inputs do not create backups. Older projects have none. Importing the app again captures its current icon.

### Batch export

Press ⇧⌘B to check the template, output size and replacement layer before selecting inputs. Use **Layer to Replace** to choose a visible, unlocked image. If all visible images are locked, close the batch panel and unlock one first. Numbers count from the top of the layer list, including hidden layers and text, so you can distinguish duplicate names. After processing finishes or is cancelled, use **Next Batch** to set the target for new inputs. This control is unavailable while saving. Current results and retries keep their original target. A single eligible layer is shown by name. Choose 1–32 items. Icon Kiln works through the queue and appends `-2`, `-3` and so on to duplicate names. Names the disk considers identical also get separate files. Cancelling keeps completed icons. Save them, repair failed inputs and retry in the same window. Retries use the app icon fitting preference from the start of the batch. If there are completed icons still to save when you close the panel or start another batch, you can save the ZIP before continuing. Combined output is limited to 256 MiB.

Before saving, click a completed thumbnail to enlarge it. Press ← or → to browse adjacent completed icons (1.0.5). Press Esc or ⌘W to return to the list. The heading shows the output filename after resolving duplicates. PNG shows the exported image. ICNS and iconset show their 1024 px member. Both layered ZIP formats use a 1024 px **Approximate Preview** without Apple materials. No extra preview files enter the archive. You can still save completed files if a preview fails.

### Layered app icons

**Start with an existing app.** Drag a Mac app (`.app`) onto the canvas and select **App Icon**. The icon fits the frame proportionally and **Background** defaults to **None**. Choose **Color** under **Canvas** to set a custom background. Apple may still render a system backplate in transparent areas. To keep the original margins, turn off **Automatically fit app icons** under **Settings → Import** and drag the app onto a fresh canvas. The option is on by default. Saved projects keep their composition.

**Icon Kiln 1.0.4** first tries Icon Composer in the selected Xcode, then the standard Xcode installation, then the standalone app in Applications. A compatible Xcode installation is sufficient.

Select **App Icon** and add a layer. When **Apple render**, the tool version and the style appear below the preview, you can copy the icon or export a static file. If the preview is unavailable, install or update Xcode or standalone Icon Composer and click **Retry**. Under **Canvas** in the inspector, use **Style** to choose macOS 26 or 27, then use **Icon Appearance** to switch between Default, Dark and Mono. If translucent artwork looks faint in Mono, increase the foreground layer’s opacity and check the silhouette in a 64 px PNG. PNG, ICNS and iconset capture the current appearance with a transparent outer margin that matches Mac system apps. A 1024 px file has an 824 × 824 px icon face with 100 px on each side. Edge Padding adjusts the artwork inside the icon. App Icon ZIP preserves a single editable design for all appearances. Layer Assets ZIP contains artwork on a 1024 × 1024 canvas, the original inputs and a `layers.json` manifest. Both layered ZIP formats can also be exported when the Apple preview is unavailable.

### Inputs, language and help

- Import PNG, JPEG, static SVG or a Mac app (`.app`). Raster images may be up to 8 MiB and 16 million pixels. Static SVGs may be up to 1 MiB and support basic shapes, paths, groups, transforms and solid fills. Dragging in an app adds a 1024 × 1024 PNG layer. Custom Finder icons take priority. Icon Kiln can read circular and other irregularly shaped artwork from an app’s asset catalog or standalone icon file to preserve transparency. If a saved layer already contains a gray background, import the app again and check the new layer before removing the old one. A project can hold 16 layers and 32 MiB of original artwork.
- Edge Padding applies to all layers. Scale, position and opacity apply to the selected layer. **Fill and Crop** fills a frame of different proportions. Folder covers crop automatically. **Remove Top-Left Color Everywhere** makes every fully opaque pixel of the sampled color transparent, including matches inside the artwork. The top-left pixel must be fully opaque.
- Open **Help → Choose Artwork to Import** to compare how a white background and transparent margins affect the same camera logo. Search the Help menu or guide window for “transparent PNG”, “cover” or “ICNS”. All eight topics and their examples work offline.
- Open **Icon Kiln → Settings…** (⌘,). You can switch between five tabs in 1.0.5, **Language**, **Appearance**, **Import**, **Preview** and **Updates**. In Language, choose English, Simplified Chinese or the system default. Save and restart to continue a project in another language. Updates offers manual release checks by default and an option to check at launch.
- **Window appearance (1.0.5).** In **Settings → Appearance**, select the **macOS Native** or **Icon Kiln** thumbnail. Separately choose **System Default**, **Light** or **Dark**. The default is the native theme with System Default. Windows change immediately and remember both choices. Icon Appearance, projects, undo history, copies and exports are unaffected.
- **Check for a newer build of the same version (1.0.5).** Click **Check Now** in **Updates**. Icon Kiln first compares the version number of the latest GitHub release. If the versions match, it reads `macos/Info.plist` from that release tag and compares build numbers numerically. If a higher build is available, both **Updates** and the editor footer show its version and build number. Click **View Release** or the footer link to download it yourself. If the build information cannot be verified, try again later.

## Build from source

The 1.0.6 release is **build 11**. Check the running version in **Settings… → Updates**.

Run the following commands from the repository root on a Mac with Apple silicon, Xcode and the macOS SDK. A build using the macOS 27 SDK or newer compiles layered artwork from the [kiln’s Icon Composer project](macos/AppIcon.icon). Every build includes a multi-size ICNS of the same design. Node.js 22.18+ is used for independent verification and documentation checks.

```sh
swift test
bash Scripts/PackageMacOS.sh
open "dist/macos/Icon Kiln.app"
```

**Check the Finder project icon.** In a logged-in Mac session, confirm that double-clicking an `.iconkiln` file opens `dist/macos/Icon Kiln.app`. Use the default full-color icon appearance and a fresh output directory for each run.

```sh
swift Scripts/CheckProjectIcon.swift "$(node Scripts/NewTestRun.mjs project-icon)/frames"
```

The [check](Scripts/CheckProjectIcon.swift) reads the [sample project](Tests/fixtures/alpha-bands-v1.iconkiln) at 18 point sizes in both 1× and 2×. It checks for the kiln badge’s colors and compares both scales at 16, 32, 128, 256 and 512 pt with Quick Look. Intermediate sizes can use different layouts. After an upgrade the first draw may still show older artwork, so the check retries for up to three seconds. Compare the `first-`, `workspace-` and `reference-` PNGs. The script leaves default handlers and system caches intact.

To start the editor directly from SwiftPM, specify `swift run IconKiln`. The other executable target, `CheckIconComposer`, is for local verification only.

**Check both logs.** For changes that affect users or source builds, update **Unreleased** in both [changelogs](CHANGELOG_en.md). Add each implementation and its verification to both [development logs](development-log_en.md). Documentation and routine CI work need only a development entry. With full Git history and tags, run `npm ci`, `npm test` and `node Scripts/CheckChangelog.mjs --local` to check the rules and all four files.

**Open a PR.** After committing the logs, link every new development entry in both languages in the description. Prefer the full SHA of a commit containing the entries. Refresh `origin/main` and run `node Scripts/CheckChangelog.mjs --draft pr.md` against your proposed description before opening the PR.

**Update a PR.** Sign in to GitHub CLI. Keep existing links and add the new ones. Run `node Scripts/CheckChangelog.mjs --pr 42 --draft pr.md`, then edit the description on GitHub. Run `node Scripts/CheckChangelog.mjs --pr 42 && git push` to push only when the live description passes for both the remote PR head and local HEAD. Substitute your PR number and description file. See the [changelog checklist](AGENTS.md#changelog-条目验收).

<details>
<summary>Verify classic and layered exports, batch output and legacy projects</summary>

Run `npm ci` and `npm test`, then follow these steps in the unpacked app.

**Verify classic formats.** Run `node Scripts/NewTestRun.mjs classic` and save the results in the directory it prints. Local runs are grouped by target release, for example `test-results/test-results-1.0.7/`. Open the [full-bleed photo](Experiments/AppleIcon/Samples/photo.png) and export the system document template at 256 px as `original.png`. Switch to the folder template, add a text layer, undo, redo, and export `edited.png`. Save the project, clear the canvas, and reopen the project. Export `restored.png`, `edited.icns`, and `edited.zip`. Run the check below to confirm the edit changes the image, project restoration preserves every pixel, and all ten representations agree across formats.

```sh
node Scripts/CheckClassicExports.mjs "/path/to/output-directory"
```

**Transparency and legacy projects.** Open the [archived transparent bands project](Tests/fixtures/alpha-bands-v1.iconkiln) in the packaged app and export at 128 px. Run `node Scripts/CheckNativePNG.mjs "/path/to/exports/alpha-128.png"` to verify 128 × 128 pixels and alpha samples of 0, 0, 128 and 255.

### M1 layered icon experiments

Import the [back](Experiments/AppleIcon/Samples/back.svg) and [front](Experiments/AppleIcon/Samples/front.svg) artwork in that order. Select the **App Icon** template, then choose **App Icon ZIP**. Under **Canvas** in the inspector, use **Style** to choose macOS 26 or 27 and **Icon Appearance** directly below it to compare Default, Dark and Mono. Choose **Color** under **Background** and click the swatch to set the color. Use **Edge Padding (All Layers)** to adjust the margin on all sides. Enable **Tint This Layer** on the front layer, and save as `app-icon.zip`. Switch to **Layer Assets ZIP** and save as `icon-layers.zip`. With **Background** set to **None**, both layered ZIPs omit the custom background. Apple may still show a system backplate in transparent areas and derives Dark and Mono from the same design.

Unzip the first archive and open `AppIcon.icon` in Icon Composer. Its single group lists layers front to back. For trimmed layers, `trimmedBounds` in `layers.json` uses a top-left origin with oriented source pixels for PNG and a 2048 px long edge for SVG. Untransformed 1024-square SVGs stay vector. Text, other sizes, and layers with changes to geometry or opacity are rendered into individual transparent 1024 px PNGs. Layer tints and background color remain editable Composer properties. The second archive contains the corresponding assets, original inputs, and a `layers.json` manifest with the order and transforms.

Before verifying app icons, run `swift run --quiet CheckIconComposer` at the repository root. It renders a 1024 px sample with the editor’s code and reports the tool path and version. Both layered verification scripts run this check automatically. To compare a specific installation, set `ICTOOL` for the check to the full path to `Contents/Executables/ictool` inside Icon Composer. A failed override stops the check. The app ignores this variable.

Run `bash Scripts/CheckLayeredExports.sh "/path/to/exports"` at the repository root to check both sample archives, six renders, and an Xcode build. Open the icon in the generated project, change the front layer’s fill from Solid to Automatic, save, reopen, and repeat the [sample build](Experiments/AppleIcon/README.md#原生编辑与编译). See the [compatibility matrix](Experiments/AppleIcon/README.md#观察矩阵) for renderer generations and actual OS coverage.

**Check partial failure and retry.** Select 256 px PNG and the folder template. Copy the transparent bands fixture to `logo.png`, the front SVG to `logo.svg`, and create a plain text file named `repair.png`. Process all three and save the successes as `partial.zip`. Replace the broken file with the bands fixture, retry and save `complete.zip`. Run `node Scripts/CheckBatchExports.mjs "/path/to/exports"` to verify filenames, dimensions and pixel stability across retry.

### Moving from the web prototype

Open your original PNG in the Mac app to continue working. Temporary previews, download links and session credentials from the web prototype have expired.

</details>

## Repository structure

<details>
<summary>Browse the full file tree</summary>

These paths ship with the source. Local packages are written to `dist/macos/` and verification runs to `test-results/`. From the repository root, run `npm ci` and `npm run check:readme` to repeat the CI check for both trees.

```text
icon-kiln/                                  # Icon Kiln repository root
├── .github/                                # GitHub automation configuration
│   └── workflows/                          # CI jobs for pull requests and main
│       ├── changelog.yml                   # Checks bilingual release notes, development history and PR links
│       ├── macos.yml                       # Runs tests and verifies app packages on Apple silicon with macOS 15 and 26
│       └── readme-tree.yml                 # Checks paths, descriptions and alignment in both README trees
├── docs/                                   # Assets used in the user guides
│   └── images/                             # Editor screenshots for the release overview
│       ├── editor-en.jpg                   # Folder cover example in the English editor
│       └── editor-zh.jpg                   # Folder cover example in the Chinese editor
├── Experiments/                            # Reproducible engineering experiments
│   └── AppleIcon/                          # Layered icon generation, rendering and compilation with Apple tools
│       ├── IconProbe/                      # Source of the sample app that uses the experiment icon
│       │   └── IconProbe.swift             # Sample app entry point and launch confirmation window
│       ├── IconProbe.xcodeproj/            # Xcode project for compiling the sample app and its icon
│       │   └── project.pbxproj             # Sample target, resource compilation and build settings
│       ├── Reference/                      # Icon Composer baseline and reference renders
│       │   ├── ComposerBaseline.icon/      # Two-layer baseline icon authored in Icon Composer
│       │   │   ├── Assets/                 # Vector layers referenced by the baseline icon
│       │   │   │   ├── back.svg            # Teal rounded rectangle behind the baseline foreground
│       │   │   │   └── front.svg           # Orange circle at the front of the baseline icon
│       │   │   └── icon.json               # Baseline background, layer order, material and platform settings
│       │   ├── layered.png                 # Layered SVG appearances across two renderer generations
│       │   ├── logo.png                    # Transparent logo appearances across two renderer generations
│       │   └── photo.png                   # Full-bleed photo appearances across two renderer generations
│       ├── Samples/                        # Original inputs for sample generation and export checks
│       │   ├── back.svg                    # Teal rectangle used as the rear layer in the overlap test
│       │   ├── front.svg                   # Orange circle used as the front layer in the overlap test
│       │   ├── logo.png                    # Transparent logo fixture for alpha and layered rendering checks
│       │   └── photo.png                   # Full-bleed bowl photograph for crop and composition checks
│       ├── CheckRenders.mjs                # Decodes 18 renders to check alpha, layer order and generation differences
│       ├── Generate.ts                     # Builds three icon archives and sample projects from the baseline and inputs
│       ├── README.md                       # Experiment instructions, verified fields and compatibility matrix
│       └── Verify.sh                       # Renders appearances with ictool, builds samples and runs pixel checks
├── macos/                                  # Resources for assembling the native app bundle
│   ├── AppIcon.icon/                       # Editable Icon Composer project for the shipping app icon
│   │   ├── Assets/                         # Original vector layers for the kiln icon
│   │   │   ├── ember.svg                   # Firelight inside the kiln
│   │   │   ├── kiln.svg                    # Arched ceramic kiln body
│   │   │   └── tile.svg                    # Glazed square tile
│   │   └── icon.json                       # Background, layer order and glass material settings
│   ├── app-icon.png                        # Apple-rendered app artwork for the README and classic icon
│   └── Info.plist                          # Bundle identity, version, minimum OS and Finder project association
├── Scripts/                                # Packaging, independent verification and changelog tools
│   ├── CheckIconComposer/                  # Local verification of the app icon toolchain
│   │   └── CheckIconComposer.swift         # Renders a sample with the editor code and reports the tool path and version
│   ├── Changelog.mjs                       # Parses Markdown and checks both pairs of logs and their links
│   ├── CheckBatchExports.mjs               # Compares archive names and output pixels before and after batch retry
│   ├── CheckChangelog.mjs                  # Checks Git history, builds and PR links locally and in CI
│   ├── CheckChangelog.test.mjs             # Tests migration, version ordering, bilingual entries and PR links
│   ├── CheckClassicExports.mjs             # Checks restored PNG pixels and ten ICNS and iconset representations
│   ├── CheckLayeredExports.sh              # Verifies layered archives, Apple renders and the compiled sample
│   ├── CheckMacOSPackage.sh                # Checks ZIP checksum, signature, architecture, file association, icons and resources
│   ├── CheckNativePNG.mjs                  # Decodes the 128 px transparency fixture and samples alpha
│   ├── CheckProjectIcon.swift              # Checks initial and refreshed project icons against Quick Look
│   ├── CheckReadmeTree.mjs                 # Checks both trees against Git paths and validates descriptions and alignment
│   ├── CheckReadmeTree.test.mjs            # Exercises missing paths, bad nesting, empty descriptions and column errors
│   ├── NewTestRun.mjs                      # Creates a fresh run directory under the target release version
│   └── PackageMacOS.sh                     # Builds and ad hoc signs the app, then writes its ZIP and checksum
├── Sources/                                # Native app and shared image-processing sources
│   ├── IconKiln/                           # macOS editor interface and session state
│   │   ├── AppIconRestoration.swift        # Verifies the destination app and restores its default icon or a project snapshot
│   │   ├── AppSettings.swift               # Language, import and preview preferences and release checks
│   │   ├── BatchSession.swift              # Manages the batch queue, preview loading, cancellation, retries and saving
│   │   ├── BatchView.swift                 # Batch inputs, status, thumbnails, enlarged previews and save controls
│   │   ├── CompositionPresets.swift        # Manages local composition presets and their inspector menu
│   │   ├── EditorSession.swift             # Coordinates imports, layer edits, previews, undo and saving
│   │   ├── ExportNames.swift               # Suggest names for projects, individual exports and batch archives
│   │   ├── FolderLayoutExamples.swift      # Compares folder layouts, logo backgrounds and margins on the native folder icon
│   │   ├── HelpGuide.swift                 # Provides the Help menu, topic navigation and offline search window
│   │   ├── HelpMenuSearch.swift            # Connects the guide’s topics and steps to the macOS Help menu search
│   │   ├── HelpTopic.swift                 # Organizes bilingual steps and expected results by task
│   │   ├── IconKilnApp.swift               # App entry point, Finder open requests, menus, editor canvas and inspector
│   │   ├── LayerDrag.swift                 # Layer reordering, centering, canvas snapping and guides
│   │   ├── MultiSizePreview.swift          # Previews static icon sizes on a checkerboard with adjustable zoom
│   │   ├── PercentageField.swift           # Percentage entry, keyboard steps and individual reset
│   │   ├── RecentProjects.swift            # Stores recent project paths and distinguishes matching names
│   │   ├── TemplateBrowser.swift           # Displays selectable live artwork thumbnails
│   │   └── WindowAppearance.swift          # Window themes, light and dark modes and settings previews
│   └── IconKilnCore/                       # Project, rendering and export code shared by the app and tests
│       ├── Resources/                      # Localized text shipped with the app
│       │   ├── en.lproj/                   # English resources
│       │   │   └── Localizable.strings     # English interface and status messages
│       │   └── zh-Hans.lproj/              # Simplified Chinese resources
│       │       └── Localizable.strings     # Simplified Chinese interface and status messages
│       ├── AppIconBackup.swift             # Preserves first-import icons and metadata and checks dimensions and hashes
│       ├── AdaptiveDocument.swift          # Draws the paper, fold, artwork frame and label by point size
│       ├── AppleIconPreview.swift          # Finds a working Icon Composer and renders the current layered artwork
│       ├── Artwork.swift                   # Decodes artwork, removes a solid background and composites layers
│       ├── BatchExport.swift               # Plans filenames, substitutes batch inputs, generates previews and archives results
│       ├── ClassicExport.swift             # Writes PNG, ICNS and standard iconset archives
│       ├── ExportFormat.swift              # Defines export formats and routes projects to the matching writer
│       ├── IconProject.swift               # Defines canvas, layer and preset settings and validates, saves and restores projects
│       ├── LayeredExport.swift             # Writes Icon Composer packages and layered asset archives
│       ├── Localization.swift              # Loads translations from the app or SwiftPM resources
│       ├── PNGIcon.swift                   # Validates PNG input and renders icons at supported sizes
│       ├── StaticSVG.swift                 # Parses static SVGs and restricts elements, attributes and external references
│       ├── SystemIcon.swift                # Groups template styles and loads their Finder artwork
│       └── TemplateArtwork.swift           # Composites system icons and restores legacy template artwork
├── Tests/                                  # Native regression tests and their fixtures
│   ├── fixtures/                           # Fixed inputs for reproducible tests
│   │   ├── alpha-bands-v1.iconkiln         # Archived project for original-template compatibility
│   │   └── alpha-bands.png                 # PNG bands with transparent, translucent and opaque regions
│   ├── IconKilnCoreTests/                  # XCTest suite for the shared image module
│   │   ├── AdaptiveDocumentTests.swift     # Checks fold masking, transparency and label layout
│   │   ├── AdaptiveExportTests.swift       # Decodes both multi-size formats and compares all ten images
│   │   ├── BatchExportTests.swift          # Tests batch previews, naming collisions, limits and partial retry
│   │   ├── IconProjectTests.swift          # Tests project round trips, imports, edits and small icon output
│   │   ├── LayeredExportTests.swift        # Checks layered archives and recovery from Apple rendering errors
│   │   └── PNGIconTests.swift              # Tests transparency across sizes and rejects invalid or oversized inputs
│   └── IconKilnTests/                      # Regression tests for editor sessions and saving
│       ├── AppIconRestorationTests.swift   # Checks icon restoration, app identity and target changes on temporary apps
│       ├── AppSettingsTests.swift          # Checks launch preferences, offline retry and release detection
│       ├── BatchSessionTests.swift         # Checks batch summaries, partial success, retry and ZIP save state
│       ├── CompositionPresetsTests.swift   # Checks preset persistence, layer matching, artwork retention and undo
│       └── EditorSessionTests.swift        # Checks save protection, undo history and preview freshness
├── .gitignore                              # Excludes local dependencies, builds and verification output
├── AGENTS.md                               # Contributor rules, milestones and acceptance criteria
├── CHANGELOG.md                            # Release highlights and upgrade notes in Chinese
├── CHANGELOG_en.md                         # Release highlights and upgrade notes in English
├── DESIGN.md                               # Layout, interaction and accessibility guidelines for the editor
├── development-log.md                      # Implementation, verification and past PRs in Chinese
├── development-log_en.md                   # Implementation, verification and past PRs in English
├── LICENSE                                 # Full GPL-3.0-only license text
├── NOTICE.md                               # Artwork provenance and third-party dependency credits
├── package-lock.json                       # Pins dependency versions for the Node verification tools
├── package.json                            # Declares Node tool dependencies, the runtime requirement and npm test command
├── Package.swift                           # SwiftPM modules, executables, tests and deployment target
├── README.md                               # Installation, editing, export and build guide in Chinese
└── README_en.md                            # Installation, editing, export and build guide in English
```

</details>

## Credits

- We used [chinese-skill](https://github.com/Zakk-Lab/Chinese-skill) to review Simplified Chinese in the editor, Settings and the Help menu. Its guidelines helped us keep control names consistent and explain how to recover from errors.
- [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) guided the structure of our [changelog](CHANGELOG_en.md). We group additions, changes and fixes by release so users can review them before updating.

## License and source

Distributed under [GPL-3.0-only](LICENSE). Each release includes corresponding source and build scripts from the same tag. See [NOTICE.md](NOTICE.md) for artwork and dependency credits. On Apple silicon, the build commands produce the arm64 app, ZIP and checksum. Run `bash Scripts/CheckMacOSPackage.sh dist/macos` to verify the archived signature, architecture, version, icon and license files.
