# Icon Kiln

[简体中文](README.md) · English · [Changelog](CHANGELOG_en.md)

Icon Kiln is an offline macOS icon editor. Combine photos, transparent logos, static SVG artwork, and text, then export a PNG, a multi-resolution ICNS file, or a zipped iconset. A project file carries the original artwork and editing settings so you can resume on another Mac running Icon Kiln.

## Run the local test build

Unzip `dist/macos/icon-kiln-macos-arm64.zip` and open **Icon Kiln.app**. This build uses an ad hoc signature. It was tested on Apple Silicon running macOS 27.2.1 and targets macOS 14 or later. Older macOS versions and Intel hardware still need testing. The first public GitHub Release is planned after all milestones pass acceptance.

1. Click **＋** (⌘O) or drop files onto the preview. Each image becomes a layer and retains its original artwork. PNGs and JPEGs may be up to 8 MiB and 16 million pixels each. Static SVGs have a 1 MiB limit and support basic shapes, paths, groups, transforms, and solid colors. Convert SVGs that use scripts, external resources, or unsupported features to PNG first.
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

**Verify classic formats.** Use a fresh output directory. Open the [full-bleed photo](experiments/apple-icon/samples/photo.png) and export the original template at 256 px as `original.png`. Switch to the folder template, add a text layer, undo, redo, and export `edited.png`. Save the project, clear the canvas, and reopen the project. Export `restored.png`, `edited.icns`, and `edited.zip`. Run the check below to confirm the edit changes the image, project restoration preserves every pixel, and all ten representations agree across formats.

```sh
node scripts/check-classic-exports.mjs "/path/to/output-directory"
```

**Verify PNG transparency.** Clear the canvas, open the [256 × 128 transparency fixture](Tests/fixtures/alpha-bands.png), and export it at 128 px. Run `node scripts/check-native-png.mjs "/path/to/output-directory/alpha-128.png"`. Expect a 128 × 128 image with alpha values of 0, 0, 128, and 255.

## M1 layered icon experiments

The [Apple toolchain experiments and compatibility matrix](experiments/apple-icon/README.md) document Icon Composer round trips, Xcode builds, and comparisons between rendering generations 26 and 27. Exporting editable Apple `.icon` packages from the workbench is planned for [M3](AGENTS.md#实施顺序).

## Moving from the web prototype

Open your original PNG in the Mac app to continue working. Temporary previews, download links, and session credentials from the web prototype have expired.
