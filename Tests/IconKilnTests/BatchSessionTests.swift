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
    XCTAssertEqual(png.replacementDescription, "Original Photo")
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
    for format in [ExportFormat.composer, .materials] {
      let description = BatchSession(template: template, format: format).formatDescription
      XCTAssertTrue(description.contains("1024 × 1024"))
      XCTAssertFalse(description.contains("128"))
    }
    template.layers.removeLast(2)
    for layers in [template.layers, []] {
      template.layers = layers
      let batch = BatchSession(template: template, format: .png)
      XCTAssertEqual(batch.replacementDescription, localized("Add each input as a new bottom layer"))
    }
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

    batch.begin(with: [])
    XCTAssertEqual(batch.successes, 1)
    var continued = false
    batch.save(to: root.appendingPathComponent("missing/icons.zip")) { continued = true }
    try await waitForBatch(batch)
    XCTAssertFalse(continued)
    XCTAssertTrue(batch.hasUnsavedResults)

    let archive = root.appendingPathComponent("icons.zip")
    batch.save(to: archive) { continued = true }
    try await waitForBatch(batch)
    XCTAssertTrue(continued)
    XCTAssertFalse(batch.hasUnsavedResults)
    batch.retry()
    try await waitForBatch(batch)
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
    let unzip = Process()
    unzip.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
    unzip.arguments = ["-q", archive.path, "-d", root.path]
    try unzip.run()
    unzip.waitUntilExit()
    XCTAssertEqual(unzip.terminationStatus, 0)
    let members = try FileManager.default.contentsOfDirectory(atPath: root.appendingPathComponent("Icons").path)
    XCTAssertEqual(Set(members), ["alpha-bands.png", "repair.png"])
  }
}
