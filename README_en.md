# Icon Kiln

[简体中文](README.md) · English · [Changelog](changelog_en.md)

Icon Kiln is a native macOS app for making icons from PNG images. Open a PNG, choose a size (64, 128, 256, 512, or 1024 pixels), and preview it on a checkerboard before saving. The app centers the image on a square canvas, keeps its proportions, and leaves any padding transparent. Each time you change the size, it renders from the original. All image processing happens on your Mac.

## Run the local test build

Unzip `dist/macos/icon-kiln-macos-arm64.zip` and double-click **Icon Kiln.app**. The current build uses Chinese button labels.

- **选择 PNG…** (Open PNG, ⌘O) accepts PNGs up to 8 MiB and 16 million pixels.
- **导出 PNG…** (Export PNG, ⌘S) saves the image shown in the preview to a location you choose.
- **清除** (Clear) releases the current image and preview.

The test build uses an ad hoc signature and has been tested on Apple Silicon running macOS 27.2.1. The deployment target is macOS 14. Testing on older macOS versions and Intel Macs is still pending. Test builds are kept locally. The first GitHub Release is planned after all milestones pass acceptance.

## Build from source

On a Mac with Xcode or a Swift 5.9+ macOS toolchain, run these commands from the repository root.

```sh
swift test
bash scripts/package-macos.sh
open "dist/macos/Icon Kiln.app"
```

The packaging script builds the app for the host architecture, verifies its signature, and creates a ZIP. Running the packaged app requires only macOS. The SwiftUI window and system file panels live in [Sources/IconKiln](Sources/IconKiln). PNG decoding, resizing, and encoding live in [Sources/IconKilnCore](Sources/IconKilnCore).

### Verify an exported PNG

Launch the app from the extracted ZIP. Open the [256 × 128 transparency fixture](Tests/fixtures/alpha-bands.png), choose **128 × 128**, and export it. With Node.js 22.18 or later, run the following from the repository root. Replace the sample path with the file you saved.

```sh
npm ci
node scripts/check-native-png.mjs "/path/to/icon-128.png"
npm test
```

The independent decoder (pngjs) should report a 128 × 128 image with alpha values of 0, 0, 128, and 255 at the four sample points. To check error recovery, open a file with a PNG extension but invalid contents, check the error message, and then open a valid PNG. Use `npm test` for the changelog checker and `swift test` for the native app tests.

## M1 layered icon experiments

The [Apple toolchain experiments and compatibility matrix](experiments/apple-icon/README.md) document three sample icons, their round trips through Icon Composer, Xcode builds, and comparisons between rendering generations 26 and 27. Layer editing, templates, and user-facing ICNS and `.icon` exports are planned in the [milestone roadmap](AGENTS.md#实施顺序).

## Moving from the web prototype

Open your original PNG in the Mac app to continue working. Temporary previews, download links, and session credentials from the web prototype have expired.
