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

Open **Icon Kiln → Settings…** (⌘,) to select System Default, 简体中文 or English. After changing the language, click **Restart Now** below the language setting, or reopen the app later. To continue editing your canvas, choose **Save and Restart…**. The saved project reopens in the selected language. **Check Now** checks this project’s latest public GitHub release. You can also enable **Check for updates at launch**, which is off by default. A newer version links to its release page for download. Editing and exporting work offline.

## Edit and save

1. Click **Open…** (⌘O) to select images or Mac applications (`.app`), or drag them from Finder onto the preview. The button reads **Add Layers…** while the canvas contains layers and returns to **Open…** when empty. Finder custom icons take precedence. For apps with a legacy icon file, Icon Kiln reads the original artwork inside the bundle to preserve transparent edges and omit the system-added gray rounded plate. Apps with a named asset catalog icon or no readable standalone artwork use their Finder appearance. Each app imports as a single 1024 × 1024 PNG layer. Saved projects retain those pixels if the source application moves. To replace a gray-backed snapshot in an older project, reimport the app as a new layer. Each image becomes a layer and retains its original artwork. PNGs and JPEGs may be up to 8 MiB and 16 million pixels each. Static SVGs have a 1 MiB limit and support basic shapes, paths, groups, transforms, and solid colors. Convert SVGs that use scripts, external resources, or unsupported features to PNG first.
2. The **Templates** browser starts with unmodified macOS artwork for an application, folder, document, system drive and external drive. After import the cards show your layers. New projects start with the folder. Use **Folder Layout** to switch its badge, tinted badge or cover. Select a layer to drag it on the canvas or adjust position, scale, and opacity with the sliders. When the image and frame have different aspect ratios, **Fill and Crop** fills the frame and crops the overflow. When their aspect ratios match, the checkbox is dimmed. Rest the pointer anywhere on that row to see why. The explanation disappears when the pointer leaves. **Remove Top-Left Color** removes opaque pixels matching the fully opaque top-left pixel. Use **Add Text…** to add text or emoji. The top row in the layer list is the frontmost layer.
3. Click the left half of the toolbar capsule to undo or the right half to redo. The keyboard shortcuts are ⌘Z and ⇧⌘Z. The editor keeps up to 12 undo steps. Save a project with ⇧⌘S and reopen it with ⌘O or drag it onto the preview. The version 1 `.iconkiln` file stores original assets, layer order, composition settings, and PNG size. A project holds up to 16 layers and 32 MiB of source images. **Clear Canvas** clears the canvas and its undo history. Save the project first if you want to resume later.
4. Choose a format and click **Export…** (⌘S). Every template previews and saves PNG at the selected size of 64, 128, 256, 512, or 1024 pixels. Switching to ICNS or iconset ZIP shows the largest image (1024 pixels) on the canvas. Both formats include 1× and 2× representations for 16, 32, 128, 256, and 512 points. The ZIP contains the standard filenames in `Icon.iconset/`. Switching back to PNG restores your last size.

**Application and folder previews.** Select **App Icon**, then choose an export format in the bottom bar. With a compatible Icon Composer in `/Applications`, compare macOS 26 and 27 in Default, Dark or Mono. Apple rendering starts automatically. Once the canvas contains a layer, use **Preview Appearance** below it to change the preview. PNG, ICNS and iconset ZIP capture the Apple render for the selected style and appearance. App Icon ZIP and Layer Assets ZIP use a 1024 × 1024 canvas. App Icon ZIP preserves one editable .icon design for all appearances, and Layer Assets ZIP also includes the original inputs. Changing the export format keeps the selected template. While you edit, the canvas and app thumbnail keep their last Apple render until the updated image is ready. A rendering error displays the reason and a **Retry** button. Any retained preview is identified as the previous result. Finder-style folders combine the current system’s folder image with your layers into a static export. A text or emoji layer works as a badge. Cover templates crop images to the frame. Old projects still open. Use this build to reopen projects saved with new template names.

For a first project, choose **Help → Icon Kiln Help**. You can also search for a control or format at the top of the Help menu and open a matching topic directly. **Make Your First Folder Icon** compares Badge, Tinted and Cover using the same sample image, then walks through exporting a PNG and saving an editable project. The Help menu also opens guides to layers and cropping, formats and sizes, layered app icons, batch export and Finder icons. Search the help window for a term such as “opacity” or “ICNS” to find matching instructions. Choose **Read Entire Topic** to see the surrounding steps. The guides and examples are available offline.

Click the question mark at the lower left of the editor or batch export panel for instructions. To apply an icon manually in Finder, open the exported PNG in Preview, select and copy the image, then select the target app, file, or folder in Finder. Press ⌘I, select the small icon at the top left of the Get Info window, and paste.

## Build from source

On a Mac with Xcode or a Swift 5.9+ macOS toolchain, run these commands from the repository root.

```sh
swift test
bash Scripts/PackageMacOS.sh
open "dist/macos/Icon Kiln.app"
```

The script builds the app for the host architecture, verifies its signature, and creates a ZIP. For independent checks, install Node.js 22.18 or later, run `npm ci` and `npm test`, then launch the app from the extracted ZIP.

**Verify classic formats.** Run `node Scripts/NewTestRun.mjs classic` and save the results in the directory it prints. Local runs are grouped by target release, for example `test-results/test-results-1.0.1/`. Open the [full-bleed photo](Experiments/AppleIcon/Samples/photo.png) and export the system document template at 256 px as `original.png`. Switch to the folder template, add a text layer, undo, redo, and export `edited.png`. Save the project, clear the canvas, and reopen the project. Export `restored.png`, `edited.icns`, and `edited.zip`. Run the check below to confirm the edit changes the image, project restoration preserves every pixel, and all ten representations agree across formats.

```sh
node Scripts/CheckClassicExports.mjs "/path/to/output-directory"
```

**Transparency and legacy projects.** Open the [archived transparent bands project](Tests/fixtures/alpha-bands-v1.iconkiln) in the packaged app and export at 128 px. Run `node Scripts/CheckNativePNG.mjs "/path/to/exports/alpha-128.png"` to verify 128 × 128 pixels and alpha samples of 0, 0, 128 and 255.

## Layered app icons

Import the [back](Experiments/AppleIcon/Samples/back.svg) and [front](Experiments/AppleIcon/Samples/front.svg) artwork in that order. Select the **App Icon** template, then choose **App Icon ZIP**. In the inspector, **Style** selects the macOS 26 or 27 preview style, **Background** sets the background color, and **Edge Padding (All Layers)** sets the margin on all sides for every layer. Enable **Tint Icon Layer** on the front layer, and save as `app-icon.zip`. Switch to **Layer Assets ZIP** and save as `icon-layers.zip`. Classic templates and transparent backgrounds apply to static exports. The Apple preview shows the system gradient and derived appearances. Switch **Preview Appearance** below the canvas to compare appearances.

Unzip the first archive and open `AppIcon.icon` in Icon Composer. Its single group lists layers front to back. Untransformed 1024-square SVGs stay vector. Text, other sizes, and layers with changes to geometry or opacity are rendered into individual transparent 1024 px PNGs. Layer tints and background color remain editable Composer properties. The second archive contains the corresponding assets, original inputs, and a `layers.json` manifest with the order and transforms.

Run `bash Scripts/CheckLayeredExports.sh "/path/to/exports"` at the repository root to check both sample archives, six renders, and an Xcode build. Open the icon in the generated project, change the front layer’s fill from Solid to Automatic, save, reopen, and repeat the [sample build](Experiments/AppleIcon/README.md#原生编辑与编译). See the [compatibility matrix](Experiments/AppleIcon/README.md#观察矩阵) for renderer generations and actual OS coverage.

## Batch export

Set up the canvas, layers, and export format, then press ⇧⌘B. Choose 1–32 images or Mac applications. Each input replaces the bottommost image layer, keeping its transforms and all other layers. An empty canvas gets one image layer. The queue runs one item at a time and retains up to 256 MiB of output. Duplicate names receive suffixes such as `-2` and `-3`. Cancel remaining work, retry individual or all unfinished items, or save completed outputs in a ZIP under `Icons/`. Repair a failed input at its original path before retrying. Closing the sheet releases temporary outputs. Save the canvas as a project to reuse the template later.

In the editor’s File menu, use **Add Layers…** (⌘O) to import layers or open a project, **Add Text Layer…** (⌥⌘N) to add text, and **Delete Selected Layer** (⌘⌫) to remove the selection. Undo a deletion with ⌘Z. File also offers Save Project (⇧⌘S), Export (⌘S) and Batch Export (⇧⌘B). In Edit, ⌥⌘↑ and ⌥⌘↓ select the previous or next layer, and ⌥⌘← and ⌥⌘→ nudge it by one canvas pixel. In the batch sheet, ⌘O selects inputs, Esc cancels a running queue or closes the sheet, and ⌘S saves successful outputs. Each row reports the output name, status, and any error for keyboard and VoiceOver users.

**Check partial failure and retry.** Select 256 px PNG and the folder template. Copy the transparent bands fixture to `logo.png`, the front SVG to `logo.svg`, and create a plain text file named `repair.png`. Process all three and save the successes as `partial.zip`. Replace the broken file with the bands fixture, retry and save `complete.zip`. Run `node Scripts/CheckBatchExports.mjs "/path/to/exports"` to verify filenames, dimensions and pixel stability across retry.

## Moving from the web prototype

Open your original PNG in the Mac app to continue working. Temporary previews, download links, and session credentials from the web prototype have expired.

## Repository structure

These paths ship with the source. Local packages are written to `dist/macos/` and verification runs to `test-results/`. From the repository root, run `npm ci` and `npm run check:readme` to repeat the CI check for both trees.

```text
icon-kiln/                                  # Icon Kiln repository root
├── .github/                                # GitHub automation configuration
│   └── workflows/                          # CI jobs for pull requests and main
│       ├── changelog.yml                   # Checks changelog entries and their pull request links
│       ├── macos.yml                       # Runs native tests and builds the macOS distribution
│       └── readme-tree.yml                 # Checks paths, descriptions and alignment in both README trees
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
│       │   ├── logo.png                    # Transparent logo fixture and source of the packaged app icon
│       │   └── photo.png                   # Full-bleed bowl photograph for crop and composition checks
│       ├── CheckRenders.mjs                # Decodes 18 renders to check alpha, layer order and generation differences
│       ├── Generate.ts                     # Builds three icon archives and sample projects from the baseline and inputs
│       ├── README.md                       # Experiment instructions, verified fields and compatibility matrix
│       └── Verify.sh                       # Renders appearances with ictool, builds samples and runs pixel checks
├── macos/                                  # Resources for assembling the native app bundle
│   └── Info.plist                          # Bundle identity, version, minimum OS and project file type declaration
├── Scripts/                                # Packaging, independent verification and changelog tools
│   ├── CheckBatchExports.mjs               # Compares archive names and output pixels before and after batch retry
│   ├── CheckChangelog.mjs                  # Validates changelog entries and links in pull request descriptions
│   ├── CheckChangelog.test.mjs             # Passing and failing cases for changelog format, paths and links
│   ├── CheckClassicExports.mjs             # Checks restored PNG pixels and ten ICNS and iconset representations
│   ├── CheckLayeredExports.sh              # Verifies layered archives, Apple renders and the compiled sample
│   ├── CheckMacOSPackage.sh                # Checks the ZIP checksum, signature, architecture and bundled resources
│   ├── CheckNativePNG.mjs                  # Decodes the 128 px transparency fixture and samples alpha
│   ├── CheckReadmeTree.mjs                 # Checks both trees against Git paths and validates descriptions and alignment
│   ├── CheckReadmeTree.test.mjs            # Exercises missing paths, bad nesting, empty descriptions and column errors
│   ├── NewTestRun.mjs                      # Creates a fresh run directory under the target release version
│   └── PackageMacOS.sh                     # Builds and ad hoc signs the app, then writes its ZIP and checksum
├── Sources/                                # Native app and shared image-processing sources
│   ├── IconKiln/                           # macOS editor interface and session state
│   │   ├── AppSettings.swift               # Language preferences, settings window and release checks
│   │   ├── BatchSession.swift              # Manages the batch queue, cancellation, retries and saving results
│   │   ├── BatchView.swift                 # Batch input selection, per-item status and save controls
│   │   ├── EditorSession.swift             # Coordinates imports, layer edits, previews, undo and saving
│   │   ├── FolderLayoutExamples.swift      # Renders three folder layouts for the guide using the local system icon
│   │   ├── HelpGuide.swift                 # Provides the Help menu, topic navigation and offline search window
│   │   ├── HelpMenuSearch.swift            # Connects the guide’s topics and steps to the macOS Help menu search
│   │   ├── HelpTopic.swift                 # Organizes bilingual steps and expected results by task
│   │   ├── IconKilnApp.swift               # App entry point, menus, editor canvas and inspector
│   │   └── TemplateBrowser.swift           # Displays selectable live artwork thumbnails
│   └── IconKilnCore/                       # Project, rendering and export code shared by the app and tests
│       ├── Resources/                      # Localized text shipped with the app
│       │   ├── en.lproj/                   # English resources
│       │   │   └── Localizable.strings     # English interface and status messages
│       │   └── zh-Hans.lproj/              # Simplified Chinese resources
│       │       └── Localizable.strings     # Simplified Chinese interface and status messages
│       ├── AppleIconPreview.swift          # Renders the current layered artwork with Icon Composer
│       ├── Artwork.swift                   # Decodes artwork, removes a solid background and composites layers
│       ├── BatchExport.swift               # Plans batch filenames, substitutes template inputs and archives outputs
│       ├── ClassicExport.swift             # Writes PNG, ICNS and standard iconset archives
│       ├── ExportFormat.swift              # Defines export formats and routes projects to the matching writer
│       ├── IconProject.swift               # Defines canvas and layers and validates, saves and restores projects
│       ├── LayeredExport.swift             # Writes Icon Composer packages and layered asset archives
│       ├── Localization.swift              # Loads translations from the app or SwiftPM resources
│       ├── PNGIcon.swift                   # Validates PNG input and renders icons at supported sizes
│       ├── StaticSVG.swift                 # Parses static SVGs and restricts elements, attributes and external references
│       ├── SystemIcon.swift                # Loads unmodified macOS template artwork
│       └── TemplateArtwork.swift           # Composites system icons and restores legacy template artwork
├── Tests/                                  # Native regression tests and their fixtures
│   ├── fixtures/                           # Fixed inputs for reproducible tests
│   │   ├── alpha-bands-v1.iconkiln         # Archived project for original-template compatibility
│   │   └── alpha-bands.png                 # PNG bands with transparent, translucent and opaque regions
│   └── IconKilnCoreTests/                  # XCTest suite for the shared image module
│       ├── BatchExportTests.swift          # Tests batch ordering, naming collisions, limits and partial retry
│       ├── IconProjectTests.swift          # Tests project round trips, imports, edits and small icon output
│       ├── LayeredExportTests.swift        # Checks transformed layers and original sources in layered archives
│       └── PNGIconTests.swift              # Tests transparency across sizes and rejects invalid or oversized inputs
├── .gitignore                              # Excludes local dependencies, builds and verification output
├── AGENTS.md                               # Contributor rules, milestones and acceptance criteria
├── CHANGELOG.md                            # Changes, verification and migration notes in Chinese
├── CHANGELOG_en.md                         # Changes, verification and migration notes in English
├── DESIGN.md                               # Layout, interaction and accessibility guidelines for the editor
├── LICENSE                                 # Full GPL-3.0-only license text
├── NOTICE.md                               # Artwork provenance and third-party dependency credits
├── package-lock.json                       # Pins dependency versions for the Node verification tools
├── package.json                            # Declares Node tool dependencies, the runtime requirement and npm test command
├── Package.swift                           # SwiftPM modules, executable, tests and deployment target
├── README.md                               # Installation, editing, export and build guide in Chinese
└── README_en.md                            # Installation, editing, export and build guide in English
```

## License and source

Distributed under [GPL-3.0-only](LICENSE). Each release includes corresponding source and build scripts from the same tag. See [NOTICE.md](NOTICE.md) for artwork and dependency credits. The source-build commands produce the app, ZIP and checksum for your architecture. Run `bash Scripts/CheckMacOSPackage.sh dist/macos` to verify the archived signature, architecture, version, icon and license files.
