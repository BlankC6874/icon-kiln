# Icon Kiln User Guide

[简体中文](USER_GUIDE.md) · [Project home](../README_EN.md) · [Documentation](README_EN.md) · [Install, update and roll back](../README_EN.md#install-update-and-roll-back) · [Build from source](BUILDING_EN.md)

**⌘S exports an icon. ⇧⌘S saves an editable project.** Save your project separately if you want to keep changes after an export.

[First folder icon](#make-your-first-folder-icon) · [Import artwork](#import-artwork) · [Editing and previewing](#editing-and-previewing) · [Adaptive Document](#export-an-adaptive-document-icon-106) · [Projects and Finder](#saving-projects-and-using-icons) · [Batch export](#batch-export) · [Layered app icons](#layered-app-icons) · [iOS / iPadOS](#create-an-appicon-for-iphone-and-ipad) · [Settings and help](#inputs-language-and-help) · [Compatibility and rollback](#project-compatibility-and-rollback)

## Make your first folder icon

1. Drag a PNG or JPEG photo into the editor and select **Folder** on the right. The default **Badge** style puts a small copy of the entire photo on the front of the folder.
2. Under **Canvas**, set **Style** to **Cover**. The photo fills a wide strip across the folder. Select the photo layer and drag the photo in **Single Size** to adjust the crop.
3. At the bottom of the window, choose PNG and 256 px. Click **Export…** (⌘S) and save the file. Click **Show in Finder** to select the 256 × 256 px image.

To change just the folder color, choose **Tinted** and adjust **Folder Color**. The badge keeps its original colors.

### Choose another template

The four templates on the right are **App Icon**, **Folder**, **Document** and **Storage Media**. In a narrow window, scroll the template row horizontally. Drag the divider to adjust the pane widths, as far left as the midpoint of the window. The preview stays centered in the left pane.

| Use | Style under Canvas | Result |
| --- | --- | --- |
| Documents | **Plain Document** or [**Adaptive Document**](#export-an-adaptive-document-icon-106) | Adaptive Document enlarges the artwork and hides the extension at small sizes. |
| DMG installers | **Document → DMG Installer** | The artwork appears on the small drive in Finder’s `.dmg` icon. Existing DMG projects open with this style selected. |
| Drives | **Storage Media → System Drive** or **Removable Media** | The artwork is centered on the drive face, excluding the thick bottom edge. Existing drive projects keep their saved layout. |
| [App icons](#layered-app-icons) | macOS 26 or 27, or switch to [iOS / iPadOS](#create-an-appicon-for-iphone-and-ipad) | Mac icons offer Default, Dark and Mono. For iOS 26 and 27, you can also preview Tinted. |

The canvas remembers the last styles you selected for Document and Storage Media separately.

## Import artwork

Press ⌘O to open artwork or a project, or drag it into the window. Each project can hold up to 16 layers and 32 MiB of original artwork. [App icon backups](#back-up-and-restore-app-icons-104) have a separate limit.

| Input | Supported content |
| --- | --- |
| PNG, JPEG | Up to 8 MiB and 16 million pixels per image. |
| Static SVG | Up to 1 MiB per file. Supports basic shapes, paths, groups, transforms and solid fills. |
| Mac app (`.app`) | Imports a 1024 × 1024 px PNG layer. A custom Finder icon takes priority. |

For circular and other irregular shapes, Icon Kiln can read the original image from the app’s asset catalog or standalone icon file to preserve transparency. If a saved layer already contains a gray background, import the app again and check the new layer before removing the old one.

### Paste an image (1.0.5)

Copy an image or take a screenshot to the clipboard. Move focus out of any input field and press ⌘V. The editor adds and selects a **Pasted Image** layer, preserving transparency. Press ⌘Z to undo or save the project to keep the layer.

You can paste PNG, JPEG, static SVG and TIFF image data. Icon Kiln converts TIFF to PNG. The same input and layer limits apply.

The editor reads the clipboard only when you paste and never opens file paths from it. Text, rename and percentage fields retain their usual paste behavior.

## Editing and previewing

### Manage layers

The top row in **Layers** appears in front. Click **Add Text…** to add text or emoji.

| Action | How it works |
| --- | --- |
| Hide or show | Click the eye beside a layer. Show at least one layer to preview and export the canvas. |
| Duplicate | Press ⌘D to make an independently editable copy above the selection. The copy keeps its visibility and settings and starts unlocked. |
| Rename | Double-click a name or press ⇧⌘R. The text on the canvas stays the same. |
| Lock or unlock (1.0.6) | Click the padlock or select a layer and press ⌘L. Repeat to unlock it. |
| Reorder | Drop a layer onto another row to move it to that row’s original position. You can also use **Move Up** or **Move Down**. Press ⌘Z to undo a drag in one step. |
| Replace artwork | Select an image layer, click **Replace Artwork…** and choose an image or Mac app. The layer takes the new filename and keeps its order, scale, position, opacity, crop and tint. Check the framing if the proportions change. Press ⌘Z to restore the original. |

The **Edit** menu also offers commands to show, hide, duplicate, rename and lock layers.

Hidden layers stay in the project and count toward its limits. Previews, copying, batch jobs and exports skip them. Both layered ZIP formats also omit their original assets.

You cannot edit, move, hide, show, rename, replace or delete a locked layer. Other layers cannot move across it. Templates and edge padding still apply to all layers. Locks support undo and are saved in the project. They leave preview and export results unchanged.

### Crop an image or fit artwork to the frame

- **Fill and Crop** scales the image proportionally and clips anything beyond the frame. This option is available when the image and frame have different proportions. Folder covers crop automatically.
- **Fit Artwork to Frame** scales a PNG or static SVG proportionally using the visible bounds. Translucent edges, interior holes, scale and position settings are preserved. Fully transparent images and images without empty margins stay unchanged. Click **Restore Original Bounds** or press ⌘Z to restore the margins.

Replacing a trimmed image or using it for batch export measures each new input. JPEGs and Mac apps skip this step. App icons use their own [import setting](#layered-app-icons). Older snapshots saved as PNGs without app metadata count as ordinary images.

### Adjust scale, position and padding

Click a percentage above a slider and type a whole number (1.0.5). Use ↑ or ↓ to adjust by one percentage point. Press Return or move focus to confirm, or press Esc to cancel. Invalid or out-of-range entries revert to the previous value.

| Setting | Range | Applies to |
| --- | --- | --- |
| Scale | 10%–400% | Selected layer |
| Horizontal Position, Vertical Position | −100%–100% | Selected layer |
| Opacity | 0%–100% | Selected layer |
| Edge Padding | 0%–40% | All layers |

Double-click a value to reset it alone. Press ⌘Z to undo the entire edit in one step.

To center a layer without changing its scale (1.0.5), choose **Center Horizontally**, **Center Vertically** or **Center Both Axes** in the inspector or the **Edit** menu. Drag near the center of the template’s artwork frame to snap to either axis. Hold Option to drag freely. Alignment guides disappear when you release the pointer.

Press ⌥⌘← or ⌥⌘→ to nudge horizontally. To reset both position and size, select an image or text layer and click **Reset Position and Scale**. This centers the layer at 100% scale. The crop, tint, opacity, padding and other layers stay unchanged. Press ⌘Z to restore both the previous position and scale.

### Reuse a layout with presets (1.0.6)

1. Next to **Canvas**, choose **Presets → Save Preset…**, enter a name and save.
2. In another project, arrange the same number and types of image and text layers in the same order, including hidden layers.
3. Choose the name under **Presets** to apply the template, background, padding, Mac export options, and each layer’s transforms, crop, and colors. Press ⌘Z to undo in one step.

If the layers do not match, follow the message to adjust their number, types or order. If the preset would change a locked layer, unlock it first. In either case, your layout stays unchanged until you resolve the conflict and apply the preset again.

If you save a preset without layers, you can apply its canvas and Mac export settings to any project. App Icon presets retain the displayed background choice, **None** or **Color**, even when the artwork changes.

Presets stay on this Mac. Images, text, layer names and app icon backups stay in the project. To remove a preset, choose **Presets → Delete Preset…**, select the name and confirm.

### Inspect actual pixels and small icons

Use **Preview** above the canvas to switch between **Single Size** and **Multiple Sizes**. In **Single Size**, a checkerboard shows transparent areas. **Multiple Sizes** shows light and dark backgrounds side by side for [iOS / iPadOS](#create-an-appicon-for-iphone-and-ipad) and a checkerboard otherwise. Switching views or zooming leaves the project and exported file unchanged.

In **Single Size**, PNG previews for all templates default to one image pixel per screen pixel. The selected size includes the transparent margins of a Mac app icon. A standalone iOS / iPadOS PNG is always 1024 px. Resizing the window or moving the divider keeps the selected size. Scroll horizontally or vertically to view a large image. Dragging still moves the selected visible, unlocked layer.

Turn off **Show PNG previews at actual size** under **Settings → Preview** to fit the preview to the window. The change takes effect immediately and persists across restarts. Multiple Sizes, other formats and exported files are unaffected.

In **Multiple Sizes**, most templates show 16, 32, 64, 128 and 256 px static images. Adaptive Document shows all ten icon images or the five available PNG sizes, depending on the format. At 1× each image pixel maps to one screen pixel. Choose 2× or 4× to inspect edges. Switch back to **Single Size** to drag layers.

## Export an Adaptive Document icon (1.0.6)

1. Import artwork or a Mac app. Select **Document** and set **Style** to **Adaptive Document** under **Canvas**.
2. Leave **Extension** blank or enter up to 12 characters. For example, `.pdf` displays as `PDF`.
3. The style defaults to ICNS if you have not selected a format. Choose **Multiple Sizes** to inspect each image, then press ⌘S to export.

| Goal | Format or action |
| --- | --- |
| Keep both layouts | ICNS stores ten images in one file. Unzip an iconset ZIP to get the corresponding ten PNGs. |
| Replace one file’s icon | PNG saves only the selected pixel size. **Copy Icon** copies a single 1024 px image. [Pasting in Finder](https://support.apple.com/guide/mac-help/mchlp2313/mac) changes only the selected item. |

At 16 and 32 points, the artwork grows, the fold may cover the top right and the extension disappears. At 128, 256 and 512 points, the icon leaves room for the extension. Each size has 1× and 2× versions.

**Two 64 px images can have different layouts.** A standalone 64 px PNG uses the large layout. A 32 pt ICNS image at 2× uses the small layout. The receiving app chooses which image to use and may scale one image to all sizes. Text may remain visible or look blurry when scaled down.

[macOS can combine an app icon with a filename extension](https://developer.apple.com/design/human-interface-guidelines/icons#Document-icons), as it does for Icon Kiln’s own `.iconkiln` projects. Manual exports fix the artwork and label in place. They do not register file types, change the default app or replace every icon of that type. Renaming a file, replacing the app icon or changing system appearance will not redraw the design. Save the project, edit it and export again to replace the old icon.

The editor, save panel and batch window explain the selected format’s limitations. Click **How macOS Creates Document Icons** below **Extension** to open the offline guide. In the Simplified Chinese interface, this link changed from **与 macOS 原生合成有何区别？** in 1.0.6 to **了解 macOS 如何合成文稿图标**.

## Saving projects and using icons

### Save a project or export a finished icon

| Command | Shortcut | Result |
| --- | --- | --- |
| Save Project… | ⇧⌘S | The `.iconkiln` file keeps the original artwork, layer order and editing settings. |
| Export… | ⌘S | Saves the finished icon in the current format. |
| Undo, Redo | ⌘Z, ⇧⌘Z | Stores up to 12 edits. Opening another project starts a new undo history. |

Icon Kiln offers to save your changes before clearing the canvas, opening another project, closing the window or quitting. Cancelling or a failed save keeps your work. Save any completed batch icons and close the batch sheet before quitting.

The save panel uses the name of the project you last opened or saved successfully. For new work, it uses the lowest visible image layer’s name without a common artwork extension. The table shows suggested Mac icon filenames for `Logo.iconkiln`. You can change the name and location before saving. See [iOS / iPadOS export formats](#create-an-appicon-for-iphone-and-ipad) for the other options.

| Format | Contents | Suggested filename |
| --- | --- | --- |
| PNG | Preserves transparency. Preview and export use the selected size of 64, 128, 256, 512 or 1024 px. | `Logo-256.png` at 256 px |
| ICNS | One file with ten images ranging from 16 to 1024 px. | `Logo.icns` |
| iconset ZIP | Ten PNGs with standard filenames, matching the ICNS images. | `Logo-iconset.zip` |
| App Icon ZIP | A layered icon for Icon Composer or Xcode. | `Logo-app-icon.zip` |
| Layer Assets ZIP | Individual assets, original artwork and layer settings. | `Logo-layers.zip` |
| Batch export | Files in the archive use their input names. | `Logo-batch.zip` |

For ICNS and iconset ZIP, **Single Size** displays the largest image. After exporting an icon or saving a batch ZIP, click **Show in Finder** at the bottom to select the file.

### Reopen a project (1.0.6)

Choose a project in **File → Open Recent**. Icon Kiln keeps the paths of the last ten `.iconkiln` files successfully opened or saved on this Mac, including across restarts. Projects with the same name show their folders.

If a file is missing, the app removes its entry and keeps the current canvas. Press ⌘O to open it from the new location. **Clear Menu** clears only the list, leaving the files and canvas intact.

To open a project from Finder, launch the packaged `Icon Kiln.app` once, then double-click an `.iconkiln` file. Open one project at a time. The editor restores the saved layers and settings. With the 1.0.5 release, press ⌘O in the app or drag the project onto the canvas.

Finder shows the Icon Kiln app icon on a folded page. At larger sizes, the app icon takes up less of the page and `ICONKILN` appears below it. If Finder uses another app, select the file, press ⌘I, choose this build of Icon Kiln under **Open with**, then click **Change All…**.

### Change an icon in Finder

1. Click **Copy Icon** (⇧⌘C) to copy a 1024 px image of the current appearance. The PNG export size stays the same. For App Icon, wait for the Apple render. If you already have a PNG, open it in Preview, press ⌘A to select the image and ⌘C to copy it.
2. Select the destination file, folder or app in Finder and press ⌘I to open **Get Info**.
3. Click the small icon at the top left of the window and press ⌘V to paste.

### Back up and restore app icons (1.0.4)

Add a Mac app as a layer or use **Replace Artwork…**, then press ⇧⌘S and keep the `.iconkiln` project. The first backup survives edits, replacement, reimport and deletion of the last layer. You can save a project even with only backups left.

**Sharing a project also shares its backups, including icons from deleted layers.** Projects can store up to 16 backups totaling 32 MiB, separate from the artwork limit. Batch inputs do not create backups. If an older project has no backup, reimporting an app captures only the icon available at that time.

Choose the appropriate command in **File → Restore App Icon**.

- **Restore Default App Icon…** removes the custom Finder icon and reveals the current version’s built-in icon. No project is required.
- **Restore Imported Icon…** sets a custom Finder icon using the full 1024 × 1024 px PNG from the first import, including any custom icon at that time. The static snapshot has no native layers or adaptive appearances. If the project has several backups, select the one for the app first. The bundle IDs must match. When neither app has one, the filenames must match.

Select a writable `.app`, verify the full path in the confirmation dialog and click **Restore**. This changes the app’s Finder icon. Canvas Undo cannot reverse it.

Try a writable copy first and restore the default icon before distributing the app. On macOS 27.3, a test copy with a custom Finder icon passed ordinary signature verification but failed `codesign --verify --strict --deep` because of Finder metadata. Restoring the default icon cleared the failure.

## Batch export

Arrange a photo with text or emoji above it and select the template, format and size. Press ⇧⌘B to open **Batch Export…** and check the template, output size and **Layer to Replace**. Each input creates one icon. The other layers and framing stay in place.

| Visible image layers | How replacements work |
| --- | --- |
| At least one unlocked layer | The lowest visible, unlocked image layer is the default. A single eligible layer appears by name. With more than one, you can choose another layer. Row numbers count from the top, including text and hidden layers, so you can distinguish duplicate names. |
| All locked | Close the batch panel and unlock a visible image layer first. |
| No visible image layers | Each input becomes a new bottom layer in its own icon. |

Click **Choose Inputs…** and select 1–32 items per batch. Combined output is limited to 256 MiB. Icon Kiln processes the queue in order and adds `-2`, `-3` and so on to duplicate names. Names the disk treats as identical also get separate files.

### Inspect completed icons (1.0.5)

Click a thumbnail to enlarge the preview. The title shows the output filename after resolving duplicates. Press ← or → to browse adjacent completed icons. Press Esc or ⌘W to return to the list.

- PNG shows the exported image. ICNS and iconset ZIP show their 1024 px image.
- Both layered ZIP formats show a 1024 px **Approximate Preview** without Apple materials.
- Preview files are excluded from the archive. You can still save completed icons if a preview fails.

### Save, retry or start another batch

Click **Save ZIP…** to keep completed icons. You can still save them after clicking **Cancel Remaining**.

After fixing the source files, click **Retry** beside an item in the same window, or click **Retry Unfinished Items** to retry failed and cancelled tasks together. Retries use the app icon fitting preference from the start of the batch. Save the ZIP again after a successful retry.

When processing finishes or is cancelled, use **Next Batch** to choose another eligible layer if several are available. This control is unavailable while saving. Current results and retries keep their original target. When closing the panel or starting another batch with unsaved results, you can save the ZIP, discard the unsaved icons or cancel.

## Layered app icons

### Prepare the layers and background

Select **App Icon** and add artwork from back to front, starting with the background. You can also drag a Mac app (`.app`) onto the canvas and then choose **App Icon**.

**Settings → Import → Automatically fit app icons** is on by default. The icon fits the frame proportionally and **Background** defaults to **None**. To retain the original margins, turn the option off before dragging the app onto a fresh canvas. Saved projects keep their composition.

To set a custom background, choose **Color** under **Canvas → Background**. With **None**, Apple may still render a system backplate in transparent areas.

### Choose an appearance and export format

For a Mac icon, set **Style** to macOS 26 or 27 under **Canvas** and use **Icon Appearance** to select **Default**, **Dark** or **Mono**. If translucent artwork looks faint in Mono, increase the foreground layer’s opacity and check its silhouette in a 64 px PNG.

| Goal | Export method |
| --- | --- |
| Static icon in the current appearance | Once **Apple render**, the tool version and style appear below the preview, copy the icon or export PNG, ICNS or iconset ZIP. |
| Editable icon | Export **App Icon ZIP** and unzip it. Open `AppIcon.icon` in Icon Composer or add it to an Xcode project. All appearances share the same design. |
| Separate artwork and original images | **Layer Assets ZIP** contains assets for visible layers on a 1024 × 1024 px canvas, the original inputs and a `layers.json` manifest describing layer order and settings. |

Static icons have transparent margins that match Mac system app icons. For example, a 1024 px file has an 824 × 824 px icon face with 100 px on each side. **Edge Padding** adjusts the artwork inside the icon.

**You can export both layered ZIP formats even if the Apple preview is unavailable.** To copy or export a static icon, install or update Xcode or standalone Icon Composer, then click **Retry**.

Since 1.0.4, Icon Kiln first tries Icon Composer in the selected Xcode, then in the standard Xcode installation, then as a standalone app in Applications. A compatible Xcode installation is sufficient.

## Create an AppIcon for iPhone and iPad

Starting with **1.0.7**, you can create icons for iPhone and iPad on your Mac. If you don’t see **Platform**, [update Icon Kiln](../README_EN.md#install-update-and-roll-back). Apple previews and static exports require a compatible version of Xcode or Icon Composer.

1. Import artwork and select **App Icon**. Under **Canvas → Platform**, switch from the default **macOS** to **iOS / iPadOS**.
2. Choose a **Format** at the bottom of the window. Position the layers in **Single Size**, then switch to **Multiple Sizes** to check the smaller icons.
3. Press ⌘S to export. The table shows the suggested filenames for `Logo.iconkiln`.

| Format | When to use it | Suggested filename |
| --- | --- | --- |
| AppIcon.icon ZIP | Keep editing the layers in Icon Composer or have the system generate different appearances. | `Logo-app-icon.zip` |
| AppIcon.appiconset ZIP | Supply separate default, dark and tinted icons in an Xcode asset catalog. | `Logo-app-icon-set.zip` |
| PNG · 1024 px | Save the default artwork alone. It matches `AppIcon.png` in the asset catalog. | `Logo-app-icon.png` |

### Compare appearances and smaller sizes

Choose iOS 26 or iOS 27 under **OS Version**. When **Apple render** appears below the preview, check the `ictool` version and the selected iOS version.

- **AppIcon.icon ZIP** always previews the layered design. Under **Icon Appearance**, choose **Default**, **Dark**, **Mono** or **Tinted**. All four appearances share the same design. You can export this ZIP even when the Apple preview is unavailable.
- **AppIcon.appiconset ZIP** offers **Default**, **Dark** and **Tinted** under **Icon Appearance**. For **Liquid Glass**, Icon Kiln places the selected 1024 px image, including any brightness adjustment, in a temporary `.icon` file. Apple’s tool renders that single layer. The result may differ from the layered design or the icon on your device.
- **PNG · 1024 px** uses the default appearance of the layered design for its **Liquid Glass** preview.

For the asset catalog ZIP and standalone PNG, **Preview Processing** defaults to **Liquid Glass**. Choose **Unprocessed** to check the image you’ll export. The square artwork keeps your layer edits, including fit, tint and padding, without the rounded corners and materials that iOS applies. The status reads **Static artwork · 1024 × 1024 px**.

The two ZIP formats share the **Preview Hue** slider. Select **Tinted** to try different colors. For the asset catalog, select **Liquid Glass** first. Hue affects only the preview. The exported tinted image stays grayscale.

**Single Size**, **Multiple Sizes** and the **App Icon** template card all show the same preview. Changing **Preview Processing** leaves the project, undo history and exported files unchanged. Reopening the project or switching platforms, formats or OS versions restores **Liquid Glass**. Choosing another appearance or adjusting brightness in the asset catalog keeps your preview choice.

**Multiple Sizes** shows the current image on light and dark backgrounds, with examples for the Home Screen (180 px), App Library (60 px), Spotlight (120 px), Settings (87 px) and App Store (256 px). Check the edges at 1×, 2× or 4×. Actual sizes vary by device. The samples are for preview only.

### Prepare static artwork

**PNG · 1024 px** always exports the same default artwork as `AppIcon.png` in the asset catalog. Even with **Liquid Glass** selected, the saved PNG is a fully opaque RGB image with no alpha channel. Both static formats combine the visible layers on a 1024 × 1024 px canvas without adding rounded corners, system materials or the transparent margins of Mac icons.

Both static formats require the Apple render and static artwork for the current design to be ready before export. The default icon must be fully opaque even when you’re previewing Dark or Tinted. If rendering fails, install or update Xcode or Icon Composer, then click **Retry**.

**AppIcon.appiconset ZIP** always includes all three PNGs, regardless of which appearance you preview. Unzip it to find `Contents.json` and the following files in `AppIcon.appiconset`.

| Icon Appearance | File | Image and adjustments |
| --- | --- | --- |
| Default (Any) | `AppIcon.png` | Fully opaque RGB with no alpha channel. If the app reports transparent pixels, choose **Color** for **Background** or fill the canvas with opaque artwork. Check for holes inside the design as well. |
| Dark | `AppIcon-Dark.png` | Omits the canvas background and keeps each layer’s transparency. Backgrounds embedded in photos or other artwork remain visible. |
| Tinted | `AppIcon-Tinted.png` | An opaque grayscale version of the default icon for the system to tint. |

If the default icon has transparent pixels, the asset catalog preview switches to **Approximate Preview**. In **Single Size**, move or scale a layer to fill the canvas, or add a background color. Once the default icon is fully opaque, you can preview and export the catalog again.

**Dark Brightness** and **Tinted Brightness** each affect only the corresponding file. At 0% the image stays unchanged. Drag right to mix in up to 50% white, or left to mix in up to 50% black. The dark icon retains its transparency and the tinted icon stays grayscale. Click the circular arrow beside a slider to reset it.

### Add the icon to Xcode

**Choose one icon source per app target.** Back up existing icons with the same name first. Xcode gives the Icon Composer file precedence over a matching asset catalog entry.

- For a **layered icon**, unzip the archive and drag `AppIcon.icon` into Xcode’s Project navigator. Add it to the app target. Under **General → App Icons and Launch Screen**, check that **App Icon** reads `AppIcon` without the extension. See [Apple’s Icon Composer guide](https://developer.apple.com/documentation/xcode/creating-your-app-icon-using-icon-composer).
- For **static artwork**, place the extracted `AppIcon.appiconset` in `Assets.xcassets`. Open `AppIcon` in Xcode and check **Any**, **Dark** and **Tinted**. If you exported only a PNG, drag it into the **Any** slot of an existing iOS **Single Size** icon set. See [Apple’s asset catalog guide](https://developer.apple.com/documentation/xcode/configuring-your-app-icon).

Build and run the app to inspect its Home Screen icon on an iPhone or iPad. To use **Copy Icon** or **Batch Export…** in Icon Kiln, return **Platform** to **macOS**.

**Press ⇧⌘S to save the project.** Reopening it restores the platform, iOS export format, OS version, the appearance selected for each ZIP format, the shared preview hue and both brightness levels. These settings support undo and redo. Composition presets omit them. Switching back to macOS retains the Mac export format and PNG size. New canvases and older projects default to macOS.

## Inputs, language and help

Before importing, check the [supported formats, file sizes and layer limits](#import-artwork).

Press ⌘, to open **Icon Kiln → Settings…**. The settings window has five tabs as of 1.0.5.

| Tab | Controls and effects |
| --- | --- |
| Language | Choose **简体中文**, **English** or **System Default**. Click **Restart Now**. With a project open, choose **Save and Restart…** to continue in the new language. |
| Appearance | Select the **macOS Native** or **Icon Kiln** thumbnail, then choose **System Default**, **Light** or **Dark**. The default is macOS Native with System Default. |
| Import | **Automatically fit app icons** applies only to newly imported app icons. |
| Preview | **Show PNG previews at actual size** applies to **Single Size** previews for all templates. |
| Updates | Release checks are manual by default. You can enable **Check for updates at launch**. |

Window appearance changes (1.0.5) apply immediately and persist across restarts. They leave Icon Appearance, projects, undo history, copied icons and exported files unchanged.

Since 1.0.5, clicking **Check Now** in **Updates** also detects newer builds of the same version. Icon Kiln compares the version number of the latest GitHub release first. If the versions match, it reads `macos/Info.plist` at that release tag and compares build numbers numerically.

If a newer build is available, **Updates** and the editor footer show the target version and build number. Click **View Release** or the footer link to download it yourself. If the build information cannot be verified, try again later.

Open **Help → Choose Artwork to Import** to compare the effect of a white background and transparent margins on the same camera logo in three examples. Search the Help menu or guide window for “transparent PNG”, “cover” or “ICNS”. All eight topics and their examples work offline.

## Project compatibility and rollback

Before upgrading, back up your projects and the previous app ZIP. Version 1.0.7 opens v1 through v7 projects directly. Before rolling back to [1.0.6 build 11](https://github.com/BlankC6874/icon-kiln/releases/tag/v1.0.6), [save a compatible copy](#share-a-project-with-a-106-user) of each v7 project. Follow the [installation steps](../README_EN.md#install-update-and-roll-back) to verify the older ZIP against its checksum. Reinstall the older app and open the copy or a pre-upgrade backup.

Older layers saved with **Remove Top-Left Color Everywhere** keep their appearance when reopened or duplicated. Presets leave that effect unchanged. Replacing artwork, individually or in a batch, keeps the new image’s colors. To restore the original colors, use **Replace Artwork…** and select the same source file.

### Share a project with a 1.0.6 user

The 1.0.7 release (build 17) supports v7 projects, as do test builds starting with build 13. Version 1.0.6 and the 1.0.7 test build 12 read only v1 through v6. Older projects have no saved iOS settings. Select the platform the first time you create an iOS icon.

1. Press ⇧⌘S to keep the original project with its iOS settings.
2. In **App Icon → Platform**, choose **macOS**. Click **Reset iOS Settings** if it appears. Switching platforms alone keeps customized iOS settings and still requires v7.
3. If you started with a different template, switch back to it. Check the composition and export format, then press ⇧⌘S and use a different filename. Open the copy in 1.0.6 and keep the original for editing in the newer version.

### Share a project with a 1.0.5 user

Icon Kiln 1.0.5 opens v1 through v4 projects directly. Newer versions keep the saved layout and open these projects with all layers unlocked. For v7, first clear the iOS settings as described above. If the project still requires v5 or v6, keep the original and save a compatible copy in the newer version.

- **v6.** In **Adaptive Document**, clear **Extension**, then choose **Plain Document** or return to another template. If the extension label remains after switching templates, return to Adaptive Document to clear it first. Unlock all layers, check the layout and export format, then press ⇧⌘S to save a copy.
- **v5.** Unlock all layers and press ⇧⌘S to save a copy. You can keep the same template.

The copy retains the project’s [app icon backups](#back-up-and-restore-app-icons-104), including icons from deleted layers. Check that you want to share those backups before sending the file. The recipient can press ⌘O in Icon Kiln 1.0.5 to open the `.iconkiln` copy or drag it into the editor.

### Determine the project format

Icon Kiln uses the first matching row when saving. Project format numbers are independent of app version numbers.

| Format | Condition | Required Icon Kiln version |
| --- | --- | --- |
| v7 | iOS / iPadOS is selected or any custom iOS settings remain. | 1.0.7 build 13 or later |
| v6 | Adaptive Document is selected or an extension label remains, even with locked layers. | 1.0.6 or later |
| v5 | One or more layers are locked. | 1.0.6 or later |
| v4 | A layer is hidden or its transparent edges have been trimmed. | 1.0.4 or later |
| v3 | The project has app icon backups, even if you delete every layer. | 1.0.4 or later |
| v2 | The project uses DMG Installer, the new drive alignment, fitted app layers or an explicit **None** background. | 1.0.2 or later |
| v1 | All other projects. | Depends on the template. Earlier versions may lack that template. |

All layers in projects older than v4 start visible. To roll back from v4, show every layer, choose **Restore Original Bounds** for each trimmed layer and save a copy. If the project contains app icon backups, the copy still requires 1.0.4 or later.

To keep using 1.0.3, save a compatible copy before importing a Mac app. Deleting the imported layer does not remove its backup.

## Moving from the web prototype

Open your original PNG in the Mac app to continue working. Temporary previews, download links and session credentials from the web prototype have expired.
