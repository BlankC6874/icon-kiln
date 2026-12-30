import AppKit
import CryptoKit
import ImageIO
import UniformTypeIdentifiers
import XCTest

@testable import IconKilnCore

final class IconProjectTests: XCTestCase {
  let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent()

  func testPortableProjectRetainsSourcesAndComposition() throws {
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: dir) }
    var project = IconProject()
    let image = try IconLayer.importing(
      root.appendingPathComponent("Tests/fixtures/alpha-bands.png"))
    project.layers = [image, IconLayer(name: "Kiln", content: .text("窑 🪴"))]
    let original = try project.render(edge: 128)
    project.template = .folder
    project.padding = 0.04
    project.layers[1].y = 0.15
    project.layers[1].opacity = 0.6
    let edited = try project.render(edge: 128)
    XCTAssertNotEqual(original, edited)
    let file = dir.appendingPathComponent("test.iconkiln")
    try project.save(to: file)
    let reopened = try IconProject.open(file)
    XCTAssertEqual(project, reopened)
    XCTAssertEqual(edited, try reopened.render(edge: 128))
    project.layers.reverse()
    XCTAssertNotEqual(edited, try project.render(edge: 128))
  }

  func testLockRoundTripProtectsArtworkAndPreservesRenderedPixels() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    var project = try IconProject.open(root.appendingPathComponent("Tests/fixtures/alpha-bands-v1.iconkiln"))
    let original = project
    XCTAssertFalse(project.layers[0].isLocked)
    project.layers[0].isLocked = true
    XCTAssertEqual(project.version, 5)
    try project.save(to: file)
    let saved = try IconProject.open(file)
    XCTAssertEqual(saved, project)
    XCTAssertEqual(try saved.render(edge: saved.size), try original.render(edge: original.size))
    let replacement = root.appendingPathComponent("Experiments/AppleIcon/Samples/front.svg")
    XCTAssertThrowsError(try project.importArtwork(from: replacement, replacing: 0))
    XCTAssertThrowsError(try project.layers[0].replaceImage(from: replacement, fitAppIcons: true))
    XCTAssertFalse(try project.layers[0].trimTransparency())
    XCTAssertEqual(project, saved)
    var fields = try XCTUnwrap(PropertyListSerialization.propertyList(
      from: Data(contentsOf: file), format: nil) as? [String: Any])
    for version in 1...4 {
      fields["version"] = version
      try PropertyListSerialization.data(fromPropertyList: fields, format: .binary, options: 0).write(to: file)
      XCTAssertThrowsError(try IconProject.open(file))
    }
    project.layers[0].isLocked = false
    XCTAssertEqual(project, original)
    try project.save(to: file)
    XCTAssertEqual(try IconProject.open(file), original)
    fields = try XCTUnwrap(PropertyListSerialization.propertyList(
      from: Data(contentsOf: file), format: nil) as? [String: Any])
    XCTAssertNil((fields["layers"] as? [[String: Any]])?.first?["locked"])
    fields["version"] = 5
    try PropertyListSerialization.data(fromPropertyList: fields, format: .binary, options: 0).write(to: file)
    XCTAssertThrowsError(try IconProject.open(file))
  }

  func testHiddenLayersRoundTripAndDoNotReachStaticOutput() throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: url) }
    let old = root.appendingPathComponent("Tests/fixtures/alpha-bands-v1.iconkiln")
    var project = try IconProject.open(old)
    XCTAssertTrue(project.layers.allSatisfy(\.isVisible))
    let original = try project.render(edge: project.size)
    var label = IconLayer(name: "Title", content: .text("Kiln"))
    label.ink = Ink(10, 20, 30)
    label.opacity = 0.5
    label.isVisible = false
    project.layers.append(label)
    XCTAssertEqual(project.version, 4)
    try project.save(to: url)
    XCTAssertEqual(try IconProject.open(url), project)
    var fields = try XCTUnwrap(PropertyListSerialization.propertyList(
      from: Data(contentsOf: url), format: nil) as? [String: Any])
    fields["version"] = 1
    try PropertyListSerialization.data(fromPropertyList: fields, format: .binary, options: 0).write(to: url)
    XCTAssertThrowsError(try IconProject.open(url))
    try ExportFormat.png.write(project: project, to: url)
    XCTAssertEqual(try Data(contentsOf: url), original)
    project.layers[1].isVisible = true
    XCTAssertEqual(project.version, 1)
    XCTAssertNotEqual(try project.render(edge: project.size), original)
    project.layers[0].isVisible = false
    project.layers[1].isVisible = false
    XCTAssertFalse(project.hasVisibleLayers)
    for format in ExportFormat.allCases {
      XCTAssertThrowsError(try format.write(project: project, preview: original, to: url))
    }
    XCTAssertEqual(try Data(contentsOf: url), original)
  }

  func testGalleryTemplatesKeepSourceAndProduceDistinctTransparentIcons() throws {
    let photo = try IconLayer.importing(
      root.appendingPathComponent("Experiments/AppleIcon/Samples/photo.png"))
    var project = IconProject()
    project.layers = [photo]
    var previews = Set<Data>()
    for template in IconTemplate.allCases where template != .application {
      project.template = template
      let data = try project.render(edge: 128)
      XCTAssertTrue(previews.insert(data).inserted, template.title)
      XCTAssertEqual(try Artwork.image(data, maximum: 128).height, 128)
      XCTAssertEqual(project.layers, [photo])
    }
    project.template = .finderBadge
    let badge = try project.render(edge: 128)
    project.background = Ink(175, 66, 55)
    XCTAssertEqual(try project.render(edge: 128), badge)
    project.template = .finderTinted
    let red = try project.render(edge: 128)
    project.background = Ink(58, 106, 200)
    XCTAssertNotEqual(try project.render(edge: 128), red)
  }

  func testFolderTintPreservesTheSystemSilhouetteAndShadowAtEverySize() throws {
    var project = IconProject()
    project.background = Ink(185, 54, 90)
    project.layers = [try IconLayer.importing(root.appendingPathComponent("Tests/fixtures/alpha-bands.png"))]
    for edge in [16, 32, 64, 128, 256, 512, 1024] {
      func pixels(_ template: IconTemplate) throws -> Data {
        project.template = template
        let raster = try Artwork.rasterSource(project.render(edge: edge))
        let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(raster, 0, nil))
        let bitmap = try Artwork.bitmap(edge, edge)
        bitmap.draw(image, in: CGRect(x: 0, y: 0, width: edge, height: edge))
        return Data(bytes: try XCTUnwrap(bitmap.data), count: edge * bitmap.bytesPerRow)
      }
      let original = try pixels(.finderBadge)
      let tinted = try pixels(.finderTinted)
      XCTAssertNotEqual(tinted, original)
      let difference = stride(from: 3, to: original.count, by: 4).first { original[$0] != tinted[$0] }
      XCTAssertNil(difference, "Tint changed folder alpha at \(edge) px")
    }
  }

  func testCropAvailabilityFollowsImageAndFrame() throws {
    let square = try IconLayer.importing(root.appendingPathComponent("Experiments/AppleIcon/Samples/front.svg"))
    let wide = try IconLayer.importing(root.appendingPathComponent("Tests/fixtures/alpha-bands.png"))
    var project = IconProject()
    project.layers = [square, wide]
    project.padding = 0.13
    var availability: [UUID: Bool] = [:]
    func render(layered: Bool = false) throws -> Data {
      try project.render(edge: 128, layeredPreview: layered) { availability[$0] = $1 }
    }

    let fit = try render()
    XCTAssertEqual(availability, [square.id: false, wide.id: true])
    project.layers[0].fillFrame = true
    XCTAssertEqual(try render(), fit)
    project.layers[1].fillFrame = true
    XCTAssertNotEqual(try render(), fit)
    project.template = .systemDocument
    _ = try render()
    XCTAssertEqual(availability[square.id], true)
    project.template = .finderCover
    _ = try render()
    XCTAssertEqual(availability, [square.id: false, wide.id: false])
    _ = try render(layered: true)
    XCTAssertEqual(availability, [square.id: false, wide.id: true])
  }

  func testCropUsesOrientedSourceDimensionsBeforeThumbnailRounding() throws {
    let bitmap = try Artwork.bitmap(480, 440)
    let jpeg = NSMutableData()
    let output = try XCTUnwrap(
      CGImageDestinationCreateWithData(jpeg, UTType.jpeg.identifier as CFString, 1, nil))
    CGImageDestinationAddImage(output, try XCTUnwrap(bitmap.makeImage()),
      [kCGImagePropertyOrientation: 6] as CFDictionary)
    XCTAssertTrue(CGImageDestinationFinalize(output))
    var project = IconProject()
    project.template = .systemDocument // 440 × 480
    project.layers = [IconLayer(name: "Portrait", content: .image(jpeg as Data))]
    XCTAssertFalse(project.layers[0].canTrimTransparency)
    XCTAssertFalse(try project.layers[0].trimTransparency())
    var canCrop: Bool?
    _ = try project.render(edge: 16) { _, available in canCrop = available }
    XCTAssertEqual(canCrop, false)
    project.layers[0].content = .image(Data(
      "<svg xmlns='http://www.w3.org/2000/svg' width='1024' height='1023'><rect width='1024' height='1023'/></svg>".utf8))
    _ = try project.render(edge: 16, layeredPreview: true) { _, available in canCrop = available }
    XCTAssertEqual(canCrop, true)
  }

  func testTrimUsesFullPNGResolutionAndPreservesFaintEdgesAcrossReopening() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    let bitmap = try Artwork.bitmap(3072, 24)
    let pixels = try XCTUnwrap(bitmap.data?.assumingMemoryBound(to: UInt8.self))
    // Top-down coordinates. The faint pixel extends both the left and upper edges.
    pixels[3 * bitmap.bytesPerRow + 3000 * 4 + 3] = 1
    for y in 5...6 {
      for x in 3002...3003 { pixels[y * bitmap.bytesPerRow + x * 4 + 3] = 255 }
    }
    let data = try Artwork.png(XCTUnwrap(bitmap.makeImage()))
    let layer = IconLayer(name: "Faint edge", content: .image(data))
    XCTAssertTrue(layer.canTrimTransparency)
    var project = IconProject()
    project.template = .original
    project.layers = [layer]
    var crop: Bool?
    let original = try project.render(edge: 64) { _, available in crop = available }
    XCTAssertEqual(crop, true)
    XCTAssertTrue(try project.layers[0].trimTransparency())
    XCTAssertEqual(project.layers[0].trimmedBounds, CGRect(x: 3000, y: 3, width: 4, height: 4))
    XCTAssertEqual(project.layers[0].content, layer.content)
    XCTAssertEqual(project.version, 4)
    let trimmed = try project.render(edge: 64) { _, available in crop = available }
    XCTAssertEqual(crop, false)
    XCTAssertNotEqual(trimmed, original)
    try project.save(to: file)
    var reopened = try IconProject.open(file)
    XCTAssertEqual(reopened, project)
    XCTAssertEqual(try reopened.render(edge: 64), trimmed)
    reopened.layers[0].restoreBounds()
    XCTAssertEqual(reopened.layers[0], layer)
    XCTAssertEqual(reopened.version, 1)
    XCTAssertEqual(try reopened.render(edge: 64), original)
    // A forged record must not be used with a smaller embedded source.
    project.layers[0].content = try IconLayer.importing(root.appendingPathComponent("Tests/fixtures/alpha-bands.png")).content
    XCTAssertThrowsError(try project.validated(checkImages: true))
  }

  func testTrimHandlesSinglePixelAndLeavesBlankOrFullBoundsUntouched() throws {
    let bitmap = try Artwork.bitmap(13, 9)
    func image() throws -> IconLayer {
      IconLayer(name: "Mark", content: .image(try Artwork.png(XCTUnwrap(bitmap.makeImage()))))
    }
    var blank = try image()
    let original = blank
    XCTAssertFalse(try blank.trimTransparency())
    XCTAssertEqual(blank, original)
    bitmap.setFillColor(Ink(0, 30, 255).cg)
    bitmap.fill(CGRect(x: 2, y: 1, width: 1, height: 1))
    var dot = try image()
    XCTAssertTrue(try dot.trimTransparency())
    XCTAssertEqual(dot.trimmedBounds, CGRect(x: 2, y: 7, width: 1, height: 1))
    bitmap.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
    bitmap.fill(CGRect(x: 12, y: 8, width: 1, height: 1))
    var full = try image()
    let corners = full
    XCTAssertFalse(try full.trimTransparency())
    XCTAssertEqual(full, corners)
  }

  func testTrimRecomputesBoundsOnlyWhenReplacingAnAlreadyTrimmedLayer() throws {
    let files = try BatchFiles()
    let svg = files.directory.appendingPathComponent("wide.svg")
    let full = files.directory.appendingPathComponent("full.png")
    let input = Data("""
      <svg width="256" height="128"><rect x="32" y="16" width="64" height="32" fill="red"/></svg>
      """.utf8)
    try input.write(to: svg)
    let bitmap = try Artwork.bitmap(16, 16)
    bitmap.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
    try Artwork.png(XCTUnwrap(bitmap.makeImage())).write(to: full)
    var project = IconProject()
    try project.importArtwork(from: full)
    let id = project.layers[0].id
    project.layers[0].scale = 0.75
    try project.importArtwork(from: svg, replacing: 0)
    XCTAssertNil(project.layers[0].trimmedBounds)
    XCTAssertTrue(project.layers[0].canTrimTransparency)
    XCTAssertTrue(try project.layers[0].trimTransparency())
    XCTAssertEqual(project.layers[0].trimmedBounds, CGRect(x: 256, y: 128, width: 512, height: 256))
    XCTAssertEqual(project.layers[0].content, .image(input))
    // A different SVG rasterizer may shift a marginal alpha pixel. Do not
    // recompute the saved framing when it still lies inside the source canvas.
    var alternate = project
    alternate.layers[0].content = .image(Data(String(decoding: input, as: UTF8.self)
      .replacingOccurrences(of: "x=\"32\"", with: "x=\"33\"").utf8))
    XCTAssertNoThrow(try alternate.validated(checkImages: true))
    let png = root.appendingPathComponent("Tests/fixtures/alpha-bands.png")
    try project.importArtwork(from: png, replacing: 0)
    XCTAssertEqual(project.layers[0].trimmedBounds, CGRect(x: 64, y: 0, width: 192, height: 128))
    try project.importArtwork(from: full, replacing: 0)
    XCTAssertNil(project.layers[0].trimmedBounds)
    XCTAssertEqual(project.layers[0].id, id)
    XCTAssertEqual(project.layers[0].scale, 0.75)
    XCTAssertEqual(project.version, 1)
  }

  func testTrimDoesNotOverrideAppFittingOrBackupWithEitherImportPreference() throws {
    let app = try sampleApp(identifier: "test.Trim")
    let png = root.appendingPathComponent("Tests/fixtures/alpha-bands.png")
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    for fit in [true, false] {
      var project = IconProject()
      try project.importArtwork(from: png)
      XCTAssertTrue(try project.layers[0].trimTransparency())
      try project.importArtwork(from: app, replacing: 0, fitAppIcons: fit)
      XCTAssertEqual(project.layers[0].appIconBounds != nil, fit)
      XCTAssertNil(project.layers[0].trimmedBounds)
      project.layers[0].name = "Renamed.png"
      XCTAssertEqual(project.version, 3)
      try project.save(to: file)
      var reopened = try IconProject.open(file)
      XCTAssertFalse(reopened.layers[0].canTrimTransparency)
      XCTAssertFalse(try reopened.layers[0].trimTransparency())
      XCTAssertEqual(reopened, project)
      try reopened.importArtwork(from: png, replacing: 0)
      XCTAssertTrue(try reopened.layers[0].trimTransparency())
      XCTAssertEqual(reopened.version, 4)
      XCTAssertEqual(reopened.appIconBackups, project.appIconBackups)
      reopened.layers[0].isLocked = true
      reopened.layers[0].restoreBounds()
      XCTAssertNotNil(reopened.layers[0].trimmedBounds)
      XCTAssertEqual(reopened.version, 5)
      try reopened.save(to: file)
      reopened = try IconProject.open(file)
      XCTAssertEqual(reopened.appIconBackups, project.appIconBackups)
      reopened.layers[0].isLocked = false
      XCTAssertEqual(reopened.version, 4)
      reopened.layers[0].restoreBounds()
      XCTAssertEqual(reopened.version, 3)
      reopened.layers[0].isLocked = true
      XCTAssertEqual(reopened.version, 5)
      reopened.layers[0].isLocked = false
      XCTAssertEqual(reopened.version, 3)
    }
  }

  func testNativeCatalogAndLegacyOriginalProject() throws {
    XCTAssertEqual(TemplateFamily.allCases, [.application, .folder, .document, .storage])
    XCTAssertEqual(IconProject().template, .finderBadge)
    for icon in SystemIcon.allCases {
      XCTAssertNotNil(icon.image, String(describing: icon))
    }
    XCTAssertEqual(TemplateFamily.folder.styles, [.finderBadge, .finderTinted, .finderCover])
    for family in TemplateFamily.allCases {
      XCTAssertFalse(family.styles.isEmpty)
      for style in family.styles { XCTAssertEqual(style.family, family) }
    }
    let legacy = try IconProject.open(
      root.appendingPathComponent("Tests/fixtures/alpha-bands-v1.iconkiln"))
    XCTAssertEqual(legacy.template, .original)
    XCTAssertNil(legacy.template.systemIcon)
    let source = try PNGIcon(file: root.appendingPathComponent("Tests/fixtures/alpha-bands.png"))
    XCTAssertEqual(try legacy.render(edge: 128), try source.render(size: 128))
  }

  func testDocumentAndStorageStylesRestoreTheirArtworkAndIdentifiers() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    var project = IconProject()
    project.layers = [try IconLayer.importing(root.appendingPathComponent("Tests/fixtures/alpha-bands.png"))]
    let styles: [(String, SystemIcon)] = [
      ("systemDocument", .document), ("adaptiveDocument", .document), ("systemDiskImage", .diskImage),
      ("systemDisk", .disk), ("systemRemovable", .removable),
    ]
    XCTAssertEqual(TemplateFamily.document.styles, [.systemDocument, .adaptiveDocument, .systemDiskImage])
    XCTAssertEqual(TemplateFamily.storage.styles, [.systemDisk, .systemRemovable])
    for (identifier, icon) in styles {
      let style = try XCTUnwrap(IconTemplate(rawValue: identifier))
      XCTAssertEqual(style.systemIcon, icon)
      project.template = style
      try project.save(to: file)
      let reopened = try IconProject.open(file)
      XCTAssertEqual(reopened.template, style)
      XCTAssertEqual(reopened.availableFormats, [.png, .icns, .iconset])
      XCTAssertEqual(try reopened.render(edge: 128), try project.render(edge: 128))
    }
  }

  func testDocumentExtensionNormalizationAndProjectRollback() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    var project = try IconProject.open(root.appendingPathComponent("Tests/fixtures/alpha-bands-v1.iconkiln"))
    XCTAssertEqual(project.documentExtension, "")
    project.template = .adaptiveDocument
    XCTAssertEqual(project.version, 6)
    try project.save(to: file)
    XCTAssertEqual(try IconProject.open(file), project)
    for (input, label) in [
      ("... ", ""), (" ./s\nt\u{202e}l ", "STL"), ("文档.7z", "文档.7Z"),
      ("c++", "C++"), ("a_b-9", "A_B-9"), ("0123456789ßz", "0123456789SS"),
      (".tar.gz", "TAR.GZ"),
    ] {
      XCTAssertEqual(IconProject.normalizedDocumentExtension(input), label)
      project.documentExtension = input
      XCTAssertEqual(project.documentExtension, label)
    }
    project.layers[0].isLocked = true
    project.template = .application
    project.exportFormat = .composer
    XCTAssertEqual(project.version, 6)
    try project.save(to: file)
    project = try IconProject.open(file)
    XCTAssertEqual(project.documentExtension, "TAR.GZ")
    XCTAssertEqual(project.template, .application)
    project.template = .systemDocument
    project.exportFormat = .icns
    project.documentExtension = ""
    XCTAssertEqual(project.version, 5)
    project.layers[0].isLocked = false
    XCTAssertEqual(project.version, 1)
    try project.save(to: file)
    XCTAssertEqual(try IconProject.open(file), project)
    let fields = try XCTUnwrap(PropertyListSerialization.propertyList(
      from: Data(contentsOf: file), format: nil) as? [String: Any])
    XCTAssertNil(fields["documentLabel"])
  }

  func testRejectsCorruptAdaptiveDocumentLabelsVersionsAndLayeredFormats() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    var project = IconProject()
    project.template = .adaptiveDocument
    project.documentExtension = "stl"
    try project.save(to: file)
    let fields = try XCTUnwrap(PropertyListSerialization.propertyList(
      from: Data(contentsOf: file), format: nil) as? [String: Any])
    XCTAssertEqual(fields["documentLabel"] as? String, "STL")
    func reject(_ key: String, _ value: Any) throws {
      var invalid = fields
      invalid[key] = value
      try PropertyListSerialization.data(fromPropertyList: invalid, format: .binary, options: 0).write(to: file)
      XCTAssertThrowsError(try IconProject.open(file), key)
    }
    for version in 1...5 { try reject("version", version) }
    for label in ["", ".STL", "stl", "S\nTL", "A/B", "ABCDEFGHIJKLM", "A" + String(repeating: "\u{301}", count: 100)] {
      try reject("documentLabel", label)
    }
    for format in ExportFormat.allCases where format.layered {
      try reject("exportFormat", format.rawValue)
      project.exportFormat = format
      XCTAssertThrowsError(try project.save(to: file))
    }
  }

  func testOnlyAdaptiveDocumentPresetsCaptureOrReplaceTheLabel() throws {
    var destination = IconProject()
    destination.documentExtension = "png"
    var source = IconProject()
    source.documentExtension = "stl"
    let encoder = PropertyListEncoder()
    let decoder = PropertyListDecoder()
    func apply() throws -> IconProject {
      let data = try encoder.encode(IconProject.Preset(source))
      return try decoder.decode(IconProject.Preset.self, from: data).applying(to: destination)
    }
    XCTAssertEqual(try apply().documentExtension, "PNG")
    source.template = .adaptiveDocument
    let result = try apply()
    XCTAssertEqual(result.template, .adaptiveDocument)
    XCTAssertEqual(result.documentExtension, "STL")
    XCTAssertEqual(result.version, 6)
    source.documentExtension = ""
    XCTAssertEqual(try apply().documentExtension, "")
    XCTAssertEqual(destination.documentExtension, "PNG")
  }

  func testIOSSettingsRoundTripIndependentlyOfMacExportsAndSelectedTemplate() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    var project = IconProject()
    project.template = .application
    project.layers = [IconLayer(name: "Logo", content: .text("K"))]
    project.exportFormat = .icns
    project.generation = 27
    project.appearance = .dark
    project.ios.enabled = true
    project.ios.format = .catalog
    project.ios.generation = 26
    project.ios.appearance = .tinted
    project.ios.tint = 0.9
    project.ios.variant = .tinted
    project.ios.adjustments.darkBrightness = 0.5
    project.ios.adjustments.tintedBrightness = -0.5
    XCTAssertEqual(project.version, 7)
    try project.save(to: file)
    var reopened = try IconProject.open(file)
    XCTAssertEqual(reopened, project)
    XCTAssertEqual(reopened.exportFormat, .icns)
    XCTAssertEqual(reopened.generation, 27)
    XCTAssertEqual(reopened.appearance, .dark)
    reopened.template = .adaptiveDocument
    reopened.documentExtension = "stl"
    try reopened.save(to: file)
    var dormant = try IconProject.open(file)
    XCTAssertEqual(dormant.ios, project.ios)
    XCTAssertEqual(dormant.version, 7)
    dormant.ios.enabled = false
    XCTAssertEqual(dormant.version, 7)
    try dormant.save(to: file)
    XCTAssertEqual(try IconProject.open(file), dormant)
    dormant.ios = IOSOptions()
    XCTAssertEqual(dormant.version, 6)
    XCTAssertEqual(dormant.documentExtension, "STL")
  }

  func testIOSResetPreservesEveryLegacyVersionAndOmitsDefaultOptions() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    var project = try IconProject.open(root.appendingPathComponent("Tests/fixtures/alpha-bands-v1.iconkiln"))
    func check(_ version: Int) throws {
      XCTAssertEqual(project.version, version)
      XCTAssertEqual(project.ios, IOSOptions())
      let original = project
      project.ios.adjustments.tintedBrightness = 0.25
      XCTAssertNotEqual(project, original)
      XCTAssertEqual(project.version, 7)
      try project.save(to: file)
      project = try IconProject.open(file)
      XCTAssertEqual(project.ios.adjustments.tintedBrightness, 0.25)
      project.ios.adjustments.tintedBrightness = 0
      XCTAssertEqual(project, original)
      try project.save(to: file)
      let fields = try XCTUnwrap(PropertyListSerialization.propertyList(
        from: Data(contentsOf: file), format: nil) as? [String: Any])
      XCTAssertNil(fields["iosOptions"])
      XCTAssertEqual(fields["version"] as? Int, version)
      XCTAssertEqual(try IconProject.open(file), original)
    }
    try check(1)
    project.hasAppBackground = false
    try check(2)
    try project.importArtwork(from: sampleApp(identifier: "test.IOSReset"))
    try check(3)
    project.layers[0].isVisible = false
    try check(4)
    project.layers[1].isLocked = true
    try check(5)
    project.template = .adaptiveDocument
    try check(6)
  }

  func testRejectsIncompleteInvalidAndDowngradedIOSOptions() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    var project = IconProject()
    project.template = .application
    project.exportFormat = .composer
    project.ios.enabled = true
    try project.save(to: file)
    let saved = try Data(contentsOf: file)
    let fields = try XCTUnwrap(PropertyListSerialization.propertyList(from: saved, format: nil) as? [String: Any])
    let options = try XCTUnwrap(fields["iosOptions"] as? [String: Any])
    let levels = try XCTUnwrap(options["adjustments"] as? [String: Any])
    func reject(_ field: String, _ value: Any?) throws {
      var invalid = fields
      invalid[field] = value
      try PropertyListSerialization.data(fromPropertyList: invalid, format: .binary, options: 0).write(to: file)
      XCTAssertThrowsError(try IconProject.open(file), field)
    }
    for version in 1...6 { try reject("version", version) }
    try reject("version", nil)
    try reject("iosOptions", nil)
    try reject("template", IconTemplate.finderBadge.rawValue)
    for key in ["enabled", "format", "generation", "appearance", "tint", "variant", "adjustments"] {
      var incomplete = options
      incomplete[key] = nil
      try reject("iosOptions", incomplete)
    }
    let invalid: [(String, Any)] = [
      ("enabled", false), // A v7 payload must have at least one nondefault setting.
      ("format", "icns"), ("appearance", "unknown"), ("variant", "mono"),
      ("generation", 25), ("generation", 28), ("tint", -0.1), ("tint", 1.1), ("tint", Double.nan),
    ]
    for (key, value) in invalid {
      var changed = options
      changed[key] = value
      try reject("iosOptions", changed)
    }
    for key in ["darkBrightness", "tintedBrightness"] {
      for value in [nil, -0.51, 0.51, Double.infinity, Double.nan] as [Double?] {
        var changed = options
        var adjustments = levels
        adjustments[key] = value
        changed["adjustments"] = adjustments
        try reject("iosOptions", changed)
      }
    }
    try saved.write(to: file)
    project.ios.adjustments.darkBrightness = .nan
    XCTAssertThrowsError(try project.save(to: file))
    XCTAssertEqual(try Data(contentsOf: file), saved)
  }

  func testPresetsLeaveIOSOptionsWithTheDestinationProject() throws {
    let encoder = PropertyListEncoder()
    var source = IconProject()
    source.template = .application
    source.exportFormat = .composer
    let original = try encoder.encode(IconProject.Preset(source))
    source.ios.enabled = true
    source.ios.appearance = .dark
    source.ios.adjustments.darkBrightness = 0.2
    let data = try encoder.encode(IconProject.Preset(source))
    XCTAssertEqual(data, original)
    let preset = try PropertyListDecoder().decode(IconProject.Preset.self, from: data)
    var destination = IconProject()
    let legacy = try preset.applying(to: destination)
    XCTAssertEqual(legacy.ios, IOSOptions())
    XCTAssertEqual(legacy.version, 1)
    destination.ios.format = .png
    destination.ios.tint = 1
    let updated = try preset.applying(to: destination)
    XCTAssertEqual(updated.ios, destination.ios)
    XCTAssertEqual(updated.exportFormat, .composer)
    XCTAssertEqual(updated.version, 7)
  }

  func testProjectFormatProtectsNewSettingsButAllowsCompatibleRollbacks() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    var project = IconProject()
    let bitmap = try Artwork.bitmap(1024, 1024)
    let bounds = CGRect(x: 40, y: 40, width: 944, height: 944)
    bitmap.setFillColor(Ink(123, 89, 45).cg)
    bitmap.fillEllipse(in: bounds)
    let image = try Artwork.png(XCTUnwrap(bitmap.makeImage()))
    project.layers = [IconLayer(name: "Icon", content: .image(image))]

    func checkVersion(_ version: Int) throws {
      try project.save(to: file)
      var fields = try XCTUnwrap(PropertyListSerialization.propertyList(
        from: Data(contentsOf: file), format: nil) as? [String: Any])
      XCTAssertEqual(fields["version"] as? Int, version)
      XCTAssertEqual(try IconProject.open(file), project)
      if version == 2 {
        // Early 1.0.2 builds wrote these fields without a version bump.
        fields["version"] = 1
        try PropertyListSerialization.data(fromPropertyList: fields, format: .binary, options: 0)
          .write(to: file)
        XCTAssertEqual(try IconProject.open(file), project)
      }
    }
    for template in [IconTemplate.systemDiskImage, .systemDisk, .systemRemovable] {
      project.template = template
      try checkVersion(2)
    }
    project.template = .application
    try checkVersion(1)
    project.hasAppBackground = false
    try checkVersion(2)
    project.template = .finderBadge
    try checkVersion(2)
    project.hasAppBackground = true
    try checkVersion(1)
    project.layers[0].appIconBounds = bounds
    try checkVersion(2)
    project.layers[0].isVisible = false
    try checkVersion(4)
    project.layers[0].isLocked = true
    try checkVersion(5)
    project.layers[0].isLocked = false
    try checkVersion(4)
    project.layers[0].isVisible = true
    project.layers[0].isLocked = true
    try checkVersion(5)
    project.layers[0].isLocked = false
    try checkVersion(2)
    project.template = .application
    try checkVersion(2)
    project.layers[0].appIconBounds = nil
    try checkVersion(1)
  }

  func testDriveFrameCentersOnTheFaceAndKeepsExistingCompositions() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    let context = try Artwork.bitmap(1024, 1024)
    var project = IconProject()
    var photo = try IconLayer.importing(root.appendingPathComponent("Tests/fixtures/alpha-bands.png"))
    photo.y = -0.04
    photo.fillFrame = true
    project.layers = [photo, IconLayer(name: "A", content: .text("A"))]
    project.padding = 0.08

    for style in TemplateFamily.storage.styles {
      project.template = style
      let frame = try project.systemArtwork(in: context)
      XCTAssertEqual(frame.midX, 512)
      XCTAssertEqual(1024 - frame.midY, 458)
      try project.save(to: file)
      let current = try IconProject.open(file)
      XCTAssertEqual(try current.systemArtwork(in: context), frame)

      // Remove the alignment field to reproduce the previous project format.
      var fields = try XCTUnwrap(PropertyListSerialization.propertyList(
        from: Data(contentsOf: file), format: nil) as? [String: Any])
      fields.removeValue(forKey: "centersOnDriveFace")
      fields["version"] = 1
      try PropertyListSerialization.data(fromPropertyList: fields, format: .binary, options: 0).write(to: file)
      var legacy = try IconProject.open(file)
      XCTAssertEqual(legacy.version, 1)
      XCTAssertEqual(legacy.layers, project.layers)
      XCTAssertEqual(try legacy.systemArtwork(in: context), frame.offsetBy(dx: 0, dy: -47))
      let original = try legacy.render(edge: 256)
      XCTAssertNotEqual(original, try current.render(edge: 256))
      legacy.template = .systemDocument
      try legacy.save(to: file)
      var reopened = try IconProject.open(file)
      reopened.template = style
      XCTAssertEqual(reopened.version, 1)
      XCTAssertEqual(try reopened.render(edge: 256), original)
    }
  }

  func testAppIconFormatAndAppearanceSurviveReopening() throws {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    var project = IconProject()
    // Older layered projects stored the last classic template in this field.
    project.template = .systemDocument
    project.exportFormat = .composer
    try project.save(to: file)
    project = try IconProject.open(file)
    XCTAssertEqual(project.template, .application)
    XCTAssertEqual(project.generation, 27)
    XCTAssertEqual(project.appearance, .standard)
    XCTAssertEqual(project.availableFormats, ExportFormat.allCases)

    project.exportFormat = .icns
    project.generation = 26
    project.appearance = .dark
    try project.save(to: file)
    XCTAssertEqual(try IconProject.open(file), project)
    // A stale classic raster must never become an app icon.
    XCTAssertThrowsError(try ExportFormat.icns.write(project: project, preview: Data(), to: file))

    for template in [IconTemplate.finderBadge, .systemDocument, .systemDisk, .systemRemovable] {
      project.template = template
      XCTAssertEqual(project.availableFormats, [.png, .icns, .iconset])
    }
  }

  func testOnlyPNGUsesTheSelectedPreviewSize() throws {
    var project = IconProject()
    for template in IconTemplate.allCases {
      project.template = template
      for format in project.availableFormats {
        for size in PNGIcon.sizes {
          XCTAssertEqual(format.previewEdge(pngSize: size), format == .png ? size : 1024,
                         "\(template) / \(format)")
        }
      }
    }

    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    project.template = .original
    project.layers = [IconLayer(name: "K", content: .text("K"))]
    let master = try AppleIconPreview(png: project.render(edge: 1024), version: "fixture")
    project.template = .application
    for size in PNGIcon.sizes {
      project.size = size
      let preview = try master.png(at: ExportFormat.png.previewEdge(pngSize: size))
      let exported = try ExportFormat.png.write(project: project, applePreview: master, to: file)
      let data = try Data(contentsOf: file)
      XCTAssertEqual(exported, data)
      XCTAssertEqual(data, preview)
      let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(Artwork.rasterSource(data), 0, nil))
      XCTAssertEqual(image.width, size)
      XCTAssertEqual(image.height, size)
    }
  }

  func testAppIconsMatchFinderMarginsInEveryStaticExport() throws {
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: dir) }
    let face = try Artwork.bitmap(1024, 1024)
    face.setFillColor(Ink(30, 85, 190).cg)
    face.fill(CGRect(x: 0, y: 0, width: 1024, height: 1024))
    let source = try Artwork.png(XCTUnwrap(face.makeImage()))
    let master = try AppleIconPreview(png: source, version: "fixture")
    var project = IconProject()
    project.template = .application
    project.layers = [IconLayer(name: "Face", content: .image(source))]

    // Independent measurements from Finder, not the exporter's layout formula.
    let margins = [16: 1, 32: 3, 64: 6, 128: 12, 256: 25, 512: 50, 1024: 100]
    func check(_ data: Data, edge: Int) throws {
      let raster = try Artwork.rasterSource(data)
      let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(raster, 0, nil))
      XCTAssertEqual(image.width, edge)
      XCTAssertEqual(image.height, edge)
      let pixels = try Artwork.bitmap(edge, edge)
      pixels.draw(image, in: CGRect(x: 0, y: 0, width: edge, height: edge))
      let rgba = try XCTUnwrap(pixels.data?.assumingMemoryBound(to: UInt8.self))
      let inset = try XCTUnwrap(margins[edge])
      for i in 0..<edge {
        let expected: UInt8 = (inset..<(edge - inset)).contains(i) ? 255 : 0
        XCTAssertEqual(rgba[(edge / 2 * edge + i) * 4 + 3], expected, "width at \(edge) px")
        XCTAssertEqual(rgba[(i * edge + edge / 2) * 4 + 3], expected, "height at \(edge) px")
      }
    }
    try check(master.png, edge: 1024)
    let file = dir.appendingPathComponent("icon.png")
    for edge in PNGIcon.sizes {
      project.size = edge
      try ExportFormat.png.write(project: project, applePreview: master, to: file)
      let data = try Data(contentsOf: file)
      try check(data, edge: edge)
      XCTAssertEqual(data, try master.png(at: edge))
    }

    project.size = 64
    let icns = dir.appendingPathComponent("icon.icns")
    let zip = dir.appendingPathComponent("icons.zip")
    XCTAssertEqual(try ExportFormat.icns.write(project: project, applePreview: master, to: icns), master.png)
    XCTAssertEqual(try ExportFormat.iconset.write(project: project, applePreview: master, to: zip), master.png)
    let converted = dir.appendingPathComponent("Converted.iconset")
    for (program, arguments) in [
      ("/usr/bin/iconutil", ["-c", "iconset", icns.path, "-o", converted.path]),
      ("/usr/bin/unzip", ["-q", zip.path, "-d", dir.path]),
    ] {
      let process = Process()
      process.executableURL = URL(fileURLWithPath: program)
      process.arguments = arguments
      try process.run()
      process.waitUntilExit()
      XCTAssertEqual(process.terminationStatus, 0)
    }
    for base in [16, 32, 128, 256, 512] {
      for scale in [1, 2] {
        let file = "icon_\(base)x\(base)" + (scale == 2 ? "@2x" : "") + ".png"
        let slot = try Data(contentsOf: dir.appendingPathComponent("Icon.iconset/" + file))
        try check(slot, edge: base * scale)
        try check(Data(contentsOf: converted.appendingPathComponent(file)), edge: base * scale)
        XCTAssertEqual(slot, try master.png(at: base * scale))
      }
    }

    // The frame is outside the editable design, including after a static export.
    for materials in [false, true] {
      let out = dir.appendingPathComponent(materials ? "Layers" : "AppIcon.icon")
      try LayeredExport.writeDirectory(project, materials: materials, to: out)
      let asset = try Data(contentsOf: out.appendingPathComponent("Assets/layer-01.png"))
      XCTAssertEqual(asset, source)
    }
  }

  func testIconsetRendersTheHiddenPNGSizeSlotFromTheComposition() throws {
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: dir) }
    var project = IconProject()
    project.size = 64
    project.layers = [IconLayer(name: "K", content: .text("K"))]
    let archive = dir.appendingPathComponent("icons.zip")
    let preview = try project.render(edge: ExportFormat.iconset.previewEdge(pngSize: project.size))
    try ExportFormat.iconset.write(project: project, preview: preview, to: archive)

    let unzip = Process()
    unzip.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
    unzip.arguments = ["-q", archive.path, "-d", dir.path]
    try unzip.run()
    unzip.waitUntilExit()
    XCTAssertEqual(unzip.terminationStatus, 0)
    let set = dir.appendingPathComponent("Icon.iconset")
    XCTAssertEqual(try Data(contentsOf: set.appendingPathComponent("icon_32x32@2x.png")),
                   try project.render(edge: 64))
    XCTAssertEqual(try Data(contentsOf: set.appendingPathComponent("icon_512x512@2x.png")), preview)
  }

  func testApplicationIconImportsAsAPortablePNGAndRejectsAnEmptyPackage() throws {
    let finder = URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app")
    let layer = try IconLayer.importing(finder)
    XCTAssertEqual(layer.name, "Finder.app")
    guard case .image(let data) = layer.content else { return XCTFail("Expected an image layer") }
    let source = try Artwork.rasterSource(data)
    XCTAssertEqual(CGImageSourceGetType(source) as String?, UTType.png.identifier)
    let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(source, 0, nil))
    XCTAssertEqual(image.width, 1024)
    XCTAssertEqual(image.height, 1024)

    let invalid = FileManager.default.temporaryDirectory.appendingPathComponent(
      UUID().uuidString + ".app")
    try FileManager.default.createDirectory(at: invalid, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: invalid) }
    XCTAssertThrowsError(try IconLayer.importing(invalid))
  }

  private func makeApplication(
    icon: String, catalogName: String? = nil, identifier: String? = "test." + UUID().uuidString,
    version: String? = nil
  ) throws -> URL {
    let app = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".app")
    let contents = app.appendingPathComponent("Contents")
    let resources = contents.appendingPathComponent("Resources")
    let bin = contents.appendingPathComponent("MacOS")
    addTeardownBlock { try? FileManager.default.removeItem(at: app) }
    for dir in [resources, bin] {
      try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }
    try FileManager.default.copyItem(at: URL(fileURLWithPath: "/usr/bin/true"),
                                     to: bin.appendingPathComponent("Sample"))
    var info = ["CFBundleExecutable": "Sample", "CFBundlePackageType": "APPL",
                "CFBundleIconFile": icon]
    info["CFBundleIdentifier"] = identifier
    info["CFBundleShortVersionString"] = version
    info["CFBundleIconName"] = catalogName
    try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
      .write(to: contents.appendingPathComponent("Info.plist"))
    return app
  }

  private func sampleApp(identifier: String?, version: String? = nil, gray: CGFloat = 0.2) throws -> URL {
    let app = try makeApplication(icon: "Mark.png", identifier: identifier, version: version)
    let icon = try Artwork.bitmap(1024, 1024)
    icon.setFillColor(CGColor(gray: gray, alpha: 0.75))
    icon.fillEllipse(in: CGRect(x: 120, y: 380, width: 720, height: 500))
    try Artwork.png(XCTUnwrap(icon.makeImage()))
      .write(to: app.appendingPathComponent("Contents/Resources/Mark.png"))
    return app
  }

  func testHiddenAppCopyKeepsAdjustmentsAndOneIndependentBackup() throws {
    let app = try sampleApp(identifier: "test.Hidden")
    let file = app.appendingPathComponent("test.iconkiln")
    var project = IconProject()
    project.template = .application
    project.background = Ink(40, 50, 60)
    try project.importArtwork(from: app)
    let backups = project.appIconBackups
    var layer = project.layers[0]
    layer.name = "图标"
    layer.x = 0.25
    layer.y = -0.34
    layer.scale = 1.5
    layer.composerTint = Ink(0, 0, 255)
    layer.opacity = 0.75
    layer.removeBackground = true
    layer.fillFrame = true
    layer.isVisible = false
    let copy = layer.duplicated()
    XCTAssertNotEqual(copy.id, layer.id)
    XCTAssertEqual(copy.name, layer.name)
    XCTAssertEqual(copy.content, layer.content)
    XCTAssertEqual(copy.appIconBounds, layer.appIconBounds)
    XCTAssertEqual(copy.x, layer.x)
    XCTAssertEqual(copy.y, layer.y)
    XCTAssertEqual(copy.scale, layer.scale)
    XCTAssertEqual(copy.composerTint, layer.composerTint)
    XCTAssertEqual(copy.opacity, layer.opacity)
    XCTAssertEqual(copy.removeBackground, layer.removeBackground)
    XCTAssertEqual(copy.fillFrame, layer.fillFrame)
    XCTAssertFalse(copy.isVisible)
    project.layers = [layer, copy]
    XCTAssertTrue(project.hasAppBackground)
    XCTAssertEqual(project.version, 4)
    try project.save(to: file)
    let reopened = try IconProject.open(file)
    XCTAssertEqual(reopened, project)
    project = reopened
    project.layers[1].isVisible = true
    XCTAssertFalse(project.hasAppBackground)
    project.layers[1].name = "Copy"
    XCTAssertEqual(project.layers[0], layer)
    project.layers.removeFirst()
    XCTAssertEqual(project.version, 3)
    XCTAssertEqual(project.appIconBackups, backups)
  }

  func testProjectKeepsFirstAppSnapshotAcrossReplacementDeletionAndReopening() throws {
    let first = try sampleApp(identifier: "test.One", version: "1.2")
    let second = try sampleApp(identifier: "test.one", version: "2.0", gray: 0.8)
    let file = first.appendingPathComponent("backup.iconkiln")
    var project = IconProject()
    try project.importArtwork(from: first)
    XCTAssertEqual(project.version, 3)
    let original = try XCTUnwrap(project.appIconBackups.first)
    XCTAssertEqual(original.name, first.lastPathComponent)
    XCTAssertEqual(original.bundleIdentifier, "test.One")
    XCTAssertEqual(original.version, "1.2")
    XCTAssertEqual(original.wasCustom, false)
    XCTAssertEqual(original.sha256, SHA256.hash(data: original.png).map { String(format: "%02x", $0) }.joined())
    XCTAssertEqual(project.layers[0].content, .image(original.png))
    XCTAssertNotNil(project.layers[0].appIconBounds)
    try original.validate()
    try project.save(to: file)
    let bytes = try Data(contentsOf: file)
    XCTAssertNil(bytes.range(of: Data(first.path.utf8)))
    let occurrence = try XCTUnwrap(bytes.range(of: original.png))
    XCTAssertNil(bytes[occurrence.upperBound...].range(of: original.png))
    project = try IconProject.open(file)
    let layerID = project.layers[0].id
    project.layers[0].opacity = 0.3
    try project.importArtwork(from: second, replacing: 0, fitAppIcons: false)
    XCTAssertEqual(project.layers[0].id, layerID)
    XCTAssertEqual(project.layers[0].opacity, 0.3)
    XCTAssertNil(project.layers[0].appIconBounds)
    XCTAssertNotEqual(project.layers[0].content, .image(original.png))
    XCTAssertEqual(project.appIconBackups, [original])
    try project.importArtwork(from: root.appendingPathComponent("Tests/fixtures/alpha-bands.png"), replacing: 0)
    project.layers.removeAll()
    project.template = .application
    XCTAssertEqual(project.version, 3)
    try project.save(to: file)
    let reopened = try IconProject.open(file)
    XCTAssertEqual(reopened, project)
    XCTAssertEqual(reopened.appIconBackups, [original])
  }

  func testBackupNameFallbackAndFailedReplacementAreIndependentOfLayerImport() throws {
    let app = try sampleApp(identifier: nil)
    let file = app.appendingPathComponent("legacy.iconkiln")
    var project = IconProject()
    project.layers = [try IconLayer.importing(app), IconLayer(name: "Text", content: .text("A"))]
    try project.save(to: file)
    let legacy = try IconProject.open(file)
    XCTAssertTrue(legacy.appIconBackups.isEmpty)
    XCTAssertEqual(legacy.version, 2)
    XCTAssertThrowsError(try project.importArtwork(from: app, replacing: 1))
    XCTAssertThrowsError(try project.importArtwork(from: app, replacing: 2))
    XCTAssertEqual(project, legacy)
    try project.importArtwork(from: app, replacing: 0, fitAppIcons: false)
    try project.importArtwork(from: app)
    XCTAssertEqual(project.layers.count, 3)
    XCTAssertEqual(project.appIconBackups.count, 1)
    XCTAssertNil(project.appIconBackups[0].bundleIdentifier)
    XCTAssertNil(project.appIconBackups[0].version)
    try project.importArtwork(from: sampleApp(identifier: nil))
    XCTAssertEqual(project.appIconBackups.count, 2)
    try project.save(to: file)
    XCTAssertEqual(try IconProject.open(file), project)
  }

  func testInvalidOrMislabeledBackupsCannotBeOpened() throws {
    let app = try sampleApp(identifier: "test.Sample")
    let file = app.appendingPathComponent("test.iconkiln")
    var project = IconProject()
    try project.importArtwork(from: app)
    project.exportFormat = .composer // Migration must not rewrite a forged version.
    try project.save(to: file)
    let plist = try XCTUnwrap(
      PropertyListSerialization.propertyList(from: Data(contentsOf: file), format: nil) as? [String: Any])
    let original = try XCTUnwrap((plist["backups"] as? [[String: Any]])?.first)
    func write(_ backups: [[String: Any]]?, version: Int = 3) throws {
      var modified = plist
      modified["backups"] = backups
      modified["version"] = version
      try PropertyListSerialization.data(fromPropertyList: modified, format: .binary, options: 0)
        .write(to: file)
    }
    for version in [1, 2, 4] {
      try write([original], version: version)
      XCTAssertThrowsError(try IconProject.open(file))
    }
    try write(nil)
    XCTAssertThrowsError(try IconProject.open(file))
    try write([])
    XCTAssertThrowsError(try IconProject.open(file))
    try write([original, original])
    XCTAssertThrowsError(try IconProject.open(file))
    for (key, value) in [
      ("bundleIdentifier", "test/Invalid"), ("name", "../private.app"), ("name", "image.png"),
      ("version", "a\nb"), ("sha256", String(repeating: "0", count: 64)),
    ] {
      var invalid = original
      invalid[key] = value
      try write([invalid])
      XCTAssertThrowsError(try IconProject.open(file), key)
    }
    let wrongSize = try Data(contentsOf: root.appendingPathComponent("Tests/fixtures/alpha-bands.png"))
    for data in [wrongSize, Data("not a PNG".utf8)] {
      var invalid = original
      invalid["png"] = data
      invalid["sha256"] = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
      try write([invalid])
      XCTAssertThrowsError(try IconProject.open(file))
    }
    let many = (1...17).map { n -> [String: Any] in
      var copy = original
      copy["bundleIdentifier"] = "test.\(n)"
      return copy
    }
    try write(many)
    XCTAssertThrowsError(try IconProject.open(file))
    try write(Array(many.prefix(16)))
    var full = try IconProject.open(file)
    XCTAssertEqual(full.appIconBackups.count, 16)
    let snapshot = full
    XCTAssertThrowsError(try full.importArtwork(from: app, replacing: 0))
    XCTAssertEqual(full, snapshot)
  }

  func testBackupByteBudgetCountsSharedPNGsSeparatelyFromLayers() throws {
    // A noisy icon reaches the byte budget before the count limit. Give each
    // backup a distinct ID but let the binary plist reuse a single PNG.
    let context = try Artwork.bitmap(1024, 1024)
    let pixels = try XCTUnwrap(context.data?.assumingMemoryBound(to: UInt32.self))
    var seed: UInt32 = 1
    for i in 0..<(1024 * 1024) {
      seed = seed &* 1664525 &+ 1013904223
      pixels[i] = (seed >> 8) | 0xff000000
    }
    let png = try Artwork.png(XCTUnwrap(context.makeImage()))
    let count = IconProject.assetLimit / png.count
    XCTAssertTrue((1..<16).contains(count))
    let digest = SHA256.hash(data: png).map { String(format: "%02x", $0) }.joined()
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: file) }
    var project = IconProject()
    project.layers = (0..<count).map { IconLayer(name: "\($0)", content: .image(png)) }
    try project.save(to: file)
    var plist = try XCTUnwrap(
      PropertyListSerialization.propertyList(from: Data(contentsOf: file), format: nil) as? [String: Any])
    plist["version"] = 3
    func write(_ n: Int) throws {
      plist["backups"] = (0..<n).map {
        ["name": "\($0).app", "bundleIdentifier": "test.\($0)", "png": png, "sha256": digest] as [String: Any]
      }
      try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0).write(to: file)
    }
    try write(count)
    XCTAssertEqual(try IconProject.open(file).appIconBackups.count, count)
    try write(count + 1)
    XCTAssertThrowsError(try IconProject.open(file))
  }

  // Build a real dual-declaration app without shipping any third-party artwork.
  private func makeCatalogApplication(_ icon: CGImage) throws -> URL {
    let name = "OS X TestIcon"
    let app = try makeApplication(icon: name, catalogName: name)
    let resources = app.appendingPathComponent("Contents/Resources")
    let catalog = app.appendingPathComponent("Test.xcassets")
    let set = catalog.appendingPathComponent(name + ".appiconset")
    try FileManager.default.createDirectory(at: set, withIntermediateDirectories: true)
    try Artwork.png(icon).write(to: set.appendingPathComponent("mark.png"))
    let contents = """
      {"info":{"author":"xcode","version":1},"images":[
        {"filename":"mark.png","scale":"2x","idiom":"mac","size":"512x512"}
      ]}
      """
    try Data(contents.utf8).write(to: set.appendingPathComponent("Contents.json"))
    let compiler = Process()
    compiler.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    compiler.arguments = [
      "actool", catalog.path, "--compile", resources.path, "--platform", "macosx",
      "--minimum-deployment-target", "14.0", "--app-icon", name, "--target-device", "mac",
      "--output-partial-info-plist", app.appendingPathComponent("Partial.plist").path,
    ]
    compiler.standardOutput = FileHandle.nullDevice
    try compiler.run()
    compiler.waitUntilExit()
    XCTAssertEqual(compiler.terminationStatus, 0)
    for file in ["Assets.car", name + ".icns"] {
      XCTAssertTrue(FileManager.default.fileExists(atPath: resources.appendingPathComponent(file).path))
    }
    return app
  }

  func testCatalogCutoutKeepsTransparentCornersAndGrayArtworkWithEitherFitSetting() throws {
    let icon = try Artwork.bitmap(1024, 1024)
    let face = CGRect(x: 62, y: 62, width: 900, height: 900)
    icon.setFillColor(CGColor(gray: 0, alpha: 0.28))
    icon.fillEllipse(in: face.offsetBy(dx: 0, dy: -5))
    icon.setFillColor(Ink(190, 190, 190).cg)
    icon.fillEllipse(in: face)
    icon.clear(CGRect(x: 400, y: 400, width: 224, height: 224))
    let app = try makeCatalogApplication(XCTUnwrap(icon.makeImage()))

    let fitted = try IconLayer.importing(app)
    let original = try IconLayer.importing(app, fitAppIcons: false)
    XCTAssertEqual(original.content, fitted.content)
    XCTAssertNil(original.appIconBounds)
    XCTAssertEqual(fitted.appIconBounds, face)
    // The same shadow on a standalone file keeps its established framing.
    let standalone = try makeApplication(icon: "Ring.png")
    try Artwork.png(XCTUnwrap(icon.makeImage()))
      .write(to: standalone.appendingPathComponent("Contents/Resources/Ring.png"))
    XCTAssertEqual(try IconLayer.importing(standalone).appIconBounds,
                   CGRect(x: 62, y: 62, width: 900, height: 905))
    guard case .image(let source) = fitted.content else { return XCTFail("Missing icon") }
    func checkCutout(_ png: Data) throws {
      let pixels = try Artwork.bitmap(1024, 1024)
      pixels.draw(try Artwork.image(png, maximum: 1024), in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
      let bytes = try XCTUnwrap(pixels.data?.assumingMemoryBound(to: UInt8.self))
      XCTAssertEqual(bytes[(120 * 1024 + 120) * 4 + 3], 0)
      XCTAssertEqual(bytes[(512 * 1024 + 512) * 4 + 3], 0)
      let gray = (512 * 1024 + 300) * 4
      XCTAssertEqual((0..<4).map { bytes[gray + $0] }, [190, 190, 190, 255])
    }
    try checkCutout(source)
    var project = IconProject()
    project.template = .application
    project.layers = [fitted]
    let file = app.appendingPathComponent("test.iconkiln")
    try project.save(to: file)
    let reopened = try IconProject.open(file)
    XCTAssertEqual(reopened, project)
    for materials in [false, true] {
      let dir = app.appendingPathComponent(materials ? "Layers" : "AppIcon.icon")
      try LayeredExport.writeDirectory(reopened, materials: materials, to: dir)
      try checkCutout(Data(contentsOf: dir.appendingPathComponent("Assets/layer-01.png")))
      if materials {
        XCTAssertEqual(try Data(contentsOf: dir.appendingPathComponent("Sources/layer-01.png")), source)
      }
    }
  }

  func testCatalogRoundedSquareKeepsFinderAppearance() throws {
    let icon = try Artwork.bitmap(1024, 1024)
    icon.setFillColor(Ink(190, 190, 190).cg)
    icon.addPath(CGPath(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824),
                        cornerWidth: 186, cornerHeight: 186, transform: nil))
    icon.fillPath()
    let app = try makeCatalogApplication(XCTUnwrap(icon.makeImage()))
    let layer = try IconLayer.importing(app)
    let finder = NSWorkspace.shared.icon(forFile: app.path)
    let reference = try Artwork.bitmap(1024, 1024)
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = NSGraphicsContext(cgContext: reference, flipped: false)
    finder.draw(in: CGRect(x: 0, y: 0, width: 1024, height: 1024), from: .zero, operation: .sourceOver, fraction: 1)
    XCTAssertEqual(layer.content, .image(try Artwork.png(XCTUnwrap(reference.makeImage()))))
  }

  func testNearlySquareCatalogArtworkKeepsOpeningsAndPartialAlpha() throws {
    let face = CGRect(x: 100, y: 100, width: 824, height: 824)
    func sample(width: CGFloat = 824, radius: CGFloat = 186, alpha: CGFloat = 1,
                hole: Bool = false) throws -> IconLayer {
      let icon = try Artwork.bitmap(1024, 1024)
      let rect = CGRect(origin: face.origin, size: CGSize(width: width, height: face.height))
      icon.setFillColor(CGColor(gray: 0.65, alpha: alpha))
      icon.addPath(CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
      icon.fillPath()
      if hole { icon.clear(CGRect(x: 490, y: 490, width: 44, height: 44)) }
      let app = try makeCatalogApplication(XCTUnwrap(icon.makeImage()))
      let fitted = try IconLayer.importing(app)
      XCTAssertEqual(fitted.appIconBounds, rect)
      XCTAssertEqual(try IconLayer.importing(app, fitAppIcons: false).content, fitted.content)
      return fitted
    }

    func alpha(_ layer: IconLayer, at point: Int) throws -> UInt8 {
      guard case .image(let png) = layer.content else { throw PNGError.invalidFile }
      let pixels = try Artwork.bitmap(1024, 1024)
      pixels.draw(try Artwork.image(png, maximum: 1024), in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
      return try XCTUnwrap(pixels.data?.assumingMemoryBound(to: UInt8.self))[(point * 1024 + point) * 4 + 3]
    }

    // All four occupy more than 90% of their bounding square.
    XCTAssertEqual(try alpha(sample(hole: true), at: 512), 0)
    XCTAssertEqual(try alpha(sample(radius: 276), at: 170), 0)
    XCTAssertEqual(try alpha(sample(width: 768, radius: 0), at: 880), 0)
    XCTAssertEqual(try alpha(sample(alpha: 0.4), at: 512), 102, accuracy: 1)
  }

  func testApplicationImportUsesTheDeclaredTransparentIcon() throws {
    let app = try makeApplication(icon: "Legacy")
    let resources = app.appendingPathComponent("Contents/Resources")
    var source = IconProject()
    source.template = .original
    let mark = try Artwork.bitmap(1024, 1024)
    mark.setFillColor(CGColor(gray: 0.5, alpha: 0.5))
    mark.fill(CGRect(x: 200, y: 300, width: 450, height: 350))
    let gray = try Artwork.png(XCTUnwrap(mark.makeImage()))
    source.layers = [IconLayer(name: "Gray", content: .image(gray))]
    try ClassicExport.icns.write(project: source, preview: source.render(edge: source.size),
                                 to: resources.appendingPathComponent("Legacy.icns"))

    let layer = try IconLayer.importing(app)
    guard case .image(let png) = layer.content else { return XCTFail("Expected image") }
    let expected = try source.render(edge: 1024)
    let actual = try Artwork.image(png, maximum: 1024)
    XCTAssertEqual(actual.width, 1024)
    func samples(_ data: Data) throws -> Data {
      let ctx = try Artwork.bitmap(1024, 1024)
      ctx.draw(try Artwork.image(data, maximum: 1024), in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
      return Data(bytes: try XCTUnwrap(ctx.data), count: 1024 * 1024 * 4)
    }
    XCTAssertTrue(try samples(png) == samples(expected))
  }

  func testAppIconFitsOffCenterTranslucentFaceOnlyOnAppCanvas() throws {
    let app = try makeApplication(icon: "Face.png")
    let mark = try Artwork.bitmap(1024, 1024)
    mark.setBlendMode(.copy)
    mark.setFillColor(CGColor(gray: 0, alpha: 0.025))
    mark.fill(CGRect(x: 48, y: 128, width: 832, height: 832))
    mark.setFillColor(CGColor(gray: 1, alpha: 0.2))
    mark.fill(CGRect(x: 128, y: 256, width: 640, height: 640))
    try Artwork.png(XCTUnwrap(mark.makeImage()))
      .write(to: app.appendingPathComponent("Contents/Resources/Face.png"))

    let fitted = try IconLayer.importing(app)
    let original = try IconLayer.importing(app, fitAppIcons: false)
    XCTAssertEqual(fitted.content, original.content)
    XCTAssertEqual(fitted.appIconBounds, CGRect(x: 128, y: 128, width: 640, height: 640))
    XCTAssertNil(original.appIconBounds)
    var project = IconProject()
    project.layers = [original]
    XCTAssertTrue(project.hasAppBackground)
    let folder = try project.render(edge: 128)
    project.layers = [fitted]
    XCTAssertEqual(try project.render(edge: 128), folder)
    project.template = .application
    XCTAssertFalse(project.hasAppBackground)
    let file = app.appendingPathComponent("saved.iconkiln")
    try project.save(to: file)
    XCTAssertEqual(try IconProject.open(file), project)

    func alpha(_ data: Data, x: Int, y: Int) throws -> UInt8 {
      let pixels = try Artwork.bitmap(1024, 1024)
      pixels.draw(try Artwork.image(data, maximum: 1024), in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
      return try XCTUnwrap(pixels.data?.assumingMemoryBound(to: UInt8.self))[(y * 1024 + x) * 4 + 3]
    }
    let preview = try project.render(edge: 1024, layeredPreview: true)
    XCTAssertEqual(try alpha(preview, x: 0, y: 0), 51, accuracy: 1)
    XCTAssertEqual(try alpha(preview, x: 1023, y: 1023), 51, accuracy: 1)
    for materials in [false, true] {
      let output = app.appendingPathComponent(materials ? "Layers" : "Test.icon")
      try LayeredExport.writeDirectory(project, materials: materials, to: output)
      XCTAssertEqual(try Data(contentsOf: output.appendingPathComponent("Assets/layer-01.png")), preview)
      if materials {
        let raw = try Data(contentsOf: output.appendingPathComponent("Sources/layer-01.png"))
        XCTAssertEqual(.image(raw), original.content)
        let data = try Data(contentsOf: output.appendingPathComponent("layers.json"))
        let manifest = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let layer = try XCTUnwrap((manifest["layers"] as? [[String: Any]])?.first)
        XCTAssertEqual(layer["appIconBounds"] as? [String: Int],
                       ["x": 128, "y": 128, "width": 640, "height": 640])
      }
    }
    project.padding = 0.1
    let padded = try project.render(edge: 1024, layeredPreview: true)
    XCTAssertEqual(try alpha(padded, x: 0, y: 0), 0)
    project.layers.removeAll()
    XCTAssertTrue(project.hasAppBackground)
    project.appBackgroundColor = Ink(12, 34, 56)
    project.layers.append(fitted)
    XCTAssertTrue(project.hasAppBackground)
  }

  func testLegacyAppColorSurvivesNewImportsAndInvalidSnapshotBoundsAreRejected() throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: url) }
    var legacy = IconProject()
    legacy.template = .application
    legacy.background = Ink(10, 20, 30)
    legacy.layers = [IconLayer(name: "Logo", content: .text("K"))]
    try legacy.save(to: url)
    var reopened = try IconProject.open(url)
    let finder = URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app")
    reopened.layers.append(try IconLayer.importing(finder))
    XCTAssertTrue(reopened.hasAppBackground)
    XCTAssertEqual(reopened.appBackgroundColor, legacy.background)
    for asset in ["Tests/fixtures/alpha-bands.png", "Experiments/AppleIcon/Samples/front.svg"] {
      reopened.layers[1].content = try IconLayer.importing(root.appendingPathComponent(asset)).content
      try reopened.save(to: url)
      XCTAssertThrowsError(try IconProject.open(url))
    }
    reopened.layers[1].appIconBounds = CGRect(x: 1020, y: 0, width: 8, height: 12)
    XCTAssertThrowsError(try reopened.validated())
  }

  func testRasterAndStaticVectorImport() throws {
    let svg = root.appendingPathComponent("Experiments/AppleIcon/Samples/front.svg")
    let layer = try IconLayer.importing(svg)
    var project = IconProject()
    project.layers = [layer]
    let png = try project.render(edge: 128)
    let image = try Artwork.image(png, maximum: 128)
    XCTAssertEqual(image.width, 128)
    let jpeg = NSMutableData()
    let output = try XCTUnwrap(
      CGImageDestinationCreateWithData(jpeg, UTType.jpeg.identifier as CFString, 1, nil))
    CGImageDestinationAddImage(output, image, nil)
    XCTAssertTrue(CGImageDestinationFinalize(output))
    XCTAssertEqual(try Artwork.image(jpeg as Data, maximum: 64).width, 64)

    for input in [
      "<svg width='16' height='16'><image href='https://example.org/a'/></svg>",
      "<svg width='16' height='16'><script/></svg>",
      "<!DOCTYPE svg><svg width='16' height='16'/>",
    ] {
      XCTAssertThrowsError(try Artwork.image(Data(input.utf8), maximum: 64))
    }
  }

  func testRemovingCornerColorKeepsOtherPixels() throws {
    let source = try Artwork.bitmap(4, 4)
    source.setFillColor(Ink(220, 80, 64).cg)
    source.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
    source.setFillColor(Ink(40, 60, 80).cg)
    source.fill(CGRect(x: 1, y: 1, width: 2, height: 2))
    let original = try XCTUnwrap(source.makeImage())
    let cutout = try XCTUnwrap(Artwork.clearingCornerColor(original))
    let result = try Artwork.bitmap(4, 4)
    result.draw(cutout, in: CGRect(x: 0, y: 0, width: 4, height: 4))
    let pixels = try XCTUnwrap(result.data?.assumingMemoryBound(to: UInt8.self))
    XCTAssertEqual(pixels[3], 0)
    XCTAssertEqual(pixels[4 * 5 + 3], 255)
    XCTAssertEqual(pixels[4 * 5], 40)
  }

  func testSmallICNSSlotsPreserveTranslucentEdges() throws {
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: dir) }
    var project = IconProject()
    project.template = .folder
    let icon = dir.appendingPathComponent("sample.icns")
    try ClassicExport.icns.write(project: project, preview: project.render(edge: 1024), to: icon)
    let output = dir.appendingPathComponent("decoded.iconset")
    let tool = Process()
    tool.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
    tool.arguments = ["-c", "iconset", icon.path, "-o", output.path]
    try tool.run()
    tool.waitUntilExit()
    XCTAssertEqual(tool.terminationStatus, 0)
    let slot = try Data(contentsOf: output.appendingPathComponent("icon_256x256.png"))
    let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(Artwork.rasterSource(slot), 0, nil))
    XCTAssertEqual(image.width, 256)
    XCTAssertEqual(image.height, 256)
    for edge in [16, 32] {
      func pixels(_ data: Data) throws -> Data {
        let image = try Artwork.image(data, maximum: edge)
        let ctx = try Artwork.bitmap(edge, edge)
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: edge, height: edge))
        return Data(bytes: try XCTUnwrap(ctx.data), count: edge * edge * 4)
      }
      let member = output.appendingPathComponent("icon_\(edge)x\(edge).png")
      XCTAssertEqual(try pixels(Data(contentsOf: member)), try pixels(project.render(edge: edge)))
    }
  }

  func testProjectLimitsAndInvalidVersion() throws {
    var project = IconProject()
    project.layers = [IconLayer(name: "A", content: .text("A"))]
    project.layers[0].x = .infinity
    XCTAssertThrowsError(try project.validated())
    project.layers[0].x = 0
    project.layers.append(project.layers[0])
    XCTAssertThrowsError(try project.validated())
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: url) }
    let encoder = PropertyListEncoder()
    encoder.outputFormat = .binary
    var future = IconProject()
    future.exportFormat = .composer // Template migration must not rewrite an unknown version.
    let data = try encoder.encode(future)
    var plist = try XCTUnwrap(
      PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
    plist["version"] = 8
    try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0).write(
      to: url)
    XCTAssertThrowsError(try IconProject.open(url))
  }
}
