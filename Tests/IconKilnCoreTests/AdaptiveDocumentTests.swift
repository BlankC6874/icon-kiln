import CoreGraphics
import XCTest

@testable import IconKilnCore

final class AdaptiveDocumentTests: XCTestCase {
  private func document() throws -> IconProject {
    let bitmap = try Artwork.bitmap(16, 16)
    bitmap.setFillColor(Ink(255, 0, 0).cg)
    bitmap.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
    var project = IconProject()
    project.template = .adaptiveDocument
    project.layers = [IconLayer(name: "Badge", content: .image(try Artwork.png(XCTUnwrap(bitmap.makeImage()))))]
    return project
  }

  private func pixels(_ png: Data, edge: Int) throws -> Data {
    let bitmap = try Artwork.bitmap(edge, edge)
    let image = try Artwork.image(png, maximum: edge)
    XCTAssertEqual(image.width, edge)
    XCTAssertEqual(image.height, edge)
    bitmap.draw(image, in: CGRect(x: 0, y: 0, width: edge, height: edge))
    return Data(bytes: try XCTUnwrap(bitmap.data), count: edge * bitmap.bytesPerRow)
  }

  func testPointSizeSelectsLayoutAndPNGDefaultsToPixels() throws {
    var project = try document()
    let tiny = try project.render(edge: 32, pointSize: 16)
    let small = try project.render(edge: 32)
    let retina = try project.render(edge: 64, pointSize: 32)
    let large = try project.render(edge: 64)
    project.documentExtension = ".stl"
    XCTAssertEqual(try project.render(edge: 32, pointSize: 16), tiny)
    XCTAssertEqual(try project.render(edge: 32, pointSize: 32), small)
    XCTAssertNotEqual(tiny, small)
    XCTAssertEqual(try project.render(edge: 64, pointSize: 32), retina)
    XCTAssertNotEqual(try project.render(edge: 64), large)
    XCTAssertEqual(try project.render(edge: 64), try project.render(edge: 64, pointSize: 33))
  }

  func testCompactBadgeIsLargerAndTucksUnderFold() throws {
    var project = try document()
    func isRed(_ pixels: Data, _ x: Int, _ y: Int) -> Bool {
      let offset = (y * 64 + x) * 4
      return pixels[offset] > 240 && pixels[offset + 1] < 20 && pixels[offset + 2] < 20
    }
    let small = try pixels(project.render(edge: 64, pointSize: 32), edge: 64)
    let large = try pixels(project.render(edge: 64), edge: 64)
    XCTAssertEqual(small[3], 0)
    XCTAssertTrue(isRed(small, 16, 32))
    XCTAssertFalse(isRed(large, 16, 32))
    XCTAssertTrue(isRed(small, 32, 17))
    XCTAssertTrue(isRed(small, 42, 24))
    XCTAssertFalse(isRed(small, 42, 17))
    XCTAssertGreaterThan(small[(17 * 64 + 42) * 4 + 1], 225)
    project.padding = 0.2
    project.layers[0].opacity = 0.5
    let adjusted = try pixels(project.render(edge: 64, pointSize: 32), edge: 64)
    XCTAssertGreaterThan(adjusted[(32 * 64 + 16) * 4 + 1], 220)
    XCTAssertEqual(Int(adjusted[(32 * 64 + 32) * 4 + 1]), 120, accuracy: 3)
  }

  func testLabelIsCenteredAndShrinksWithinTheFooter() throws {
    var project = try document()
    let edge = 256
    let plain = try pixels(project.render(edge: edge), edge: edge)
    func inkBounds(_ label: String) throws -> CGRect {
      project.documentExtension = label
      let labeled = try pixels(project.render(edge: edge), edge: edge)
      var bounds = CGRect.null
      for i in stride(from: 0, to: plain.count, by: 4) where labeled[i] != plain[i] {
        bounds = bounds.union(CGRect(x: i / 4 % edge, y: i / 4 / edge, width: 1, height: 1))
      }
      XCTAssertFalse(bounds.isEmpty)
      XCTAssertTrue(CGRect(x: 60, y: 196, width: 136, height: 30).contains(bounds))
      XCTAssertEqual(bounds.midX, 128, accuracy: 2)
      return bounds
    }
    let short = try inkBounds("stl")
    let long = try inkBounds(String(repeating: "W", count: 12))
    XCTAssertLessThan(long.height, short.height)
    XCTAssertGreaterThan(long.width, short.width)
  }
}
