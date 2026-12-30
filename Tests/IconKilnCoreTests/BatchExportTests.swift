import Foundation
import XCTest

@testable import IconKilnCore

final class BatchExportTests: XCTestCase {
  func testExplicitTargetFollowsReorderingAndFailsClosedIfUnavailable() async throws {
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    let svg = fixture.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("Experiments/AppleIcon/Samples/front.svg")
    let files = try BatchFiles()
    var project = IconProject()
    project.template = .original
    let first = try IconLayer.importing(fixture)
    var other = first.duplicated()
    other.x = 0.3
    project.layers = [first, other]
    let input = try BatchInput.plan([svg], format: .png, replacementID: first.id)[0]
    project.layers.swapAt(0, 1)
    _ = try await input.write(template: project, format: .png, to: files.directory)
    var expected = project
    try expected.layers[1].replaceImage(from: svg, fitAppIcons: true)
    let image = try Data(contentsOf: files.directory.appendingPathComponent(input.filename))
    XCTAssertEqual(image, try expected.render(edge: expected.size))
    for i in 0..<4 {
      var invalid = project
      if i == 0 { invalid.layers[1].isVisible = false }
      if i == 1 { invalid.layers[1].content = .text("X") }
      if i == 2 { invalid.layers.removeLast() }
      if i == 3 { invalid.layers[1].isLocked = true }
      do {
        let fresh = try BatchFiles()
        _ = try await input.write(template: invalid, format: .png, to: fresh.directory)
        XCTFail("An explicit target cannot silently fall back to another layer.")
      } catch let EditorError.message(reason) {
        XCTAssertEqual(reason, localized("Choose a visible, unlocked image layer."))
      }
    }
  }

  func testBatchSkipsLockedImagesAndNeverSilentlyAddsBehindOne() async throws {
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    let svg = fixture.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("Experiments/AppleIcon/Samples/front.svg")
    let files = try BatchFiles()
    let inputs = try BatchInput.plan([svg, svg], format: .png)
    var project = IconProject()
    project.template = .original
    var fixed = try IconLayer.importing(fixture)
    fixed.isLocked = true
    var variable = fixed.duplicated()
    variable.x = 0.3
    project.layers = [fixed, variable]
    XCTAssertEqual(project.batchImageIndex, 1)
    _ = try await inputs[0].write(template: project, format: .png, to: files.directory)
    var expected = project
    try expected.importArtwork(from: svg, replacing: 1)
    XCTAssertEqual(try Data(contentsOf: files.directory.appendingPathComponent(inputs[0].filename)),
                   try expected.render(edge: expected.size))
    project.layers[1].isLocked = true
    XCTAssertNil(project.batchImageIndex)
    do {
      _ = try await inputs[1].write(template: project, format: .png, to: files.directory)
      XCTFail("All visible images are locked.")
    } catch let EditorError.message(reason) {
      XCTAssertEqual(reason, localized("Unlock a visible image layer before choosing inputs."))
    }
    XCTAssertFalse(FileManager.default.fileExists(atPath: files.directory.appendingPathComponent(inputs[1].filename).path))
  }

  func testBatchOrderingNamesAndLimit() throws {
    let names = ["logo.png", "LOGO.svg", "logo-2.jpg", "logo.png"]
    let plan = try BatchInput.plan(names.map { URL(fileURLWithPath: $0) }, format: .png)
    XCTAssertEqual(plan.map(\.filename), ["logo.png", "LOGO-2.png", "logo-2-2.png", "logo-3.png"])
    // Default APFS treats e.g. micro sign and Greek mu as the same filename.
    let aliases = ["µ.png", "μ.svg", "Straße.jpg", "STRASSE.png", "Σ.png", "ς.svg"]
    let folded = try BatchInput.plan(aliases.map { URL(fileURLWithPath: $0) }, format: .png)
    XCTAssertEqual(folded.map(\.filename), ["µ.png", "μ-2.png", "Straße.png", "STRASSE-2.png", "Σ.png", "ς-2.png"])
    XCTAssertThrowsError(try BatchInput.plan([], format: .png))
    XCTAssertThrowsError(
      try BatchInput.plan(Array(repeating: plan[0].source, count: 33), format: .png))
  }

  func testBatchPreviewsUsePublishedPixelsOrTheUnmaskedLayeredCanvas() async throws {
    func extract(_ zip: URL, to destination: URL) throws {
      let unzip = Process()
      unzip.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
      unzip.arguments = ["-q", zip.path, "-d", destination.path]
      try unzip.run()
      unzip.waitUntilExit()
      XCTAssertEqual(unzip.terminationStatus, 0)
    }
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    for format in ExportFormat.allCases {
      let files = try BatchFiles()
      let root = files.directory.deletingLastPathComponent()
      let source = root.appendingPathComponent("bands.png")
      try FileManager.default.copyItem(at: fixture, to: source)
      var project = IconProject()
      project.template = format.layered ? .application : .original
      project.size = 128
      project.layers = [try IconLayer.importing(source), IconLayer(name: "Caption", content: .text("K"))]
      project.layers[0].scale = 0.8
      try project.layers[0].trimTransparency()
      project.layers[1].composerTint = Ink(225, 25, 86)
      let input = try BatchInput.plan([source], format: format)[0]
      let result = try await input.writeWithPreview(template: project, format: format, to: files)
      try FileManager.default.removeItem(at: source)

      let output = files.directory.appendingPathComponent(input.filename)
      let data = try Data(contentsOf: output)
      XCTAssertEqual(result.bytes, data.count)
      XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: files.directory.path), [input.filename])
      let full = try files.preview(for: input, format: format)
      let edge = format == .png ? 128 : 1024
      XCTAssertEqual(full, try project.render(edge: edge, layeredPreview: format.layered))
      let thumb = try XCTUnwrap(result.thumbnail)
      XCTAssertEqual(try Artwork.decodedImage(thumb, maximum: 96).size, CGSize(width: 96, height: 96))
      XCTAssertEqual(thumb, try Artwork.png(Artwork.image(full, maximum: 96)))
      switch format {
      case .png:
        XCTAssertEqual(full, data)
      case .icns:
        // The final ic10 chunk stores the 512@2x PNG verbatim.
        XCTAssertEqual(data.suffix(full.count), full)
      case .iconset:
        try extract(output, to: root)
        XCTAssertEqual(full, try Data(contentsOf: root.appendingPathComponent("Icon.iconset/icon_512x512@2x.png")))
      case .composer, .materials:
        // There is no Apple render for these archives. The preview must stay outside the saved ZIP.
        let archive = root.appendingPathComponent("batch.zip")
        try files.save(to: archive)
        let unpacked = root.appendingPathComponent("unpacked")
        try extract(archive, to: unpacked)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: unpacked.path), ["Icons"])
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: unpacked.appendingPathComponent("Icons").path),
                       [input.filename])
      }
    }
  }

  func testBatchPreservesAdaptiveDocumentLabelAndRetinaLayout() async throws {
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    var template = IconProject()
    template.template = .adaptiveDocument
    template.documentExtension = "STL"
    template.size = 64
    var expected = template
    expected.layers = [try IconLayer.importing(fixture)]
    let standalone = try expected.render(edge: 64)
    let retina = try expected.render(edge: 64, pointSize: 32)
    XCTAssertNotEqual(standalone, retina)
    for format in [ExportFormat.png, .icns] {
      let files = try BatchFiles()
      let input = try BatchInput.plan([fixture], format: format)[0]
      let result = try await input.writeWithPreview(template: template, format: format, to: files)
      XCTAssertNotNil(result.thumbnail)
      let output = try Data(contentsOf: files.directory.appendingPathComponent(input.filename))
      let preview = try files.preview(for: input, format: format)
      if format == .png {
        XCTAssertEqual(output, standalone)
        XCTAssertEqual(preview, standalone)
      } else {
        // ICNS stores the 32 pt @2x and 512 pt @2x PNGs verbatim.
        XCTAssertNotNil(output.range(of: retina))
        XCTAssertEqual(preview, try expected.render(edge: 1024))
        XCTAssertEqual(output.suffix(preview.count), preview)
      }
    }
  }

  func testPreviewCacheFailureCannotInvalidatePublishedOutput() async throws {
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    let files = try BatchFiles()
    let input = try BatchInput.plan([fixture], format: .icns)[0]
    let blocked = files.directory.deletingLastPathComponent().appendingPathComponent(input.id.uuidString + ".png")
    try FileManager.default.createDirectory(at: blocked, withIntermediateDirectories: false)
    var project = IconProject()
    project.template = .original
    let result = try await input.writeWithPreview(template: project, format: .icns, to: files)
    XCTAssertNil(result.thumbnail)
    XCTAssertThrowsError(try files.preview(for: input, format: .icns))
    let icon = try Data(contentsOf: files.directory.appendingPathComponent(input.filename))
    XCTAssertEqual(result.bytes, icon.count)
    XCTAssertTrue(icon.starts(with: Data("icns".utf8)))
  }

  func testBatchReplacesOnlyVisibleImagesAndIgnoresHiddenLayersAtCapacity() async throws {
    let files = try BatchFiles()
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    let inputs = try BatchInput.plan([fixture, fixture], format: .png)
    var project = IconProject()
    project.template = .original
    let image = try IconLayer.importing(fixture)
    project.layers = [image]
    let expected = try project.render(edge: project.size)
    var hidden = image.duplicated()
    hidden.isVisible = false
    hidden.opacity = 0.1
    project.layers = (0..<IconProject.layerLimit).map { _ in hidden.duplicated() }
    XCTAssertNil(project.batchImageIndex)
    _ = try await inputs[0].write(template: project, format: .png, to: files.directory)
    XCTAssertEqual(try Data(contentsOf: files.directory.appendingPathComponent(inputs[0].filename)), expected)
    project.layers[3] = image
    project.layers[3].scale = 0.7
    XCTAssertEqual(project.batchImageIndex, 3)
    _ = try await inputs[1].write(template: project, format: .png, to: files.directory)
    XCTAssertEqual(try Data(contentsOf: files.directory.appendingPathComponent(inputs[1].filename)),
                   try project.render(edge: project.size))
  }

  func testBatchTrimsEachReplacementIndependentlyAndPreservesLayerAdjustments() async throws {
    let files = try BatchFiles()
    let root = files.directory.deletingLastPathComponent()
    let padded = root.appendingPathComponent("padded.svg")
    let full = root.appendingPathComponent("full.svg")
    try Data("""
      <svg width="128" height="128"><rect x="48" y="16" width="64" height="32" fill="red"/></svg>
      """.utf8).write(to: padded)
    try Data("""
      <svg width="64" height="32"><rect width="64" height="32" fill="red"/></svg>
      """.utf8).write(to: full)
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    var template = IconProject()
    template.template = .original
    template.layers = [try IconLayer.importing(fixture)]
    template.layers[0].scale = 0.75
    template.layers[0].y = 0.125
    var reference = template
    try reference.importArtwork(from: full, replacing: 0)
    let expected = try reference.render(edge: reference.size)
    template.layers[0].removeBackground = true
    XCTAssertTrue(try template.layers[0].trimTransparency())
    for input in try BatchInput.plan([full, padded], format: .png) {
      _ = try await input.write(template: template, format: .png, to: files.directory)
      XCTAssertEqual(try Data(contentsOf: files.directory.appendingPathComponent(input.filename)), expected)
    }
    XCTAssertEqual(template.layers[0].trimmedBounds, CGRect(x: 64, y: 0, width: 192, height: 128))
    XCTAssertTrue(template.layers[0].removeBackground)
  }

  func testBatchUsesEachInputsOwnAppIconBounds() async throws {
    let files = try BatchFiles()
    let app = URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app")
    let png = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fixtures/alpha-bands.png")
    var template = IconProject()
    template.template = .application
    template.layers = [try IconLayer.importing(app)]
    template.layers[0].scale = 0.75
    let inputs = try BatchInput.plan([png, app, app, app, png], format: .materials)
    for (index, input) in inputs.enumerated() {
      let enabled = index != 1
      if index == 3 { template.appBackgroundColor = Ink(237, 105, 40) }
      _ = try await input.write(template: template, format: .materials, to: files.directory, fitAppIcons: enabled)
      let unzip = Process()
      let pipe = Pipe()
      unzip.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
      unzip.arguments = ["-p", files.directory.appendingPathComponent(input.filename).path, "Icon-Layers/layers.json"]
      unzip.standardOutput = pipe
      try unzip.run()
      let data = pipe.fileHandleForReading.readDataToEndOfFile()
      unzip.waitUntilExit()
      XCTAssertEqual(unzip.terminationStatus, 0)
      let manifest = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
      let layer = try XCTUnwrap((manifest["layers"] as? [[String: Any]])?.first)
      let fitted = enabled && input.source == app
      XCTAssertEqual(layer["appIconBounds"] != nil, fitted)
      let background = manifest["backgroundAutomaticGradient"] as? String
      XCTAssertEqual(background == nil, fitted && index < 3)
      if index >= 3 { XCTAssertEqual(background, template.background.composerColor) }
      XCTAssertEqual(layer["scale"] as? Double, 0.75)
    }
  }

  func testOverBudgetOrConflictingOutputCannotReplaceEarlierSuccess() async throws {
    let files = try BatchFiles()
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    let inputs = try BatchInput.plan([fixture, fixture], format: .png)
    var template = IconProject()
    template.template = .original
    let first = try await inputs[0].write(template: template, format: .png, to: files.directory)
    let original = files.directory.appendingPathComponent(inputs[0].filename)
    let bytes = try Data(contentsOf: original)
    XCTAssertEqual(first, bytes.count)
    do {
      _ = try await inputs[1].write(
        template: template, format: .png, to: files.directory, remainingBytes: first - 1)
      XCTFail("Expected the quota to reject the second output")
    } catch { XCTAssertTrue(error is EditorError) }
    XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: files.directory.path), [inputs[0].filename])
    _ = try await inputs[1].write(
      template: template, format: .png, to: files.directory, remainingBytes: first)
    template.size = 128
    do {
      _ = try await inputs[0].write(template: template, format: .png, to: files.directory)
      XCTFail("A name collision must not replace a completed icon")
    } catch { XCTAssertEqual((error as? CocoaError)?.code, .fileWriteFileExists) }
    XCTAssertEqual(try Data(contentsOf: original), bytes)
  }

  func testFailedItemCanRetryWithoutChangingSuccessfulItem() async throws {
    let files = try BatchFiles()
    let root = files.directory.deletingLastPathComponent()
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent()
      .appendingPathComponent("fixtures/alpha-bands.png")
    let invalid = root.appendingPathComponent("fix-me.png")
    try Data().write(to: invalid)
    let plans = try BatchInput.plan([fixture, invalid], format: .png)
    var template = IconProject()
    var slot = try IconLayer.importing(fixture)
    slot.x = 0.125
    template.layers = [slot, IconLayer(name: "K", content: .text("K"))]
    do {
      _ = try await plans[1].write(template: template, format: .png, to: files.directory)
      XCTFail("Expected invalid input to fail")
    } catch { XCTAssertTrue(error is PNGError) }
    _ = try await plans[0].write(template: template, format: .png, to: files.directory)
    let expected = try template.render(edge: template.size)
    XCTAssertEqual(
      try Data(contentsOf: files.directory.appendingPathComponent(plans[0].filename)), expected)
    try Data(contentsOf: fixture).write(to: invalid)
    _ = try await plans[1].write(template: template, format: .png, to: files.directory)
    XCTAssertEqual(
      try Data(contentsOf: files.directory.appendingPathComponent(plans[1].filename)), expected)
    let archive = root.appendingPathComponent("result.zip")
    try files.save(to: archive)
    XCTAssertGreaterThan(try Data(contentsOf: archive).count, 0)
  }
}
