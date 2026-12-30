# Icon Kiln documentation

[简体中文](README.md) · English · [Project home](../README_EN.md)

- The [user guide](USER_GUIDE_EN.md) covers layer editing, [app icons for iPhone and iPad](USER_GUIDE_EN.md#create-an-appicon-for-iphone-and-ipad), exports, app icon restoration and [project compatibility and rollback](USER_GUIDE_EN.md#project-compatibility-and-rollback).
- The [changelog](../CHANGELOG_EN.md) groups changes by release. The [development log](DEVELOPMENT_LOG_EN.md) links implementation commits, verification results and historical PRs.
- [Build and verification](BUILDING_EN.md) includes packaging commands and test fixtures. The [Apple icon experiments](../Experiments/AppleIcon/README.md) compare layered icon renders across tool versions.
- The [contributor guide](../CONTRIBUTING_EN.md) explains how to work from a fork, run tests and open a PR.
- The [design guide](DESIGN.md) covers layout, interaction and accessibility. The [development and release guidelines](../AGENTS.md) list checks by change type and describe the release process. These two documents and the Apple icon experiments are in Chinese.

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
│       └── readme-tree.yml                 # Checks both file trees, document links, image paths and anchors
├── Docs/                                   # Guides, design notes, development logs and screenshots
│   ├── Images/                             # Editor screenshots for the release overview
│   │   ├── EditorEn.jpg                    # iOS app icon example in the English editor
│   │   └── EditorZh.jpg                    # iOS app icon example in the Simplified Chinese editor
│   ├── BUILDING.md                         # Build, packaging and verification steps in Chinese
│   ├── BUILDING_EN.md                      # Build, packaging and verification steps in English
│   ├── DESIGN.md                           # Layout, interaction and accessibility guidelines for the editor
│   ├── DEVELOPMENT_LOG.md                  # Implementation, verification and past PRs in Chinese
│   ├── DEVELOPMENT_LOG_EN.md               # Implementation, verification and past PRs in English
│   ├── README.md                           # Documentation index and complete file tree in Chinese
│   ├── README_EN.md                        # Documentation index and complete file tree in English
│   ├── USER_GUIDE.md                       # Editing, export and project compatibility guide in Chinese
│   └── USER_GUIDE_EN.md                    # Editing, export and project compatibility guide in English
├── Experiments/                            # Reproducible engineering experiments
│   └── AppleIcon/                          # Layered icon generation, rendering and compilation with Apple tools
│       ├── IOSProbe/                       # iPhone and iPad sample for layered and static icons
│       │   └── IOSProbe.swift              # iOS sample app entry point
│       ├── IOSProbe.xcodeproj/             # iOS project built separately for each icon source
│       │   └── project.pbxproj             # iPhone and iPad build settings and icon name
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
│   ├── CheckDocs.mjs                       # Validates repository paths and anchors in Markdown and HTML links
│   ├── CheckDocs.test.mjs                  # Tests broken links, case, images, encoding and repeated headings
│   ├── CheckIOSExports.mjs                 # Decodes iOS exports and inspects compiled resources
│   ├── CheckIOSExports.sh                  # Builds separate iOS samples with layered and static icons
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
│   │   ├── IOSAppIconEditor.swift          # Configures iOS export and appearance previews for this document
│   │   ├── IOSIconGallery.swift            # Compares five iOS sample sizes on light and dark backgrounds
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
│       ├── Artwork.swift                   # Decodes artwork, preserves legacy color removal and composites layers
│       ├── BatchExport.swift               # Plans filenames, substitutes batch inputs, generates previews and archives results
│       ├── ClassicExport.swift             # Writes PNG, ICNS and standard iconset archives
│       ├── ExportFormat.swift              # Defines export formats and routes projects to the matching writer
│       ├── IOSAppIcon.swift                # Encodes unmasked iOS artwork and three asset catalog variants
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
│   │   ├── IOSAppIconTests.swift           # Checks iOS icon dimensions, alpha, brightness and catalog entries
│   │   ├── IOSPreviewTests.swift           # Checks Apple render platforms, appearances and Finder margins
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
├── CHANGELOG_EN.md                         # Release highlights and upgrade notes in English
├── CONTRIBUTING.md                         # Local checks and pull request instructions in Chinese
├── CONTRIBUTING_EN.md                      # Local checks and pull request instructions in English
├── LICENSE                                 # Full GPL-3.0-only license text
├── NOTICE.md                               # Artwork provenance and third-party dependency credits
├── package-lock.json                       # Pins dependency versions for the Node verification tools
├── package.json                            # Declares Node tool dependencies, the runtime requirement and npm test command
├── Package.swift                           # SwiftPM modules, executables, tests and deployment target
├── README.md                               # Downloads, installation and first steps in Chinese
└── README_EN.md                            # Downloads, installation and first steps in English
```

</details>
