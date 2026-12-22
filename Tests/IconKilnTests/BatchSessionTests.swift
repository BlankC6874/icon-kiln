import Combine
import Foundation
import IconKilnCore
import XCTest

@testable import IconKiln

@MainActor
final class BatchSessionTests: XCTestCase {
  private var fixture: URL {
    URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("fixtures/alpha-bands.png")
  }

  private func waitForBatch(_ batch: BatchSession) async throws {
    let deadline = ContinuousClock.now + .seconds(15)
    while batch.running || batch.saving {
      guard ContinuousClock.now < deadline else { throw CocoaError(.userCancelled) }
      try await Task.sleep(for: .milliseconds(10))
    }
  }

  func testSummaryUsesBottomImageAndActualExportSize() {
    var template = IconProject()
    template.size = 128
    template.template = .finderCover
    template.layers = [IconLayer(name: "Caption", content: .text("Cat")),
                       IconLayer(name: "Original Photo", content: .image(Data())),
                       IconLayer(name: "Foreground", content: .image(Data()))]
    let png = BatchSession(template: template, format: .png)
    XCTAssertEqual(png.replacementDescription, "2 · Original Photo")
    XCTAssertEqual(png.templateDescription, localized("Folder") + " · " + localized("Cover"))
    XCTAssertTrue(png.formatDescription.contains("128 px"))
    for family in [TemplateFamily.document, .storage] {
      for style in family.styles {
        template.template = style
        let batch = BatchSession(template: template, format: .png)
        XCTAssertEqual(batch.templateDescription, family.title + " · " + style.title)
      }
    }
    for format in [ExportFormat.icns, .iconset] {
      let description = BatchSession(template: template, format: format).formatDescription
      XCTAssertTrue(description.contains("10"))
      XCTAssertTrue(description.contains("16–1024"))
      XCTAssertFalse(description.contains("128"))
    }
    template.template = .application
    XCTAssertEqual(BatchSession(template: template, format: .png).templateDescription, template.template.title)
    for format in [ExportFormat.composer, .materials] {
      let description = BatchSession(template: template, format: format).formatDescription
      XCTAssertTrue(description.contains("1024 × 1024"))
      XCTAssertFalse(description.contains("128"))
    }
    template.layers.removeLast(2)
    for layers in [template.layers, []] {
      template.layers = layers
      let batch = BatchSession(template: template, format: .png)
      XCTAssertEqual(batch.replacementDescription, localized("None. Each image becomes a new bottom layer."))
    }
  }

  func testLockedBatchTargetsRespectVisibleAndEditableRows() async throws {
    var project = IconProject()
    var fixed = try IconLayer.importing(fixture)
    fixed.isLocked = true
    let variable = fixed.duplicated()
    let caption = IconLayer(name: "Text", content: .text("A"))
    project.layers = [fixed, variable, caption]
    let mixed = BatchSession(template: project, format: .png)
    XCTAssertEqual(mixed.targets.map(\.id), [variable.id])
    XCTAssertEqual(mixed.replacementID, variable.id)
    XCTAssertEqual(mixed.replacementDescription, "2 · " + variable.name)
    project.layers[1].isVisible = false
    let locked = BatchSession(template: project, format: .png)
    XCTAssertTrue(locked.targets.isEmpty)
    XCTAssertTrue(locked.template.batchRequiresUnlock)
    XCTAssertEqual(locked.replacementDescription, localized("Unlock a visible image layer before choosing inputs."))
    locked.begin(with: [fixture])
    XCTAssertTrue(locked.rows.isEmpty)
    XCTAssertFalse(locked.running)
    project.layers[0].isVisible = false
    XCTAssertFalse(project.batchRequiresUnlock)
  }

  func testChosenLayerIsFrozenForRetriesAndNavigationSkipsFailures() async throws {
    var template = IconProject()
    template.template = .original
    let bottom = try IconLayer.importing(fixture)
    var hidden = bottom.duplicated()
    hidden.isVisible = false
    var top = bottom.duplicated()
    top.x = 0.2
    top.opacity = 0.55
    template.layers = [bottom, hidden, top, IconLayer(name: "Caption", content: .text("K"))]
    let batch = BatchSession(template: template, format: .png)
    XCTAssertEqual(batch.targets.map(\.id), [top.id, bottom.id])
    XCTAssertEqual(batch.replacementID, bottom.id)
    batch.replacementID = top.id
    let svg = fixture.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("Experiments/AppleIcon/Samples/front.svg")
    let repair = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".svg")
    defer { try? FileManager.default.removeItem(at: repair) }
    batch.begin(with: [svg, repair, svg])
    try await waitForBatch(batch)
    XCTAssertEqual(batch.successes, 2)
    let ids = batch.rows.map(\.id)
    XCTAssertEqual(batch.adjacentSuccess(to: ids[0], step: 1)?.id, ids[2])
    XCTAssertNil(batch.adjacentSuccess(to: ids[0], step: -1))
    XCTAssertEqual(batch.adjacentSuccess(to: ids[2], step: -1)?.id, ids[0])
    XCTAssertNil(batch.adjacentSuccess(to: ids[2], step: 1))
    batch.replacementID = bottom.id
    batch.begin(with: [])
    XCTAssertEqual(batch.rows.map(\.id), ids)
    XCTAssertEqual(batch.replacementDescription, "2 · " + top.name)
    try FileManager.default.copyItem(at: svg, to: repair)
    batch.retry()
    try await waitForBatch(batch)
    XCTAssertEqual(batch.adjacentSuccess(to: ids[0], step: 1)?.id, ids[1])
    try template.layers[2].replaceImage(from: svg, fitAppIcons: true)
    let expected = try template.render(edge: template.size)
    for id in ids {
      let image = await batch.preview(for: id)
      XCTAssertEqual(image, expected)
    }
    batch.begin(with: [svg])
    try await waitForBatch(batch)
    XCTAssertEqual(batch.rows.first?.input.replacementID, bottom.id)
    XCTAssertNil(batch.adjacentSuccess(to: ids[0], step: 1))
  }

  func testCancellationPreservesSavedRowsAndRetriesOnlyUnfinishedItems() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let first = root.appendingPathComponent("µ.png")
    let second = root.appendingPathComponent("μ.svg")
    try FileManager.default.copyItem(at: fixture, to: first)
    let vector = fixture.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
      .appendingPathComponent("Experiments/AppleIcon/Samples/front.svg")
    try FileManager.default.copyItem(at: vector, to: second)
    let batch = BatchSession(template: IconProject(), format: .png)
    // Cancel synchronously on the first success instead of racing the renderer.
    let observer = batch.$rows.first { $0.first?.state == .success }.sink { _ in batch.cancel() }
    batch.begin(with: [first, second, fixture])
    try await waitForBatch(batch)
    observer.cancel()
    XCTAssertEqual(batch.rows.map(\.state), [.success, .cancelled, .cancelled])
    XCTAssertEqual(batch.rows.map(\.input.filename), ["µ.png", "μ-2.png", "alpha-bands.png"])
    let completed = batch.rows[0]
    let thumbnail = try XCTUnwrap(completed.thumbnail)
    XCTAssertNil(batch.rows[1].thumbnail)
    let cancelled = await batch.preview(for: batch.rows[1].id)
    XCTAssertNil(cancelled)
    let preview = await batch.preview(for: completed.id)
    XCTAssertNotNil(preview)
    batch.save(to: root.appendingPathComponent("partial.zip"))
    try await waitForBatch(batch)
    XCTAssertFalse(batch.hasUnsavedResults)
    try FileManager.default.removeItem(at: first)
    batch.retry(batch.rows[1].id)
    try await waitForBatch(batch)
    XCTAssertEqual(batch.rows.map(\.state), [.success, .success, .cancelled])
    XCTAssertTrue(batch.hasUnsavedResults)
    batch.retry()
    try await waitForBatch(batch)
    XCTAssertEqual(batch.successes, 3)
    XCTAssertEqual(batch.rows[0].thumbnail, thumbnail)
    XCTAssertTrue(batch.rows.allSatisfy { $0.thumbnail != nil })
    let preserved = await batch.preview(for: completed.id)
    XCTAssertEqual(preview, preserved, "The original input was deleted before retry")
    batch.save(to: root.appendingPathComponent("complete.zip"))
    try await waitForBatch(batch)
    XCTAssertFalse(batch.hasUnsavedResults)
  }

  func testSaveTracksPartialBatchAndSuccessfulRetry() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let bad = root.appendingPathComponent("repair.png")
    try Data().write(to: bad)
    var template = IconProject()
    template.template = .original
    let batch = BatchSession(template: template, format: .png)
    batch.begin(with: [fixture, bad])
    try await waitForBatch(batch)
    XCTAssertEqual(batch.successes, 1)
    XCTAssertTrue(batch.hasUnsavedResults)

    let first = batch.rows[0].id
    let firstImage = await batch.preview(for: first)
    let failed = await batch.preview(for: batch.rows[1].id)
    XCTAssertNil(failed)
    XCTAssertNil(batch.rows[1].thumbnail)
    XCTAssertNotNil(firstImage)
    batch.begin(with: [])
    XCTAssertEqual(batch.successes, 1)
    var continued = false
    batch.save(to: root.appendingPathComponent("missing/icons.zip")) { continued = true }
    try await waitForBatch(batch)
    XCTAssertFalse(continued)
    XCTAssertNil(batch.exportedURL)
    XCTAssertTrue(batch.hasUnsavedResults)

    let archive = root.appendingPathComponent("icons.zip")
    batch.save(to: archive) { continued = true }
    try await waitForBatch(batch)
    XCTAssertTrue(continued)
    XCTAssertEqual(batch.exportedURL, archive)
    XCTAssertFalse(batch.hasUnsavedResults)
    batch.retry()
    try await waitForBatch(batch)
    XCTAssertNil(batch.exportedURL)
    XCTAssertFalse(batch.hasUnsavedResults)

    try Data(contentsOf: fixture).write(to: bad)
    batch.retry()
    try await waitForBatch(batch)
    XCTAssertEqual(batch.successes, 2)
    XCTAssertTrue(batch.hasUnsavedResults)

    // The save-and-continue path can start the next batch as soon as the ZIP is written.
    batch.save(to: archive) { batch.begin(with: [self.fixture]) }
    try await waitForBatch(batch)
    XCTAssertEqual(batch.successes, 1)
    XCTAssertTrue(batch.hasUnsavedResults)
    let stale = await batch.preview(for: first)
    XCTAssertNil(stale, "A new batch can reuse the filename, but not the old preview")
    let cancelled = Task { await batch.preview(for: batch.rows[0].id) }
    cancelled.cancel()
    let cancelledPreview = await cancelled.value
    XCTAssertNil(cancelledPreview)
    let unzip = Process()
    unzip.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
    unzip.arguments = ["-q", archive.path, "-d", root.path]
    try unzip.run()
    unzip.waitUntilExit()
    XCTAssertEqual(unzip.terminationStatus, 0)
    let members = try FileManager.default.contentsOfDirectory(atPath: root.appendingPathComponent("Icons").path)
    XCTAssertEqual(Set(members), ["alpha-bands.png", "repair.png"])
    XCTAssertEqual(try Data(contentsOf: root.appendingPathComponent("Icons/alpha-bands.png")), firstImage)
  }
}
