import Foundation
import XCTest

@testable import IconKilnCore

final class BatchExportTests: XCTestCase {
  func testBatchOrderingNamesAndLimit() throws {
    let names = ["logo.png", "LOGO.svg", "logo-2.jpg", "logo.png"]
    let plan = try BatchInput.plan(names.map { URL(fileURLWithPath: $0) }, format: .png)
    XCTAssertEqual(plan.map(\.filename), ["logo.png", "LOGO-2.png", "logo-2-2.png", "logo-3.png"])
    XCTAssertThrowsError(try BatchInput.plan([], format: .png))
    XCTAssertThrowsError(
      try BatchInput.plan(Array(repeating: plan[0].source, count: 33), format: .png))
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
