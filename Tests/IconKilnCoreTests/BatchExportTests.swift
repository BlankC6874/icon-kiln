import Foundation
import XCTest

@testable import IconKilnCore

final class BatchExportTests: XCTestCase {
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
    XCTAssertTrue(try template.layers[0].trimTransparency())
    for input in try BatchInput.plan([full, padded], format: .png) {
      _ = try await input.write(template: template, format: .png, to: files.directory)
      XCTAssertEqual(try Data(contentsOf: files.directory.appendingPathComponent(input.filename)), expected)
    }
    XCTAssertEqual(template.layers[0].trimmedBounds, CGRect(x: 64, y: 0, width: 192, height: 128))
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
