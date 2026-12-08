# Icon Kiln

[简体中文](README.md) · English · [Changelog](CHANGELOG_en.md)

Icon Kiln is an offline macOS icon editor. Edit layers, save portable projects, and export PNG, ICNS, iconsets or editable Icon Composer packages individually or in batches.

## Install, update and roll back

Download `icon-kiln-macos-arm64.zip` and its matching `icon-kiln-macos-arm64.zip.sha256` from the same [GitHub Release](https://github.com/BlankC6874/icon-kiln/releases). In the download directory, run the following command and look for `OK`. Unzip the archive and drag **Icon Kiln.app** to Applications.

```sh
shasum -a 256 -c icon-kiln-macos-arm64.zip.sha256
```

**The binary is ad hoc signed and has not been notarized by Apple.** macOS may block the first launch. After checking the source and checksum, follow [Apple’s guide to opening downloaded apps](https://support.apple.com/en-us/102445) to review the per-app exception in System Settings → Privacy & Security. Managed Macs may restrict this option.

The first binary targets Apple Silicon (arm64), with a macOS 14 minimum deployment target. Tested on macOS 27.2.1. Actual macOS 26, minimum-version and Intel systems remain untested. Before updating, save your `.iconkiln` projects and keep the previous ZIP. Quit before replacing the app. To roll back, quit, replace the bundle with the verified earlier build and open your backed-up project. Version 1.0.0 opens M2 version 1 projects directly.

## Edit and save

1. Click **打开…** (⌘O) or drop files onto the preview. Each image becomes a layer and retains its original artwork. PNGs and JPEGs may be up to 8 MiB and 16 million pixels each. Static SVGs have a 1 MiB limit and support basic shapes, paths, groups, transforms, and solid colors. Convert SVGs that use scripts, external resources, or unsupported features to PNG first.
2. Choose a template in the inspector: original, tile, folder, or document. Set the background and padding. Select a layer to drag it on the canvas or adjust position, scale, and opacity with the sliders. **填满并裁切** fills the frame and crops the overflow. **移除左上角纯色** removes opaque pixels matching the fully opaque top-left pixel. Use **添加文字…** to add text or emoji. The top row in the layer list is the frontmost layer.
3. Undo with ⌘Z and redo with ⇧⌘Z. The editor keeps up to 12 undo steps. Save a project with ⇧⌘S and reopen it with ⌘O or drag it onto the preview. The version 1 `.iconkiln` file stores original assets, layer order, composition settings, and PNG size. A project holds up to 16 layers and 32 MiB of source images. **清除画布** clears the canvas and its undo history. Save the project first if you want to resume later.
4. Choose a format and click **导出…** (⌘S). PNG saves the current preview at 64, 128, 256, 512, or 1024 pixels. ICNS and iconset ZIP both include 1× and 2× representations for 16, 32, 128, 256, and 512 points. The ZIP contains the standard filenames in `Icon.iconset/`.

To apply an icon manually in Finder, open the exported PNG in Preview, select and copy the image, then select the target file or folder in Finder. Press ⌘I, select the small icon at the top left of the Get Info window, and paste.

## Build from source

On a Mac with Xcode or a Swift 5.9+ macOS toolchain, run these commands from the repository root.

```sh
swift test
bash scripts/package-macos.sh
open "dist/macos/Icon Kiln.app"
```

The script builds the app for the host architecture, verifies its signature, and creates a ZIP. For independent checks, install Node.js 22.18 or later, run `npm ci` and `npm test`, then launch the app from the extracted ZIP.

**Verify classic formats.** Run `node scripts/new-test-run.mjs classic` and save the results in the directory it prints. Local runs are grouped by target release, for example `test-results/test-results-1.0.1/`. Open the [full-bleed photo](experiments/apple-icon/samples/photo.png) and export the original template at 256 px as `original.png`. Switch to the folder template, add a text layer, undo, redo, and export `edited.png`. Save the project, clear the canvas, and reopen the project. Export `restored.png`, `edited.icns`, and `edited.zip`. Run the check below to confirm the edit changes the image, project restoration preserves every pixel, and all ten representations agree across formats.

```sh
node scripts/check-classic-exports.mjs "/path/to/output-directory"
```

**Verify PNG transparency.** Clear the canvas, open the [256 × 128 transparency fixture](Tests/fixtures/alpha-bands.png), and export it at 128 px. Run `node scripts/check-native-png.mjs "/path/to/output-directory/alpha-128.png"`. Expect a 128 × 128 image with alpha values of 0, 0, 128, and 255.

## Layered app icons

Import the [back](experiments/apple-icon/samples/back.svg) and [front](experiments/apple-icon/samples/front.svg) artwork in that order. Choose **应用图标 ZIP** (app icon), enable **图标图层着色** (layer tint) on the front layer, and save as `app-icon.zip`. Switch to **分层素材 ZIP** (layer assets) and save as `icon-layers.zip`. Classic templates and transparent backgrounds apply to static exports. The layered preview approximates the composition against the app icon background. The system renders its gradient and derives Dark and Mono appearances.

Unzip the first archive and open `AppIcon.icon` in Icon Composer. Its single group lists layers front to back. Untransformed 1024-square SVGs stay vector. Text, other sizes, and layers with changes to geometry or opacity are rendered into individual transparent 1024 px PNGs. Layer tints and background color remain editable Composer properties. The second archive contains the corresponding assets, original inputs, and a `layers.json` manifest with the order and transforms.

Run `bash scripts/check-layered-exports.sh "/path/to/exports"` at the repository root to check both sample archives, six renders, and an Xcode build. Open the icon in the generated project, change the front layer’s fill from Solid to Automatic, save, reopen, and repeat the [sample build](experiments/apple-icon/README.md#原生编辑与编译). See the [compatibility matrix](experiments/apple-icon/README.md#观察矩阵) for renderer generations and actual OS coverage.

## Batch export

Set up the canvas, layers, and export format, then press ⇧⌘B. Choose 1–32 images. Each input replaces the bottommost image layer, keeping its transforms and all other layers. An empty canvas gets one image layer. The queue runs one item at a time and retains up to 256 MiB of output. Duplicate names receive suffixes such as `-2` and `-3`. Cancel remaining work, retry individual or all unfinished items, or save completed outputs in a ZIP under `Icons/`. Repair a failed input at its original path before retrying. Closing the sheet releases temporary outputs. Save the canvas as a project to reuse the template later.

In the editor, ⌥⌘↑ and ⌥⌘↓ select layers. ⌥⌘← and ⌥⌘→ nudge the selection by one canvas pixel. In the batch sheet, ⌘O selects inputs, Esc cancels a running queue or closes the sheet, and ⌘S saves successful outputs. Each row reports the output name, status, and any error for keyboard and VoiceOver users.

**Check partial failure and retry.** Select 256 px PNG and the folder template. Copy the transparent bands fixture to `logo.png`, the front SVG to `logo.svg`, and create a plain text file named `repair.png`. Process all three and save the successes as `partial.zip`. Replace the broken file with the bands fixture, retry and save `complete.zip`. Run `node scripts/check-batch-exports.mjs "/path/to/exports"` to verify filenames, dimensions and pixel stability across retry.

## Moving from the web prototype

Open your original PNG in the Mac app to continue working. Temporary previews, download links, and session credentials from the web prototype have expired.

## License and source

Distributed under [GPL-3.0-only](LICENSE). Each release includes corresponding source and build scripts from the same tag. See [NOTICE.md](NOTICE.md) for artwork and dependency credits. The source-build commands produce the app, ZIP and checksum for your architecture. Run `bash scripts/check-macos-package.sh dist/macos` to verify the archived signature, architecture, version, icon and license files.
