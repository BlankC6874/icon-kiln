# Build and verification

[简体中文](BUILDING.md) · English · [Project home](../README_EN.md) · [Documentation](README_EN.md) · [User guide](USER_GUIDE_EN.md)

## Build the Mac app

[Icon Kiln 1.0.7](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.7) was released on 2026-12-30 as **build 17**. To build this version, use the source at the `v1.0.7` tag. Check the running version and build number in **Settings… → Updates**. [Replace test copies with the same build number manually](../README_EN.md#install-update-and-roll-back).

We tested build 17 on a Mac with Apple silicon running macOS 27.3.1, Xcode 27.3 and Swift 6.4.4. Both iOS icon formats passed unsigned builds for iPhone and iPad. Physical Macs running macOS 14 and 26, a 1× display, a full VoiceOver walkthrough and Home Screen icons on iPhone and iPad still need testing. See the [development log](DEVELOPMENT_LOG_EN.md).

Run the following commands from the repository root on a Mac with Apple silicon, Xcode and the macOS SDK. A build using the macOS 27 SDK or newer compiles layered artwork from the [kiln’s Icon Composer project](../macos/AppIcon.icon). Every build includes a multi-size ICNS of the same design. Node.js 22.18+ is used for independent verification and documentation checks.

Each packaging run replaces the previous app, ZIP and checksum in `dist/macos/`. Save your changes and press ⌘Q to quit the previous test build first.

```sh
swift test
bash Scripts/PackageMacOS.sh
```

Run `open "dist/macos/Icon Kiln.app"` to launch the local build. To start the editor directly from SwiftPM, specify `swift run IconKiln`. The other executable target, `CheckIconComposer`, is for local verification only.

Run `bash Scripts/CheckMacOSPackage.sh dist/macos` to verify the archived signature, architecture, version, icon and license files. Remove temporary copies after verification and use `dist/macos/Icon Kiln.app` for day-to-day testing.

## Check the documentation and logs

Use a checkout with full Git history and tags. These commands install dependencies, run the tests and check both [file trees](README_EN.md#repository-structure) and all four log files.

```sh
npm ci
npm test
npm run check:readme
npm run check:docs
node Scripts/CheckChangelog.mjs --local
```

`npm run check:docs` checks local links, images and section anchors in tracked Markdown, including HTML `href` and `src` attributes. Paths must match the case recorded in Git. Check external links separately.

**Check both logs.** For changes that affect users or source builds, update **Unreleased** in both [changelogs](../CHANGELOG_EN.md). Add each implementation and its verification to both [development logs](DEVELOPMENT_LOG_EN.md). Documentation and routine CI work need only a development entry.

**Open a PR.** After committing the logs, link every new development entry in both languages in the description. Prefer the full SHA of a commit containing the entries. Refresh `origin/main` and run `node Scripts/CheckChangelog.mjs --draft pr.md` against your proposed description before opening the PR.

**Update a PR.** Sign in to GitHub CLI. Keep existing links and add the new ones. Run `node Scripts/CheckChangelog.mjs --pr 42 --draft pr.md`, then edit the description on GitHub. Run `node Scripts/CheckChangelog.mjs --pr 42 && git push` to push only when the live description passes for both the remote PR head and local HEAD.

Substitute your PR number and description file. If you use a fork, follow the [contributor guide](../CONTRIBUTING_EN.md) to set up remotes, generate both sets of links and push to your branch. See the full [changelog checklist](../AGENTS.md#changelog-条目验收) in Chinese.

## Check the Finder project icon

In a logged-in Mac session, confirm that double-clicking an `.iconkiln` file opens `dist/macos/Icon Kiln.app`. Use the default full-color icon appearance and a fresh output directory for each run.

```sh
swift Scripts/CheckProjectIcon.swift "$(node Scripts/NewTestRun.mjs project-icon)/frames"
```

The [check](../Scripts/CheckProjectIcon.swift) reads the [sample project](../Tests/fixtures/alpha-bands-v1.iconkiln) at 18 point sizes in both 1× and 2×. It checks for the kiln badge’s colors and compares both scales at 16, 32, 128, 256 and 512 pt with Quick Look. Intermediate sizes can use different layouts.

After an upgrade the first draw may still show older artwork, so the check retries for up to three seconds. Compare the `first-`, `workspace-` and `reference-` PNGs. The script leaves default handlers and system caches intact.

## Verify exports

Install dependencies and run the tests above. Quit the local build with ⌘Q. Unzip `dist/macos/icon-kiln-macos-arm64.zip` and launch the extracted app. From the repository root, create a fresh directory for each check. Substitute `alpha`, `layered`, `ios` or `batch` for `classic` as needed. Runs are grouped by target release, for example `test-results/test-results-1.0.8/`.

```sh
run=$(node Scripts/NewTestRun.mjs classic)
printf '%s\n' "$run"
```

Save all output files for each check in the directory printed by that command. Run `open "$run"` to reveal it in Finder.

### Classic formats

Open the [full-bleed photo](../Experiments/AppleIcon/Samples/photo.png) and export with **Document → Style → Plain Document** at 256 px as `original.png`. Switch to the folder template, add a text layer, undo, redo, and export `edited.png`. Save the project, clear the canvas, and reopen the project. Export `restored.png`, `edited.icns`, and `edited.zip` (iconset ZIP). Use 256 px for all three PNGs.

Run the check below to confirm the edit changes the image, project restoration preserves every pixel, and all ten representations agree across formats.

```sh
node Scripts/CheckClassicExports.mjs "$run"
```

### Transparency and legacy projects

Open the [archived transparent bands project](../Tests/fixtures/alpha-bands-v1.iconkiln) in the packaged app and export at 128 px as `alpha-128.png`. Run `node Scripts/CheckNativePNG.mjs "$run/alpha-128.png"` to verify 128 × 128 pixels and alpha samples of 0, 0, 128 and 255.

### M1 layered icon experiments

Import the [back](../Experiments/AppleIcon/Samples/back.svg) and [front](../Experiments/AppleIcon/Samples/front.svg) artwork in that order. Select the **App Icon** template, set **Platform** to **macOS**, then choose **App Icon ZIP**. Under **Canvas** in the inspector, use **Style** to choose macOS 26 or 27 and **Icon Appearance** directly below it to compare Default, Dark and Mono. Choose **Color** under **Background** and click the swatch to set the color. Use **Edge Padding (All Layers)** to adjust the margin on all sides.

Enable **Tint This Layer** on the front layer, and save as `app-icon.zip`. Switch to **Layer Assets ZIP** and save as `icon-layers.zip`. With **Background** set to **None**, both layered ZIPs omit the custom background. Apple may still show a system backplate in transparent areas and derives Dark and Mono from the same design.

Unzip the first archive and open `AppIcon.icon` in Icon Composer. Its single group lists layers front to back. For trimmed layers, `trimmedBounds` in `layers.json` uses a top-left origin with oriented source pixels for PNG and a 2048 px long edge for SVG.

Untransformed 1024-square SVGs stay vector. Text, other sizes, and layers with changes to geometry or opacity are rendered into individual transparent 1024 px PNGs. Layer tints and background color remain editable Composer properties. The second archive contains the corresponding assets, original inputs, and a `layers.json` manifest with the order and transforms.

Before verifying app icons, run `swift run --quiet CheckIconComposer` at the repository root. It renders a 1024 px sample with the editor’s code and reports the tool path and version. Both layered verification scripts run this check automatically.

To compare a specific installation, set `ICTOOL` for the check to the full path to `Contents/Executables/ictool` inside Icon Composer. A failed override stops the check. The app ignores this variable.

Run `bash Scripts/CheckLayeredExports.sh "$run"` at the repository root to check both sample archives, six renders, and an Xcode build. Open the icon in the generated project, change the front layer’s fill from Solid to Automatic, save, reopen, and repeat the [sample build](../Experiments/AppleIcon/README.md#原生编辑与编译). See the [compatibility matrix](../Experiments/AppleIcon/README.md#观察矩阵) for renderer generations and actual OS coverage.

### iOS and iPadOS app icons

Use Xcode with the iOS SDK and a compatible Icon Composer. Start a separate run to keep these exports apart from macOS files with the same names.

```sh
run=$(node Scripts/NewTestRun.mjs ios)
printf '%s\n' "$run"
```

1. In the extracted app, start with an empty canvas. Import [back.svg](../Experiments/AppleIcon/Samples/back.svg) followed by [front.svg](../Experiments/AppleIcon/Samples/front.svg). Select **App Icon** and set **Canvas → Platform** to **iOS / iPadOS**.
2. Choose **Color** under **Background** and set the fill. Optionally select the front layer and enable **Tint This Layer**. Choose **AppIcon.icon ZIP** and test both iOS 26 and iOS 27 under **OS Version**. Use **Icon Appearance** to inspect Default, Dark, Mono and Tinted. Adjust **Preview Hue** and note the value. Press ⌘S and save the archive as `app-icon.zip` in `$run`.
3. Keep the same composition and select **AppIcon.appiconset ZIP**. **Preview Processing** should default to **Liquid Glass**. Check Default, Dark and Tinted on both OS versions. Confirm that Tinted uses the same preview hue as the layered design. Adjust **Dark Brightness** and **Tinted Brightness** separately, waiting for the preview to update each time. Save the ZIP as `app-icon-set.zip`.
4. Select **Tinted** and change only **Preview Hue**. Check that the preview changes color. Choose **Unprocessed** and confirm that the tinted image is grayscale. Cycle through **Icon Appearance** and adjust the brightness settings, then restore the values from step 3. **Unprocessed** should stay selected. Save the ZIP as `app-icon-set-artwork.zip`.
5. Select **PNG · 1024 px**. Check that the **Liquid Glass** preview matches the layered design’s default appearance for the same OS version. Test both iOS 26 and iOS 27. Export `app-icon.png`. Without changing the composition, select **Unprocessed** and export `app-icon-artwork.png`.
6. Repeat this step for the asset catalog ZIP and PNG. Save the project with ⇧⌘S and reopen it. Select **Unprocessed** without making any other changes. **Undo** should remain disabled. Reopen the project again. There should be no prompt to save changes, and the preview should return to **Liquid Glass**. Try changing the platform, format and OS version separately. Each time, start with **Unprocessed** and check that **Liquid Glass** is selected after the change.
7. Set **Background** to **None**. The two SVGs leave part of the canvas transparent. Check for a warning about transparent pixels in the default icon. Both static exports should be disabled. For the asset catalog, check that **Single Size** and the template card show **Approximate Preview** and that you can still drag layers. Choose **Color** again and verify that you can export once both the Apple render and the static artwork are ready.

For each format, switch between **Single Size** and **Multiple Sizes** next to **Preview** above the canvas. Verify that both views and the **App Icon** template card update together. Once Apple’s tool finishes rendering, the status should show the `ictool` version and the selected iOS version. With **Unprocessed** selected, look for **Static artwork** and a square image with your layer edits intact, without system rounding or materials.

The layered ZIP and standalone PNG use the layered design for the Apple preview. For a **Liquid Glass** reference image of an asset catalog icon, use the corresponding exported PNG as the only layer in a temporary `.icon` file. Leave the background empty and disable shadow and translucency. Match the selected iOS version and rendition (`Default`, `Dark` or `TintedDark`). For Tinted, use the same preview hue and a tint strength of `0.75`.

Run the [verification script](../Scripts/CheckIOSExports.sh) to check the files and perform two unsigned builds.

```sh
bash Scripts/CheckIOSExports.sh "$run"
```

To check just the files, run `node Scripts/CheckIOSExports.mjs "$run"`. The [independent check](../Scripts/CheckIOSExports.mjs) verifies the contents and manifests of both ZIPs and decodes three 1024 × 1024 images with pngjs. Default must be RGB without an alpha channel. Dark retains alpha, with a range of 0–255 for this SVG pair. Tinted must be 8-bit grayscale without an alpha channel. If `app-icon.png` is present, the script checks that it is RGB without alpha and matches Default pixel for pixel.

Compare the standalone PNGs and the extracted asset catalogs from the two previews. Both `cmp` and `diff` should exit with status 0, confirming that the preview style and hue leave the exported files unchanged.

```sh
cmp "$run/app-icon.png" "$run/app-icon-artwork.png"
ditto -x -k "$run/app-icon-set.zip" "$run/catalog-glass"
ditto -x -k "$run/app-icon-set-artwork.zip" "$run/catalog-artwork"
diff -r "$run/catalog-glass/AppIcon.appiconset" "$run/catalog-artwork/AppIcon.appiconset"
```

The script makes two copies of the [iOS sample project](../Experiments/AppleIcon/IOSProbe.xcodeproj). One uses `AppIcon.icon` directly. The other uses `AppIcon.appiconset` inside `Assets.xcassets`. Both target iOS 18.0 or later and build for `generic/platform=iOS`. The script checks that the iPhone and iPad primary icon names are both `AppIcon` and verifies all three appearances for each device in `Assets.car`. The layered build must also contain image stacks for all three appearances.

Look under `$run/check-ios-*/` for `toolchain.log`. The `composer/` and `catalog/` subdirectories each contain `build.log`, `info.json` and `assets.json`. A passing build confirms that the selected Xcode can integrate both formats. Home Screen appearance on physical iPhones and iPads still needs separate verification.

### Project compatibility and actual-size PNGs

- On a 2× display, enable **Show PNG previews at actual size**. Set App Icon to macOS and choose PNG. Select 64, 128, 256, 512 and 1024 px. The canvas including the margins should measure 32, 64, 128, 256 and 512 points respectively. Resize the window, check scrolling for large images, then disable the setting to check that the preview fits the window. The standalone iOS PNG is always 1024 px.
- Select the front layer of the overlapping SVGs and click **Fit Artwork to Frame**. Only the foreground should scale to its visible bounds. Click **Restore Original Bounds** to recover the composition. The retired color removal option should be absent from both the inspector and Help.
- In 1.0.6 import an image on opaque white. Save projects with **Remove Top-Left Color Everywhere** on and off. Open each in the new build, export PNG, save a copy, reopen and export again. Both exports should have a transparent background for the first project and white for the second. Replacing the first layer’s artwork should keep the new background. Press ⌘Z to restore the original transparency.
- Open a project saved by 1.0.6 in 1.0.7 build 17. Switch to iOS 26, choose Tinted for the layered ZIP and adjust the hue. Switch to the asset catalog, adjust both brightness levels and select Dark. Export the catalog, save a new project with ⇧⌘S and quit. Reopen it and check the platform, format, OS version, Dark appearance and both brightness levels. Export again and compare each PNG. Switch back to the layered format and confirm that Tinted and the saved preview hue are still selected.
- Return to macOS and verify the original format and size. Switching platforms alone retains edited iOS settings in v7. Follow the [rollback instructions](USER_GUIDE_EN.md#share-a-project-with-a-106-user) to reset and save a compatible copy. Check that 1.0.6 rejects v7 and opens the copy with the original composition.

### Check partial failure and retry

Select 256 px PNG and the folder template. Copy the [transparent bands fixture](../Tests/fixtures/alpha-bands.png) to `logo.png`, the [front SVG](../Experiments/AppleIcon/Samples/front.svg) to `logo.svg`, and create a plain text file named `repair.png`. Process all three and save the successes as `partial.zip`. Replace the broken file with the bands fixture, retry and save `complete.zip`. Run `node Scripts/CheckBatchExports.mjs "$run"` to verify filenames, dimensions and pixel stability across retry.
