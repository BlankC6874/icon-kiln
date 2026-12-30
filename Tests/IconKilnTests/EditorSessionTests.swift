import AppKit
@testable import IconKilnCore
import XCTest

@testable import IconKiln

final class EditorSessionTests: XCTestCase {
  func testIOSPreviewUsesTheSelectedSourceWithoutMixingRendersAndArtwork() {
    let system = Data([1]), raw = Data([2]), fallback = Data([3])
    let png = IOSOptions.Format.png
    for multiple in [false, true] {
      func image(_ source: IOSPreviewSource, current: Bool = true, asset: Data? = raw) -> Data? {
        source.image(apple: system, current: current, artwork: asset, fallback: fallback, multiple: multiple)
      }
      XCTAssertEqual(image(png.previewSource(.system)), system)
      XCTAssertEqual(image(png.previewSource(.system), asset: nil), system)
      XCTAssertEqual(image(png.previewSource(.artwork)), raw)
      XCTAssertEqual(image(.system, current: false), multiple ? nil : system)
      XCTAssertEqual(image(.artwork, asset: nil), multiple ? nil : fallback)
      XCTAssertEqual(image(IOSOptions.Format.composer.previewSource(.artwork)), system)
      XCTAssertEqual(image(IOSOptions.Format.catalog.previewSource(.system)), system)
      XCTAssertEqual(image(IOSOptions.Format.catalog.previewSource(.artwork)), raw)
      XCTAssertNil(IOSPreviewSource.system.image(
        apple: nil, current: false, artwork: raw, fallback: fallback, multiple: multiple))
    }
  }

  func testIOSCatalogPreviewWaitsForItsOwnAssetAndTracksTheSelectedAppearance() {
    var options = IOSOptions()
    options.appearance = .mono
    options.tint = 0.67
    options.format = .catalog
    let pending = IOSRenderRequest(options, asset: nil)
    XCTAssertFalse(pending.isReady)
    let bytes = Data([1])
    let standard = IOSRenderRequest(options, asset: bytes)
    XCTAssertTrue(standard.isReady)
    XCTAssertEqual(standard.appearance, .standard)
    XCTAssertEqual(standard.catalogAsset, bytes)
    XCTAssertNotEqual(standard, pending)

    options.variant = .dark
    let dark = IOSRenderRequest(options, asset: bytes)
    XCTAssertEqual(dark.appearance, .dark)
    XCTAssertEqual(dark.tint, 0)
    XCTAssertFalse(dark.canRetain(standard))
    XCTAssertTrue(dark.canRetain(IOSRenderRequest(options, asset: nil)))
    XCTAssertNotEqual(dark, IOSRenderRequest(options, asset: Data([2])))

    options.variant = .tinted
    let tinted = IOSRenderRequest(options, asset: bytes)
    XCTAssertEqual(tinted.appearance, .tinted)
    XCTAssertEqual(tinted.tint, options.tint)
    options.tint = 0.12
    XCTAssertNotEqual(tinted, IOSRenderRequest(options, asset: bytes))

    options.format = .png
    let png = IOSRenderRequest(options, asset: bytes)
    XCTAssertEqual(png.appearance, .standard)
    XCTAssertNil(png.catalogAsset)
    XCTAssertFalse(png.canRetain(standard))
    options.format = .composer
    let layered = IOSRenderRequest(options, asset: nil)
    XCTAssertTrue(layered.isReady)
    XCTAssertEqual(layered.appearance, .mono)
    XCTAssertNil(layered.catalogAsset)
  }

  @MainActor
  func testInvalidCatalogKeepsFullSizeEditingPreviewButCannotExport() async throws {
    let session = EditorSession()
    session.edit {
      $0.template = .application
      $0.size = 64
      $0.layers = [IconLayer(name: "Logo", content: .text("K"))]
      $0.hasAppBackground = false
      $0.ios.enabled = true
      $0.ios.format = .catalog
      $0.ios.variant = .dark
    }
    try await waitForPreview(session)
    let request = IOSExportRequest(revision: session.revision, options: session.ios)
    let snapshot = session.project
    do {
      _ = try await request.render(snapshot)
      XCTFail("A transparent default image must still block export")
    } catch let error as EditorError {
      XCTAssertFalse(error.localizedDescription.isEmpty)
    }
    let preview = try await request.editingPreview(snapshot)
    XCTAssertEqual(preview, try snapshot.render(edge: 1024, layeredPreview: true))
    XCTAssertFalse(session.canExportIOS(request, apple: nil, asset: nil))
    XCTAssertEqual(session.project.size, 64)
  }

  @MainActor
  func testIOSExportSwitchesPreserveMacSettingsAndClipboard() async throws {
    let session = EditorSession()
    session.edit {
      $0.template = .application
      $0.layers = [IconLayer(name: "Logo", content: .text("K"))]
      $0.exportFormat = .icns
      $0.appearance = .dark
      $0.generation = 26
    }
    try await waitForPreview(session)
    let saved = session.project
    let revision = session.revision
    let png = try IOSAppIcon.png(saved)
    let mac = try AppleIconPreview(png: png, version: "fixture")
    let ios = try AppleIconPreview(png: png, version: "fixture", isIOS: true)
    XCTAssertThrowsError(try ClassicExport.renderRepresentations(project: saved, applePreview: ios))
    session.ios.enabled = true
    session.ios.appearance = .tinted
    let layered = IOSExportRequest(revision: session.revision, options: session.ios)
    XCTAssertTrue(session.canExportIOS(layered, apple: nil, asset: nil))
    XCTAssertFalse(session.canCopyIcon(revision: revision, appleReady: true))
    XCTAssertFalse(session.canExport(revision: revision, appleReady: true))
    session.ios.format = .catalog
    session.ios.variant = .dark
    session.ios.adjustments.darkBrightness = 0.4
    let catalog = IOSExportRequest(revision: session.revision, options: session.ios)
    let dark = try await catalog.render(saved)
    XCTAssertEqual(dark, try IOSAppIcon.png(saved, variant: .dark, adjustments: session.ios.adjustments))
    XCTAssertFalse(session.canExportIOS(layered, apple: ios, asset: dark))
    XCTAssertFalse(session.canExportIOS(catalog, apple: mac, asset: dark))
    XCTAssertFalse(session.canExportIOS(catalog, apple: ios, asset: nil))
    XCTAssertTrue(session.canExportIOS(catalog, apple: ios, asset: dark))
    XCTAssertEqual(TemplateBrowser.composition(session.project), TemplateBrowser.composition(saved))
    XCTAssertGreaterThan(session.revision, revision)
    XCTAssertEqual(session.project.version, 7)
    XCTAssertEqual(session.project.appearance, .dark)
    XCTAssertEqual(session.project.generation, 26)
    session.ios.enabled = false
    XCTAssertFalse(session.canExportIOS(catalog, apple: ios, asset: dark))
    XCTAssertEqual(session.format, .icns)
    let board = NSPasteboard.withUniqueName()
    defer { board.releaseGlobally() }
    session.copyIcon(revision: session.revision, applePreview: ios, to: board)
    XCTAssertFalse(session.busy)
    XCTAssertNil(board.data(forType: .png))
    session.undo()
    XCTAssertTrue(session.targetsIOS)
    XCTAssertEqual(session.ios, catalog.options)
    session.redo()
    XCTAssertFalse(session.targetsIOS)
    XCTAssertEqual(session.ios.adjustments.darkBrightness, 0.4)
    session.ios = IOSOptions()
    XCTAssertEqual(session.project, saved)
    session.clear()
    XCTAssertEqual(session.ios, IOSOptions())
  }

  @MainActor
  func testIOSExportNamesStaleRequestsAndDocumentLifetime() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: root) }
    let session = EditorSession()
    session.edit {
      $0.template = .application
      $0.layers = [IconLayer(name: "I", content: .text("I"))]
    }
    try await waitForPreview(session)
    session.ios.enabled = true
    let stale = IOSExportRequest(revision: session.revision, options: session.ios)
    session.edit { $0.padding = 0.1 }
    try await waitForPreview(session)
    // Give the simulated render transparency so it cannot match the opaque export.
    let transparent = try IOSAppIcon.png(session.project, variant: .dark)
    let apple = try AppleIconPreview(png: transparent, version: "fixture", isIOS: true)
    let failed = root.appendingPathComponent("stale.zip")
    session.exportIOS(stale, apple: apple, asset: nil, to: failed)
    XCTAssertFalse(session.busy)
    XCTAssertFalse(FileManager.default.fileExists(atPath: failed.path))
    for (format, name) in [(IOSOptions.Format.composer, "app-icon.zip"), (.catalog, "app-icon-set.zip"),
                           (.png, "app-icon.png")] {
      session.ios.format = format
      let request = IOSExportRequest(revision: session.revision, options: session.ios)
      XCTAssertEqual(session.exportNames.ios(format), name)
      let url = root.appendingPathComponent(name)
      let asset = try await request.render(session.project)
      session.exportIOS(request, apple: format == .composer ? nil : apple, asset: asset, to: url)
      try await waitForFileOperation(session)
      XCTAssertEqual(session.exportedURL, url, session.status)
      XCTAssertTrue(session.hasUnsavedChanges)
      let written = try Data(contentsOf: url)
      if format == .png {
        XCTAssertNotEqual(apple.png, asset)
        XCTAssertEqual(written, asset)
      } else {
        XCTAssertTrue(written.starts(with: [0x50, 0x4b]))
      }
    }
    let url = root.appendingPathComponent("Logo.iconkiln")
    session.saveProject(to: url) { _ in }
    try await waitForFileOperation(session)
    XCTAssertEqual(try IconProject.open(url), session.project)
    XCTAssertEqual(session.exportNames.ios(.catalog), "Logo-app-icon-set.zip")
    session.ios.format = .catalog
    XCTAssertTrue(session.hasUnsavedChanges)
    XCTAssertTrue(session.needsSaveConfirmation)
    session.undo()
    XCTAssertFalse(session.hasUnsavedChanges)
    session.clear()
    XCTAssertEqual(session.ios, IOSOptions())
    session.load([url])
    try await waitForFileOperation(session)
    try await waitForPreview(session)
    XCTAssertTrue(session.targetsIOS)
    XCTAssertEqual(session.ios.format, .png)
    XCTAssertFalse(session.hasUnsavedChanges)
    XCTAssertTrue(HelpTopic.matches(for: "AppIcon.appiconset").contains { $0.topic == .application })
  }

  @MainActor
  func testIOSOptionsAreDocumentScopedAndUndoableAcrossReopening() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let session = EditorSession()
    session.edit {
      $0.template = .application
      $0.layers = [IconLayer(name: "Mark", content: .text("K"))]
      $0.exportFormat = .png
      $0.size = 128
    }
    try await waitForPreview(session)
    let mac = session.project
    let legacy = root.appendingPathComponent("old.iconkiln")
    try mac.save(to: legacy)
    let file = root.appendingPathComponent("saved.iconkiln")
    session.ios.enabled = true
    session.ios.generation = 26
    session.ios.appearance = .tinted
    session.ios.tint = 0.72
    session.ios.format = .catalog
    session.ios.variant = .tinted
    session.ios.adjustments.darkBrightness = -0.3
    session.ios.adjustments.tintedBrightness = 0.16
    let saved = session.project
    session.saveProject(to: file) { _ in }
    try await waitForFileOperation(session)
    for url in [legacy, file] {
      session.load([url])
      try await waitForFileOperation(session)
      try await waitForPreview(session)
      XCTAssertEqual(session.project, url == file ? saved : mac)
      XCTAssertEqual(session.targetsIOS, url == file)
      XCTAssertFalse(session.hasUnsavedChanges)
      XCTAssertFalse(session.canUndo)
    }
    session.groupEdits(true)
    session.ios.adjustments.tintedBrightness = 0.18
    session.ios.adjustments.tintedBrightness = 0.24
    session.groupEdits(false)
    XCTAssertTrue(session.needsSaveConfirmation)
    session.undo()
    XCTAssertEqual(session.project, saved)
    XCTAssertFalse(session.hasUnsavedChanges)
    session.ios.enabled = false
    XCTAssertEqual(session.project.size, 128)
    XCTAssertEqual(session.format, .png)
    XCTAssertEqual(session.project.version, 7)
    session.ios = IOSOptions()
    XCTAssertEqual(session.project, mac)
    session.undo()
    XCTAssertEqual(session.ios.tint, 0.72)
    XCTAssertFalse(session.targetsIOS)
    session.undo()
    XCTAssertEqual(session.project, saved)
    XCTAssertFalse(session.hasUnsavedChanges)
  }

  func testExportNamesPreferProjectThenBottomVisibleImage() {
    var project = IconProject()
    var hidden = IconLayer(name: "Hidden.png", content: .image(Data()))
    hidden.isVisible = false
    project.layers = [hidden, IconLayer(name: "Caption", content: .text("Private text"))]
    XCTAssertEqual(ExportNames(project: project, projectURL: nil).export(.png), "icon-256.png")
    project.layers.append(IconLayer(name: "标志.dark.SVG", content: .image(Data())))
    project.layers.append(IconLayer(name: "Top.png", content: .image(Data())))
    project.size = 128
    let names = ExportNames(project: project, projectURL: nil)
    XCTAssertEqual(names.project, "标志.dark.iconkiln")
    XCTAssertEqual(names.export(.png), "标志.dark-128.png")
    XCTAssertEqual(names.export(.icns), "标志.dark.icns")
    XCTAssertEqual(names.export(.iconset), "标志.dark-iconset.zip")
    XCTAssertEqual(names.export(.composer), "标志.dark-app-icon.zip")
    XCTAssertEqual(names.export(.materials), "标志.dark-layers.zip")
    XCTAssertEqual(names.batch, "标志.dark-batch.zip")
    let saved = ExportNames(project: project, projectURL: URL(fileURLWithPath: "/tmp/Work.v2.iconkiln"))
    XCTAssertEqual(saved.export(.png), "Work.v2-128.png")
    XCTAssertEqual(saved.project, "Work.v2.iconkiln")
  }

  func testExportSuggestionsStayInOneVisibleFilenameComponent() {
    var project = IconProject()
    project.layers = [IconLayer(name: "../..:Test/文件\nname.svg", content: .image(Data()))]
    let name = ExportNames(project: project, projectURL: nil).project
    XCTAssertEqual(name, "Test-文件-name.iconkiln")
    project.layers[0].name = String(repeating: "🪴", count: 100) + ".png"
    let zip = ExportNames(project: project, projectURL: nil).export(.composer)
    XCTAssertLessThan(zip.utf8.count, 255)
    XCTAssertTrue(zip.hasSuffix("-app-icon.zip"))
    project.layers[0].name = "."
    XCTAssertEqual(ExportNames(project: project, projectURL: nil).project, "Icon.iconkiln")
  }

  func testSnapToleranceIsInPointsAndLimitedOnTinyPreviews() {
    for edge in [32.0, 128.0, 824.0] {
      let delta = CGSize(width: 2, height: -6)
      let moved = CanvasDrag(origin: .zero, translation: delta, faceEdge: edge, option: false)
      XCTAssertTrue(moved.snapX)
      XCTAssertFalse(moved.snapY)
      XCTAssertEqual(moved.position, CGPoint(x: 0, y: -6 / edge))
      let free = CanvasDrag(origin: .zero, translation: delta, faceEdge: edge, option: true)
      XCTAssertFalse(free.snapX)
      XCTAssertEqual(free.position.x, 2 / edge)
    }
    let tiny = CanvasDrag(origin: .zero, translation: CGSize(width: 1, height: 30), faceEdge: 8, option: false)
    XCTAssertEqual(tiny.position, CGPoint(x: 0.125, y: 1))
  }

  @MainActor
  func testCenteringUsesTheRenderedFrameAndRetainsScale() async throws {
    let session = EditorSession()
    var layer = IconLayer(name: "Letter", content: .text("K"))
    layer.x = -0.2
    layer.y = 0.4
    layer.scale = 1.24
    session.edit {
      $0.layers = [layer]
      $0.template = .systemDisk
    }
    try await waitForPreview(session)
    XCTAssertEqual(session.layerCenter, CGPoint(x: 0.5, y: 458.0 / 1024))
    for action in Centering.allCases {
      session.editLayer(action.apply)
      XCTAssertEqual(session.layer?.x, action == .vertical ? layer.x : 0)
      XCTAssertEqual(session.layer?.y, action == .horizontal ? layer.y : 0)
      XCTAssertEqual(session.layer?.scale, layer.scale)
      session.undo()
      XCTAssertEqual(session.layer, layer)
    }
  }

  func testPercentageEntryRejectsInvalidOrOutOfRangeDrafts() {
    for invalid in ["", "  ", "10%%", "NaN", "1e2", "-1", "100.5", "101%", "1 2"] {
      XCTAssertNil(PercentageField.parse(invalid, range: 0...1))
    }
    XCTAssertEqual(PercentageField.parse(" −27 % ", range: -1...1), -0.27)
    XCTAssertEqual(PercentageField.parse("400%", range: 0.1...4), 4)
    XCTAssertEqual(PercentageField.parse("10", range: 0.1...4), 0.1)
    XCTAssertNil(PercentageField.parse("9", range: 0.1...4))
    XCTAssertNil(PercentageField.parse("41%", range: 0...0.4))
  }

  func testInspectorPercentagesUseTheActualAdjustmentValue() {
    for language in ["zh-Hans", "en"] {
      let locale = Locale(identifier: language)
      for (value, expected) in [
        (1.0, "100%"), (1.195, "120%"), (4.0, "400%"), (0.1, "10%"),
        (-0.25, "-25%"), (0.0, "0%"), (0.4, "40%"), (0.75, "75%"),
      ] {
        XCTAssertEqual(adjustmentPercentage(value, locale: locale), expected, "\(language) at \(value)")
      }
    }
  }

  @MainActor
  func testTrimIsOneReversibleEditAndDoesNotOverwriteNewerArtwork() async throws {
    let session = EditorSession()
    let sample = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("Experiments/AppleIcon/Samples/front.svg")
    session.load([sample])
    try await waitForFileOperation(session)
    try await waitForPreview(session)
    let original = session.project
    let before = try XCTUnwrap(session.preview)
    session.toggleTransparencyTrim()
    try await waitForFileOperation(session)
    try await waitForPreview(session)
    XCTAssertNotNil(session.layer?.trimmedBounds)
    XCTAssertEqual(session.layer?.content, original.layers.first?.content)
    XCTAssertNotEqual(session.preview, before)
    let cropped = session.project
    session.undo()
    XCTAssertEqual(session.project, original)
    session.redo()
    XCTAssertEqual(session.project, cropped)
    session.toggleTransparencyTrim()
    XCTAssertEqual(session.project, original)
    try await waitForPreview(session)
    XCTAssertEqual(session.preview, before)
    session.toggleTransparencyTrim()
    session.editLayer { $0.name = "Newer edit" }
    try await waitForFileOperation(session)
    XCTAssertEqual(session.layer?.name, "Newer edit")
    XCTAssertNil(session.layer?.trimmedBounds)
  }

  @MainActor
  func testLockBlocksLayerEditsAndReorderingWithoutConsumingUndo() async throws {
    let session = EditorSession()
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    let back = IconLayer(name: "Back", content: .text("B"))
    var image = try IconLayer.importing(fixture)
    image.scale = 1.3
    let front = IconLayer(name: "Front", content: .text("F"))
    session.edit { $0.layers = [back, image, front] }
    let original = session.project
    session.toggleLock(of: image.id)
    XCTAssertEqual(session.selected, front.id)
    XCTAssertFalse(session.canMove(-1))
    session.move(-1)
    session.selected = image.id
    let fixed = session.project
    XCTAssertEqual(fixed.version, 5)
    XCTAssertEqual(TemplateBrowser.composition(original), TemplateBrowser.composition(fixed))
    let revision = session.revision
    XCTAssertFalse(session.canEditLayer)
    XCTAssertFalse(session.canResetTransform)
    XCTAssertNil(session.selectedImageIndex)
    session.editLayer { $0.x = 0.2 }
    session.resetTransform()
    session.toggleVisibility(of: image.id)
    session.toggleTransparencyTrim()
    session.rename(image.id, to: "Other")
    session.replaceSelectedImage(with: fixture)
    session.deleteSelectedLayer()
    session.move(1)
    for (source, target) in [(image, back), (front, image), (back, front)] {
      let drag = LayerDrag(document: session.documentID, revision: revision, layer: source.id)
      session.move(drag, onto: target.id)
    }
    XCTAssertFalse(session.busy)
    XCTAssertEqual(session.project, fixed)
    XCTAssertEqual(session.revision, revision)
    session.undo()
    XCTAssertEqual(session.project, original)
    XCTAssertEqual(session.selected, front.id)
    session.redo()
    XCTAssertEqual(session.layer?.isLocked, true)
    session.duplicateSelectedLayer()
    XCTAssertEqual(session.layer?.isLocked, false)
    XCTAssertEqual(session.layer?.content, image.content)
    XCTAssertTrue(session.project.layers[1].isLocked)
    session.undo()
    session.toggleLock(of: image.id)
    XCTAssertEqual(session.project, original)
    XCTAssertTrue(session.canMove(1))
    XCTAssertTrue(session.canEditLayer)
    session.toggleLock(of: back.id)
    session.selected = back.id
    session.editLayer { $0.content = .text("Changed") }
    XCTAssertEqual(session.layer?.content, back.content)
    session.edit { $0.padding = 0.2 }
    try await waitForPreview(session)
    XCTAssertEqual(session.project.padding, 0.2)
    XCTAssertEqual(session.preview, try session.project.render(edge: session.project.size))
  }

  @MainActor
  func testLayerManagementKeepsSelectionIdentityAndIndependentEdits() async throws {
    let session = EditorSession()
    let a = IconLayer(name: "A", content: .text("A"))
    let b = IconLayer(name: "B", content: .text("B"))
    session.edit { $0.layers = [a, b] }
    session.selected = a.id
    session.duplicateSelectedLayer()
    let copy = try XCTUnwrap(session.layer)
    XCTAssertNotEqual(copy.id, a.id)
    XCTAssertEqual(session.project.layers, [a, copy, b])
    session.undo()
    XCTAssertEqual(session.layer, a)
    session.redo()
    XCTAssertEqual(session.layer, copy)
    let revision = session.revision
    for invalid in ["  ", "a\nb", String(repeating: "字", count: 342)] {
      session.rename(copy.id, to: invalid)
    }
    XCTAssertEqual(session.revision, revision)
    session.rename(copy.id, to: "  标题  ")
    XCTAssertEqual(session.layer?.name, "标题")
    XCTAssertEqual(session.layer?.content, .text("A"))
    session.undo()
    XCTAssertEqual(session.layer, copy)
    session.redo()
    session.toggleVisibility(of: a.id)
    session.toggleVisibility(of: b.id)
    XCTAssertEqual(session.selected, copy.id)
    try await waitForPreview(session)
    let previous = session.revision
    session.toggleVisibility(of: copy.id)
    XCTAssertFalse(session.ready)
    XCTAssertNil(session.preview)
    XCTAssertFalse(session.canExport(revision: previous, appleReady: true))
    XCTAssertFalse(session.canCopyIcon(revision: session.revision, appleReady: true))
    XCTAssertTrue(session.needsSaveConfirmation)
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".iconkiln")
    defer { try? FileManager.default.removeItem(at: file) }
    session.saveProject(to: file) { _ in }
    try await waitForFileOperation(session)
    XCTAssertFalse(session.hasUnsavedChanges)
    let saved = session.project
    session.clear()
    session.load([file])
    try await waitForFileOperation(session)
    XCTAssertEqual(session.project, saved)
    session.toggleVisibility(of: copy.id)
    try await waitForPreview(session)
    XCTAssertEqual(session.preview, try session.project.render(edge: saved.size))
    session.undo()
    XCTAssertNil(session.preview)
    XCTAssertFalse(session.hasUnsavedChanges)
    session.redo()
    XCTAssertTrue(session.project.hasVisibleLayers)
    for _ in 3..<IconProject.layerLimit { session.duplicateSelectedLayer() }
    let full = session.project
    XCTAssertEqual(full.layers.count, 16)
    XCTAssertFalse(session.canDuplicate)
    session.duplicateSelectedLayer()
    XCTAssertEqual(session.project, full)
  }

  @MainActor
  func testFixedPNGPreviewMatchesEveryMacTemplateAtActualPixels() async throws {
    let session = EditorSession()
    XCTAssertNil(session.project.exportFormat)
    XCTAssertEqual(session.fixedPNGPreviewEdge(displayScale: 2, enabled: true), CGFloat(session.project.size) / 2)
    for template in IconTemplate.allCases {
      session.selectTemplate(template)
      for format in session.project.availableFormats {
        session.format = format
        for size in PNGIcon.sizes {
          session.edit { $0.size = size }
          let revision = session.revision
          for scale: CGFloat in [1, 2] {
            XCTAssertNil(session.fixedPNGPreviewEdge(displayScale: scale, enabled: false))
            let edge = session.fixedPNGPreviewEdge(displayScale: scale, enabled: true)
            if format == .png {
              let canvas = try XCTUnwrap(edge)
              XCTAssertEqual(canvas * scale, CGFloat(size), "\(template) at \(scale)×")
              let face = template == .application ? size - 2 * (size * 100 / 1024) : size
              XCTAssertEqual(session.layerDragEdge(canvasEdge: canvas) * scale, CGFloat(face))
            } else {
              XCTAssertNil(edge, "\(template) / \(format)")
            }
          }
          XCTAssertEqual(session.revision, revision)
        }
      }
    }
  }

  @MainActor
  func testFixedPNGPreviewFollowsTheActivePlatformWithoutReusingMacSize() throws {
    let session = EditorSession()
    session.selectTemplate(.application)
    session.edit { $0.size = 64 }
    for macFormat in [ExportFormat.png, .icns, .composer] {
      session.format = macFormat
      session.ios.enabled = true
      for format in IOSOptions.Format.allCases {
        session.ios.format = format
        for scale: CGFloat in [1, 2] {
          XCTAssertNil(session.fixedPNGPreviewEdge(displayScale: scale, enabled: false))
          let edge = session.fixedPNGPreviewEdge(displayScale: scale, enabled: true)
          if format == .png {
            let canvas = try XCTUnwrap(edge)
            XCTAssertEqual(canvas * scale, 1024)
            // Scrolling a large image doesn't change the distance represented by 128 pixels.
            let movement = CanvasDrag(origin: .zero, translation: CGSize(width: 128 / scale, height: 0),
              faceEdge: session.layerDragEdge(canvasEdge: canvas), option: true)
            XCTAssertEqual(movement.position.x, 0.125)
          } else {
            XCTAssertNil(edge)
          }
          // In fit mode the whole displayed face remains editable, with no Finder inset.
          XCTAssertEqual(session.layerDragEdge(canvasEdge: 240), 240)
        }
      }
      session.ios.enabled = false
      XCTAssertEqual(session.fixedPNGPreviewEdge(displayScale: 2, enabled: true), macFormat == .png ? 32 : nil)
      XCTAssertEqual(session.project.size, 64)
      XCTAssertEqual(session.format, macFormat)
    }
  }

  @MainActor
  func testImagePastePreservesTransparencyHistoryAndPortableProjects() async throws {
    let board = NSPasteboard.withUniqueName()
    defer { board.releaseGlobally() }
    let session = EditorSession()
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    let png = try Data(contentsOf: fixture)
    let rep = try XCTUnwrap(NSBitmapImageRep(data: png))
    let tiff = try XCTUnwrap(rep.tiffRepresentation)
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".iconkiln")
    defer { try? FileManager.default.removeItem(at: file) }

    session.edit { $0.template = .original }
    let empty = session.project
    for type in [NSPasteboard.PasteboardType.png, .tiff] {
      board.clearContents()
      board.setData(tiff, forType: .tiff)
      if type == .png { board.setData(png, forType: .png) }
      let change = board.changeCount
      session.pasteImage(from: board)
      try await waitForFileOperation(session)
      XCTAssertEqual(board.changeCount, change)
      XCTAssertEqual(session.project.layers.count, 1)
      guard case .image(let stored) = session.layer?.content else { return XCTFail(session.status) }
      XCTAssertTrue(stored.starts(with: [0x89, 0x50, 0x4e, 0x47]))
      if type == .png { XCTAssertEqual(stored, png) }
      let pasted = session.project
      try pasted.save(to: file)
      XCTAssertEqual(try IconProject.open(file), pasted)
      var direct = empty
      try direct.importArtwork(from: fixture)
      XCTAssertEqual(try direct.render(edge: 128), try pasted.render(edge: 128))
      session.undo()
      XCTAssertEqual(session.project, empty)
      session.redo()
      XCTAssertEqual(session.project, pasted)
      session.undo()
    }
  }

  @MainActor
  func testPasteRejectsUnsupportedOversizedAndStaleImages() async throws {
    let board = NSPasteboard.withUniqueName()
    defer { board.releaseGlobally() }
    let session = EditorSession()
    for (type, bytes) in [(NSPasteboard.PasteboardType.string, Data("file:///example.png".utf8)),
                          (.tiff, Data([1, 2])), (.png, Data(repeating: 0, count: PNGIcon.maxBytes + 1)),
                          (.init("public.svg-image"), Data("<svg><script/></svg>".utf8))] {
      board.clearContents()
      board.setData(bytes, forType: type)
      session.pasteImage(from: board)
      try await waitForFileOperation(session)
      XCTAssertFalse(session.status.isEmpty)
      XCTAssertFalse(session.canUndo)
      XCTAssertTrue(session.project.layers.isEmpty)
    }
    let sample = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fixtures/alpha-bands.png")
    let bitmap = try XCTUnwrap(NSBitmapImageRep(data: Data(contentsOf: sample)))
    let jpeg = try XCTUnwrap(bitmap.representation(using: .jpeg, properties: [:]))
    board.clearContents()
    board.setData(jpeg, forType: .init("public.jpeg"))
    session.pasteImage(from: board)
    try await waitForFileOperation(session)
    XCTAssertEqual(session.layer?.content, .image(jpeg))
    session.undo()
    let svg = Data(#"<svg width="16" height="16"><rect width="16" height="16"/></svg>"#.utf8)
    board.clearContents()
    board.setData(svg, forType: .init("public.svg-image"))
    session.pasteImage(from: board)
    session.edit { $0.padding = 0.2 }
    try await waitForFileOperation(session)
    XCTAssertTrue(session.project.layers.isEmpty)
    session.pasteImage(from: board)
    try await waitForFileOperation(session)
    XCTAssertEqual(session.layer?.content, .image(svg))
    session.edit { project in
      while project.layers.count < IconProject.layerLimit {
        project.layers.append(IconLayer(name: "K", content: .text("K")))
      }
    }
    let revision = session.revision
    session.pasteImage(from: board)
    XCTAssertEqual(session.revision, revision)
    XCTAssertFalse(session.busy)
  }

  @MainActor
  func testCopyIconUsesFullResolutionWithoutEditingProjectOrClobberingNewerCopies() async throws {
    let board = NSPasteboard.withUniqueName()
    defer { board.releaseGlobally() }
    let session = EditorSession()
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands-v1.iconkiln")
    session.load([fixture])
    try await waitForFileOperation(session)
    session.edit { $0.size = 64 }
    try await waitForPreview(session)
    let saved = session.project
    let revision = session.revision
    session.copyIcon(revision: revision, applePreview: nil, to: board)
    try await waitForFileOperation(session)
    let expected = try saved.render(edge: 1024)
    XCTAssertEqual(board.data(forType: .png), expected)
    let tiff = try XCTUnwrap(NSBitmapImageRep(data: XCTUnwrap(board.data(forType: .tiff))))
    XCTAssertTrue(tiff.hasAlpha)
    XCTAssertEqual(tiff.pixelsWide, 1024)
    XCTAssertEqual(tiff.pixelsHigh, 1024)
    XCTAssertEqual(session.project, saved)
    XCTAssertEqual(session.revision, revision)
    session.copyIcon(revision: revision, applePreview: nil, to: board)
    board.clearContents()
    board.setString("newer", forType: .string)
    try await waitForFileOperation(session)
    XCTAssertEqual(board.string(forType: .string), "newer")
    session.copyIcon(revision: revision, applePreview: nil, to: board)
    session.edit { $0.padding = 0.2 }
    try await waitForFileOperation(session)
    try await waitForPreview(session)
    session.copyIcon(revision: revision, applePreview: nil, to: board)
    XCTAssertEqual(board.string(forType: .string), "newer")
    session.selectTemplate(.application)
    session.format = .composer
    try await waitForPreview(session)
    XCTAssertTrue(session.canExport(revision: session.revision, appleReady: false))
    XCTAssertFalse(session.canCopyIcon(revision: session.revision, appleReady: false))
    let apple = try AppleIconPreview(png: expected, version: "fixture")
    session.copyIcon(revision: session.revision, applePreview: apple, to: board)
    try await waitForFileOperation(session)
    XCTAssertEqual(board.data(forType: .png), apple.png)
  }

  @MainActor
  private func waitForPreview(_ session: EditorSession) async throws {
    let deadline = ContinuousClock.now + .seconds(10)
    while !session.ready && ContinuousClock.now < deadline {
      try await Task.sleep(for: .milliseconds(10))
    }
    XCTAssertTrue(session.ready, session.status)
  }

  @MainActor
  func testOnlySuccessfulCurrentExportOffersFinderAndKeepsEditsUnsaved() async throws {
    let session = EditorSession()
    session.edit {
      $0.template = .original
      $0.layers = [IconLayer(name: "Logo", content: .text("K"))]
    }
    try await waitForPreview(session)
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let url = root.appendingPathComponent("Logo.png")
    session.export(to: url, revision: session.revision, applePreview: nil)
    try await waitForFileOperation(session)
    XCTAssertEqual(session.exportedURL, url)
    XCTAssertTrue(session.needsSaveConfirmation)
    XCTAssertEqual(try Data(contentsOf: url), session.preview)
    session.export(to: root.appendingPathComponent("missing/Logo.png"), revision: session.revision, applePreview: nil)
    try await waitForFileOperation(session)
    XCTAssertNil(session.exportedURL)
    session.export(to: url, revision: session.revision, applePreview: nil)
    session.edit { $0.padding = 0.2 }
    try await waitForFileOperation(session)
    XCTAssertNil(session.exportedURL)
    try await waitForPreview(session)
    session.export(to: url, revision: session.revision, applePreview: nil)
    try await waitForFileOperation(session)
    XCTAssertEqual(session.exportedURL, url)
    session.clear()
    XCTAssertNil(session.exportedURL)
  }

  @MainActor
  func testRapidEditsCannotExportStaleCanvasOrAppleAppearance() async throws {
    let session = EditorSession()
    session.edit {
      $0.template = .original
      $0.layers = [IconLayer(name: "Logo", content: .text("K"))]
    }
    try await waitForPreview(session)
    let original = session.revision
    XCTAssertTrue(session.canExport(revision: original, appleReady: false))
    for index in 0..<60 {
      session.edit {
        $0.size = index.isMultiple(of: 2) ? 64 : 128
        $0.padding = Double(index % 15) / 100
      }
      if index.isMultiple(of: 3) { session.undo(); session.redo() }
    }
    XCTAssertFalse(session.canExport(revision: original, appleReady: true))
    try await waitForPreview(session)
    XCTAssertEqual(session.preview, try session.project.render(edge: 128))
    session.selectTemplate(.application)
    session.format = .icns
    let oldAppearance = session.revision
    session.edit { $0.appearance = .dark }
    try await waitForPreview(session)
    XCTAssertFalse(session.canExport(revision: oldAppearance, appleReady: true))
    XCTAssertFalse(session.canExport(revision: session.revision, appleReady: false))
    XCTAssertTrue(session.canExport(revision: session.revision, appleReady: true))
    for format in [ExportFormat.composer, .materials] {
      session.format = format
      try await waitForPreview(session)
      XCTAssertTrue(session.canExport(revision: session.revision, appleReady: false))
    }
  }

  @MainActor
  private func waitForFileOperation(_ session: EditorSession) async throws {
    let deadline = ContinuousClock.now + .seconds(10)
    while session.busy && ContinuousClock.now < deadline {
      try await Task.sleep(for: .milliseconds(10))
    }
    XCTAssertFalse(session.busy, "The file operation should have finished")
  }

  @MainActor
  func testResetOnlyCentersAndRescalesTheSelectedImageOrTextInOneEdit() async throws {
    let session = EditorSession()
    XCTAssertFalse(session.canResetTransform)
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fixtures/alpha-bands.png")
    let image = try IconLayer.importing(fixture)
    let text = IconLayer(name: "Label", content: .text("K"))
    session.edit { project in
      project.padding = 0.15
      project.layers = [image, text]
      for i in project.layers.indices {
        project.layers[i].scale = 1.5
        project.layers[i].x = -0.2
        project.layers[i].y = 0.23
        project.layers[i].opacity = 0.6
        project.layers[i].composerTint = Ink(14, 20, 233)
      }
      project.layers[0].fillFrame = true
      project.layers[0].removeBackground = true
    }
    for index in session.project.layers.indices {
      let original = session.project
      let id = original.layers[index].id
      session.selected = id
      XCTAssertTrue(session.canResetTransform)
      var expected = original
      expected.layers[index].x = 0
      expected.layers[index].y = 0
      expected.layers[index].scale = 1
      session.resetTransform()
      XCTAssertEqual(session.project, expected)
      XCTAssertEqual(session.selected, id)
      XCTAssertFalse(session.canResetTransform)
      let revision = session.revision
      session.resetTransform()
      XCTAssertEqual(session.revision, revision)
      session.undo()
      XCTAssertEqual(session.project, original)
      session.redo()
      XCTAssertEqual(session.project, expected)
      try await waitForPreview(session)
      XCTAssertEqual(session.preview, try expected.render(edge: expected.size))
    }
    session.editLayer { $0.x = 1.0 / 1024 }
    XCTAssertTrue(session.canResetTransform)
    session.resetTransform()
    XCTAssertEqual(session.layer?.x, 0)
  }

  @MainActor
  func testReplaceSelectedImageAtLayerLimitPreservesCompositionAndUndo() async throws {
    let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().deletingLastPathComponent()
    let source = try IconLayer.importing(root.appendingPathComponent("Tests/fixtures/alpha-bands.png"))
    let artwork = root.appendingPathComponent("Experiments/AppleIcon/Samples/front.svg")
    let background = try IconLayer.importing(root.appendingPathComponent("Experiments/AppleIcon/Samples/back.svg"))
    let session = EditorSession()
    session.edit {
      $0.layers = [background, source] + (2..<IconProject.layerLimit).map { _ in
        IconLayer(name: "K", content: .text("K"))
      }
      $0.layers[1].scale = 0.8
      $0.layers[1].x = 0.1
      $0.layers[1].y = -0.15
      $0.layers[1].opacity = 0.75
      $0.layers[1].fillFrame = true
      $0.layers[1].removeBackground = true
      $0.layers[1].composerTint = Ink(40, 100, 80)
    }
    session.selected = source.id
    try await waitForPreview(session)
    XCTAssertEqual(session.cropAvailability[source.id], true)
    let original = session.project
    var expected = original
    expected.layers[1].content = .image(try Data(contentsOf: artwork))
    expected.layers[1].name = "front.svg"
    expected.layers[1].removeBackground = false
    session.replaceSelectedImage(with: artwork)
    try await waitForFileOperation(session)
    try await waitForPreview(session)
    XCTAssertEqual(session.project, expected)
    XCTAssertEqual(session.selected, source.id)
    XCTAssertEqual(session.cropAvailability[source.id], false)
    XCTAssertEqual(session.preview, try expected.render(edge: expected.size))
    session.undo()
    XCTAssertEqual(session.project, original)
    session.redo()
    XCTAssertEqual(session.project, expected)
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    try session.project.save(to: file)
    XCTAssertEqual(try IconProject.open(file), expected)
  }

  @MainActor
  func testBackupSurvivesReplacingDeletingAndSavingTheLastLayer() async throws {
    let app = URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app")
    let png = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fixtures/alpha-bands.png")
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".iconkiln")
    defer { try? FileManager.default.removeItem(at: file) }
    let session = EditorSession()
    session.load([png])
    try await waitForFileOperation(session)
    session.replaceSelectedImage(with: app)
    try await waitForFileOperation(session)
    let backup = try XCTUnwrap(session.project.appIconBackups.first)
    XCTAssertEqual(session.layer?.content, .image(backup.png))
    session.replaceSelectedImage(with: png)
    try await waitForFileOperation(session)
    XCTAssertEqual(session.project.appIconBackups, [backup])
    XCTAssertEqual(session.layer?.name, png.lastPathComponent)
    session.deleteSelectedLayer()
    XCTAssertTrue(session.project.layers.isEmpty)
    XCTAssertTrue(session.hasProjectContent)
    XCTAssertTrue(session.needsSaveConfirmation)
    session.undo()
    XCTAssertEqual(session.project.appIconBackups, [backup])
    session.redo()
    session.saveProject(to: file) { _ in }
    try await waitForFileOperation(session)
    XCTAssertFalse(session.needsSaveConfirmation)
    session.clear()
    XCTAssertFalse(session.hasProjectContent)
    session.load([file])
    try await waitForFileOperation(session)
    XCTAssertTrue(session.hasProjectContent)
    XCTAssertTrue(session.project.layers.isEmpty)
    XCTAssertEqual(session.project.appIconBackups, [backup])
    XCTAssertFalse(session.canExport(revision: session.revision, appleReady: true))
    session.load([app])
    try await waitForFileOperation(session)
    XCTAssertEqual(session.project.layers.count, 1)
    XCTAssertEqual(session.project.appIconBackups, [backup])
    XCTAssertEqual(session.project.version, 3)
  }

  @MainActor
  func testAppIconBackupsAreTransactionalForMultiFileImports() async throws {
    let session = EditorSession()
    let app = URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app")
    let missing = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".png")
    session.load([app, missing])
    try await waitForFileOperation(session)
    XCTAssertFalse(session.hasProjectContent)
    XCTAssertFalse(session.canUndo)
    session.load([app])
    try await waitForFileOperation(session)
    XCTAssertEqual(session.project.appIconBackups.count, 1)
    XCTAssertEqual(session.project.appIconBackups.first?.name, "Finder.app")
    session.undo()
    XCTAssertFalse(session.hasProjectContent)
    session.redo()
    XCTAssertEqual(session.project.appIconBackups.count, 1)
  }

  @MainActor
  func testReplacingAFittedLayerReevaluatesProjectCompatibility() async throws {
    let session = EditorSession()
    let app = URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app")
    let png = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fixtures/alpha-bands.png")
    let fitted = try IconLayer.importing(app, fitAppIcons: true)
    session.edit {
      $0.template = .application
      $0.layers = [fitted]
    }
    XCTAssertNotNil(session.layer?.appIconBounds)
    XCTAssertEqual(session.project.version, 2)
    session.replaceSelectedImage(with: png)
    try await waitForFileOperation(session)
    XCTAssertNil(session.layer?.appIconBounds)
    XCTAssertEqual(session.project.version, 1)
    session.undo()
    XCTAssertEqual(session.layer, fitted)
    XCTAssertEqual(session.project.version, 2)
    session.edit { $0.hasAppBackground = false }
    session.replaceSelectedImage(with: png)
    try await waitForFileOperation(session)
    XCTAssertNil(session.layer?.appIconBounds)
    XCTAssertFalse(session.project.hasAppBackground)
    XCTAssertEqual(session.project.version, 2)
  }

  @MainActor
  func testFailedOrStaleReplacementKeepsTheCurrentProject() async throws {
    let fixtures = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures")
    let image = fixtures.appendingPathComponent("alpha-bands.png")
    let source = try IconLayer.importing(image)
    let session = EditorSession()
    XCTAssertNil(session.selectedImageIndex)
    session.edit { $0.layers = [source, IconLayer(name: "K", content: .text("K"))] }
    XCTAssertNil(session.selectedImageIndex)
    session.replaceSelectedImage(with: image)
    XCTAssertFalse(session.busy)
    session.selected = source.id
    session.editLayer { $0.x = 0.3 }
    session.undo()
    try await waitForPreview(session)
    let original = session.project
    let preview = session.preview
    let revision = session.revision
    session.replaceSelectedImage(with: fixtures.appendingPathComponent("alpha-bands-v1.iconkiln"))
    try await waitForFileOperation(session)
    XCTAssertFalse(session.status.isEmpty)
    XCTAssertEqual(session.project, original)
    XCTAssertEqual(session.preview, preview)
    XCTAssertEqual(session.revision, revision)
    XCTAssertEqual(session.selected, source.id)
    XCTAssertTrue(session.canRedo)
    session.redo()
    XCTAssertEqual(session.layer?.x, 0.3)

    let artwork = fixtures.deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("Experiments/AppleIcon/Samples/front.svg")
    session.replaceSelectedImage(with: artwork)
    session.editLayer { $0.y = 0.4 }
    try await waitForFileOperation(session)
    XCTAssertEqual(session.layer?.content, source.content)
    XCTAssertEqual(session.layer?.y, 0.4)
  }

  func testSizePreviewsMatchIconsetMembersForEveryTemplateStyle() async throws {
    var project = IconProject()
    project.size = 64
    project.template = .original
    project.layers = [IconLayer(name: "K", content: .text("K"))]
    let master = try AppleIconPreview(png: project.render(edge: 1024), version: "fixture")
    let files = ["icon_16x16", "icon_32x32", "icon_32x32@2x", "icon_128x128", "icon_256x256"]
    for template in TemplateFamily.allCases.flatMap(\.styles) {
      project.template = template
      project.exportFormat = template == .application ? .composer : .iconset
      let preview = try await MultiSizePreview.render(project, apple: master)
      let names: [String]
      if template == .adaptiveDocument {
        XCTAssertEqual(preview.map(\.edge), [16, 32, 32, 64, 128, 256, 256, 512, 512, 1024])
        XCTAssertEqual(Set(preview.map(\.caption)).count, 10)
        names = [16, 32, 128, 256, 512].flatMap { ["icon_\($0)x\($0)", "icon_\($0)x\($0)@2x"] }
      } else {
        XCTAssertEqual(preview.map(\.edge), [16, 32, 64, 128, 256])
        names = files
      }

      let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
      try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
      defer { try? FileManager.default.removeItem(at: directory) }
      let archive = directory.appendingPathComponent("icons.zip")
      try ExportFormat.iconset.write(project: project, applePreview: master, to: archive)
      let unzip = Process()
      unzip.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
      unzip.arguments = ["-q", archive.path, "-d", directory.path]
      try unzip.run()
      unzip.waitUntilExit()
      XCTAssertEqual(unzip.terminationStatus, 0)
      for (tile, file) in zip(preview, names) {
        let member = directory.appendingPathComponent("Icon.iconset/" + file + ".png")
        XCTAssertEqual(tile.png, try Data(contentsOf: member), "\(template) / \(tile.edge) px")
      }
    }
  }

  @MainActor
  func testAdaptiveDocumentLabelHistoryFormatsAndClipboard() async throws {
    let session = EditorSession()
    session.selectTemplate(.systemDocument)
    session.selectTemplate(.adaptiveDocument)
    XCTAssertEqual(session.format, .icns)
    session.edit { $0.layers = [IconLayer(name: "K", content: .text("K"))] }
    session.setDocumentExtension(".tar.gz")
    XCTAssertEqual(session.project.documentExtension, "TAR.GZ")
    session.undo()
    XCTAssertEqual(session.project.documentExtension, "")
    session.redo()
    let icons = try await MultiSizePreview.render(session.project, apple: nil)
    XCTAssertEqual(icons.count, 10)
    XCTAssertEqual(icons[3].caption, "32 pt @2×")

    session.format = .png
    session.selectTemplate(.systemDocument)
    session.selectTemplate(.adaptiveDocument)
    XCTAssertEqual(session.format, .png)
    XCTAssertEqual(session.project.documentExtension, "TAR.GZ")
    session.edit { $0.size = 64 }
    try await waitForPreview(session)
    let pngs = try await MultiSizePreview.render(session.project, apple: nil)
    XCTAssertEqual(pngs.map(\.edge), PNGIcon.sizes)
    XCTAssertEqual(pngs.first?.png, session.preview)
    XCTAssertNotEqual(icons[3].png, session.preview)

    let board = NSPasteboard.withUniqueName()
    defer { board.releaseGlobally() }
    session.copyIcon(revision: session.revision, applePreview: nil, to: board)
    try await waitForFileOperation(session)
    XCTAssertEqual(board.data(forType: .png), icons.last?.png)
    XCTAssertEqual(session.status, localized("adaptive.copied"))
  }

  func testSizePreviewsNeedAnAppleRenderEvenForLayeredFormats() async throws {
    var project = IconProject()
    project.template = .application
    project.layers = [IconLayer(name: "K", content: .text("K"))]
    for format in [ExportFormat.composer, .materials] {
      project.exportFormat = format
      do {
        _ = try await MultiSizePreview.render(project, apple: nil)
        XCTFail("A layered canvas cannot replace the system render.")
      } catch PNGError.renderFailed {}
    }
  }

  @MainActor
  func testDocumentAndStorageStylesAreIndependentWithinAProject() async throws {
    let session = EditorSession()
    XCTAssertEqual(session.template(for: .document), .systemDocument)
    XCTAssertEqual(session.template(for: .storage), .systemDisk)
    session.selectTemplate(.systemDiskImage)
    session.selectTemplate(.systemDisk)
    session.selectTemplate(.systemRemovable)
    session.undo()
    XCTAssertEqual(session.template(for: .storage), .systemDisk)
    session.redo()
    session.selectTemplate(session.template(for: .document))
    XCTAssertEqual(session.project.template, .systemDiskImage)
    XCTAssertEqual(session.template(for: .storage), .systemRemovable)

    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands-v1.iconkiln")
    session.load([fixture])
    try await waitForFileOperation(session)
    XCTAssertEqual(session.template(for: .document), .systemDocument)
    XCTAssertEqual(session.template(for: .storage), .systemDisk)
    session.selectTemplate(.systemDiskImage)
    session.selectTemplate(.systemRemovable)
    session.clear()
    XCTAssertEqual(session.template(for: .document), .systemDocument)
    XCTAssertEqual(session.template(for: .storage), .systemDisk)
  }

  @MainActor
  func testSaveAndReopenTrackUnsavedEditsAcrossUndoAndRedo() async throws {
    let url = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString).appendingPathExtension("iconkiln")
    defer { try? FileManager.default.removeItem(at: url) }
    let session = EditorSession()
    XCTAssertFalse(session.hasUnsavedChanges)
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    session.load([fixture])
    try await waitForFileOperation(session)
    XCTAssertTrue(session.hasUnsavedChanges)
    XCTAssertEqual(session.exportNames.project, "alpha-bands.iconkiln")
    session.saveProject(to: url) { _ in }
    try await waitForFileOperation(session)
    XCTAssertEqual(session.exportNames.project, url.lastPathComponent)
    XCTAssertFalse(session.hasUnsavedChanges)
    XCTAssertEqual(try IconProject.open(url), session.project)

    session.edit { $0.padding = 0.25 }
    XCTAssertTrue(session.hasUnsavedChanges)
    session.undo()
    XCTAssertFalse(session.hasUnsavedChanges)
    session.redo()
    XCTAssertTrue(session.hasUnsavedChanges)
    session.load([url])
    XCTAssertEqual(session.pendingProject?.url, url)
    session.confirmOpen(try XCTUnwrap(session.pendingProject), decision: .discard)
    try await waitForFileOperation(session)
    XCTAssertFalse(session.hasUnsavedChanges)
    XCTAssertEqual(try IconProject.open(url), session.project)
    XCTAssertFalse(session.canUndo)
    XCTAssertFalse(session.canRedo)
    XCTAssertEqual(session.exportNames.project, url.lastPathComponent)
    session.clear()
    XCTAssertEqual(session.exportNames.project, "Icon.iconkiln")
  }

  @MainActor
  func testDragMovesAnEntireLayerToTheTargetRowInOneUndoStep() async throws {
    let session = EditorSession()
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    var back = try IconLayer.importing(fixture)
    back.opacity = 0.7
    back.x = 0.15
    let middle = IconLayer(name: "Middle", content: .text("M"))
    let front = IconLayer(name: "Front", content: .text("F"))
    session.edit {
      $0.template = .original
      $0.layers = [back, middle, front]
    }
    let original = session.project
    let drag = LayerDrag(document: session.documentID, revision: session.revision, layer: back.id)
    let provider = NSItemProvider()
    provider.register(drag)
    XCTAssertFalse(provider.hasItemConformingToTypeIdentifier("public.file-url"))
    let loaded = expectation(description: "Read a local layer drag")
    _ = provider.loadTransferable(type: LayerDrag.self) { result in
      defer { loaded.fulfill() }
      guard case .success(let value) = result else { return XCTFail("Layer drag could not be read") }
      XCTAssertEqual(value.document, drag.document)
      XCTAssertEqual(value.revision, drag.revision)
      XCTAssertEqual(value.layer, drag.layer)
    }
    await fulfillment(of: [loaded], timeout: 5)
    XCTAssertEqual(session.project, original)
    session.move(drag, onto: front.id)
    XCTAssertEqual(session.project.layers, [middle, front, back])
    XCTAssertEqual(session.selected, back.id)
    try await waitForPreview(session)
    XCTAssertEqual(session.preview, try session.project.render(edge: original.size))
    session.undo()
    XCTAssertEqual(session.project, original)
    session.redo()
    XCTAssertEqual(session.project.layers, [middle, front, back])
    let down = LayerDrag(document: session.documentID, revision: session.revision, layer: back.id)
    session.move(down, onto: middle.id)
    XCTAssertEqual(session.project, original)
    session.move(1)
    XCTAssertEqual(session.project.layers, [middle, back, front])
  }

  @MainActor
  func testStaleAndInvalidLayerDropsLeaveSelectionAndHistoryAlone() async {
    let session = EditorSession()
    let a = IconLayer(name: "A", content: .text("A"))
    let b = IconLayer(name: "B", content: .text("B"))
    session.edit { $0.layers = [a, b] }
    let stale = LayerDrag(document: session.documentID, revision: session.revision, layer: a.id)
    session.edit { $0.padding = 0.1 }
    session.undo()
    let revision = session.revision
    let drag = LayerDrag(document: session.documentID, revision: revision, layer: a.id)
    session.move(stale, onto: b.id)
    session.move(drag, onto: a.id)
    session.move(drag, onto: UUID())
    session.move(LayerDrag(document: UUID(), revision: revision, layer: a.id), onto: b.id)
    session.move(LayerDrag(document: session.documentID, revision: revision, layer: UUID()), onto: b.id)
    XCTAssertEqual(session.revision, revision)
    XCTAssertEqual(session.selected, b.id)
    XCTAssertEqual(session.project.layers, [a, b])
    XCTAssertTrue(session.canRedo)
  }

  func testRecentProjectsPersistTenDistinctPathsAndDisambiguateSameName() throws {
    let suite = "IconKilnTests.\(UUID())"
    let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    let files = (0...10).map { URL(fileURLWithPath: "/Examples/\($0)/样本 %20.iconkiln", isDirectory: false) }
    defaults.set(["invalid.iconkiln", "https://example.org/icon.iconkiln", "/Examples/a.png",
      files[0].path, files[0].path], forKey: "recentProjectPaths")
    var history = RecentProjects(defaults: defaults)
    XCTAssertEqual(history.urls, [files[0]])
    XCTAssertEqual(history.title(for: files[0]), files[0].lastPathComponent)
    for url in files { history.record(url) }
    XCTAssertEqual(history.urls, Array(files[1...].reversed()))
    history.record(files[1])
    XCTAssertEqual(history.urls, [files[1]] + files[2...].reversed())
    XCTAssertNotEqual(history.title(for: files[1]), history.title(for: files[2]))
    var restored = RecentProjects(defaults: defaults)
    XCTAssertEqual(restored.urls, history.urls)
    restored.clear()
    XCTAssertTrue(RecentProjects(defaults: defaults).urls.isEmpty)
  }

  @MainActor
  func testRecentProjectSwitchPreservesEditsAndTracksOnlySuccessfulAccess() async throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: directory) }
    let first = directory.appendingPathComponent("A.ICONKILN")
    let second = directory.appendingPathComponent("B.iconkiln")
    let session = EditorSession()
    let image = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    session.load([image])
    try await waitForFileOperation(session)
    XCTAssertTrue(session.recentProjects.urls.isEmpty)
    XCTAssertNil(session.projectURL)
    session.saveProject(to: first) { _ in }
    try await waitForFileOperation(session)
    XCTAssertEqual(session.projectURL, first)
    session.saveProject(to: directory.appendingPathComponent("missing/file.iconkiln")) { _ in XCTFail() }
    try await waitForFileOperation(session)
    XCTAssertEqual(session.projectURL, first)
    XCTAssertEqual(session.recentProjects.urls, [first])

    try session.project.save(to: second)
    session.openFromFinder([second])
    try await waitForFileOperation(session)
    XCTAssertEqual(session.recentProjects.urls, [second, first])
    XCTAssertEqual(session.projectURL, second)
    session.edit { $0.padding = 0.15 }
    let edited = session.project
    session.openRecentProject(first)
    session.openRecentProject(second)
    XCTAssertEqual(session.pendingProject?.url, first)
    session.confirmOpen(try XCTUnwrap(session.pendingProject), decision: .cancel)
    XCTAssertEqual(session.recentProjects.urls, [second, first])
    XCTAssertEqual(session.project, edited)

    try Data("bad file".utf8).write(to: first)
    session.openRecentProject(first)
    session.confirmOpen(try XCTUnwrap(session.pendingProject), decision: .discard)
    try await waitForFileOperation(session)
    XCTAssertEqual(session.projectURL, second)
    XCTAssertEqual(session.recentProjects.urls, [second, first])
    XCTAssertEqual(session.project, edited)
    try FileManager.default.removeItem(at: first)
    session.openRecentProject(first)
    session.confirmOpen(try XCTUnwrap(session.pendingProject), decision: .discard)
    try await waitForFileOperation(session)
    XCTAssertEqual(session.recentProjects.urls, [second])
    XCTAssertTrue(session.status.contains(first.lastPathComponent))
    XCTAssertEqual(session.project, edited)
    XCTAssertTrue(session.canUndo)

    session.clear()
    XCTAssertNil(session.projectURL)
    session.openRecentProject(second)
    try await waitForFileOperation(session)
    XCTAssertEqual(session.projectURL, second)
    XCTAssertEqual(session.project, try IconProject.open(second))
    session.recentProjects.clear()
    XCTAssertEqual(session.projectURL, second)
    XCTAssertTrue(FileManager.default.fileExists(atPath: second.path))
  }

  @MainActor
  func testFinderOpensOnlyOneLocalProjectAndProtectsPendingDecisions() async throws {
    let fixtures = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures")
    let saved = fixtures.appendingPathComponent("alpha-bands-v1.iconkiln")
    let artwork = fixtures.appendingPathComponent("alpha-bands.png")
    let session = EditorSession()
    session.openFromFinder([saved], blockedByPanel: true)
    XCTAssertFalse(session.busy)
    XCTAssertEqual(session.status, localized("Finish the current action, then open the project again."))
    for urls in [[saved, saved], [artwork], [URL(string: "https://example.org/test.iconkiln")!]] {
      session.openFromFinder(urls)
      XCTAssertFalse(session.busy)
      XCTAssertFalse(session.hasProjectContent)
      XCTAssertNil(session.pendingProject)
      XCTAssertFalse(session.status.isEmpty)
    }

    session.openFromFinder([saved])
    XCTAssertTrue(session.busy)
    session.openFromFinder([fixtures.appendingPathComponent("missing.iconkiln")])
    XCTAssertEqual(session.status, localized("Finish the current action, then open the project again."))
    try await waitForFileOperation(session)
    XCTAssertEqual(session.project, try IconProject.open(saved))
    XCTAssertFalse(session.needsSaveConfirmation)
    session.duplicateSelectedLayer()
    let edited = session.project
    let other = fixtures.appendingPathComponent("另一个项目.ICONKILN")
    session.openFromFinder([other])
    session.openFromFinder([saved])
    let request = try XCTUnwrap(session.pendingProject)
    XCTAssertEqual(request.url, other)
    session.confirmOpen(request, decision: .cancel)
    XCTAssertEqual(session.project, edited)
    XCTAssertTrue(session.canUndo)
    XCTAssertTrue(session.needsSaveConfirmation)
  }

  @MainActor
  func testCancelProtectsWorkAndOpeningOnlyReplacesHistoryAfterDecoding() async throws {
    let fixtures = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures")
    let file = fixtures.appendingPathComponent("alpha-bands-v1.iconkiln")
    var decisions = [EditorSession.Departure]()
    let session = EditorSession { decisions.append($0); return .cancel }
    session.selectTemplate(.systemDocument)
    XCTAssertTrue(session.canLeave(.quit) { XCTFail() })
    session.edit { $0.layers = [IconLayer(name: "A", content: .text("A"))] }
    let original = session.project
    let id = session.documentID
    XCTAssertFalse(session.canLeave(.close) { XCTFail() })
    XCTAssertFalse(session.canLeave(.quit) { XCTFail() })
    session.load([file])
    XCTAssertEqual(decisions, [.close, .quit])
    XCTAssertEqual(session.pendingProject?.url, file)
    session.confirmOpen(try XCTUnwrap(session.pendingProject), decision: .cancel)
    XCTAssertNil(session.pendingProject)
    XCTAssertFalse(session.busy)
    XCTAssertEqual(session.project, original)
    session.load([file])
    let stale = try XCTUnwrap(session.pendingProject)
    session.edit { $0.padding = 0.1 }
    XCTAssertNil(session.pendingProject)
    session.confirmOpen(stale, decision: .discard)
    XCTAssertFalse(session.busy)
    XCTAssertEqual(session.project.padding, 0.1)
    session.undo()
    let missing = fixtures.appendingPathComponent("missing.iconkiln")
    session.load([missing])
    session.confirmOpen(try XCTUnwrap(session.pendingProject), decision: .discard)
    XCTAssertFalse(session.canLeave(.quit) { XCTFail() })
    try await waitForFileOperation(session)
    XCTAssertEqual(session.documentID, id)
    XCTAssertEqual(session.project, original)
    XCTAssertTrue(session.canUndo)
    XCTAssertTrue(session.needsSaveConfirmation)
    session.load([file])
    session.confirmOpen(try XCTUnwrap(session.pendingProject), decision: .discard)
    try await waitForFileOperation(session)
    XCTAssertNotEqual(session.documentID, id)
    XCTAssertFalse(session.canUndo)
    XCTAssertFalse(session.canRedo)
    XCTAssertFalse(session.needsSaveConfirmation)
    session.deleteSelectedLayer()
    XCTAssertTrue(session.needsSaveConfirmation)
    session.undo()
    XCTAssertFalse(session.needsSaveConfirmation)
    session.clear()
    XCTAssertFalse(session.canUndo)
  }

  @MainActor
  func testSaveAndClearKeepsCanvasOnFailureAndPreservesNewerChanges() async throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: directory) }
    let file = directory.appendingPathComponent("saved.iconkiln")
    let session = EditorSession()
    session.edit {
      $0.template = .original
      $0.layers = [IconLayer(name: "A", content: .text("A"))]
    }
    let first = session.project
    session.saveProject(to: directory.appendingPathComponent("missing/A.iconkiln")) { _ in session.clear() }
    try await waitForFileOperation(session)
    XCTAssertEqual(session.project, first)
    XCTAssertTrue(session.hasUnsavedChanges)
    XCTAssertTrue(session.canUndo)

    session.saveProject(to: file) { _ in session.clear() }
    session.edit { $0.layers.append(IconLayer(name: "B", content: .text("B"))) }
    try await waitForFileOperation(session)
    XCTAssertEqual(try IconProject.open(file), first)
    XCTAssertEqual(session.project.layers.count, 2)
    XCTAssertTrue(session.hasUnsavedChanges)
    let second = session.project
    session.saveProject(to: file) { _ in session.clear() }
    try await waitForFileOperation(session)
    XCTAssertEqual(try IconProject.open(file), second)
    XCTAssertEqual(session.project, IconProject())
    XCTAssertFalse(session.canUndo)
    XCTAssertFalse(session.hasUnsavedChanges)
  }
}
