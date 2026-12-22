import Foundation
import XCTest

@testable import IconKilnCore

final class AdaptiveExportTests: XCTestCase {
  private var document: IconProject {
    var project = IconProject()
    project.template = .adaptiveDocument
    project.documentExtension = "STL"
    project.size = 64
    project.layers = [IconLayer(name: "K", content: .text("K"))]
    return project
  }

  func testStandalonePNGKeepsTheEditorLayoutAt64Pixels() throws {
    let output = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: output) }
    let project = document
    let preview = try project.render(edge: ExportFormat.png.previewEdge(pngSize: project.size))
    XCTAssertNotEqual(preview, try project.render(edge: 64, pointSize: 32))
    for cached in [preview, nil] {
      XCTAssertEqual(try ExportFormat.png.write(project: project, preview: cached, to: output), preview)
      XCTAssertEqual(try Data(contentsOf: output), preview)
    }
  }

  func testICNSAndIconsetMatchAllTenPointAndScalePreviews() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let icns = root.appendingPathComponent("sample.icns")
    let archive = root.appendingPathComponent("sample.zip")
    let converted = root.appendingPathComponent("Decoded.iconset")
    let project = document
    let tiles = try ClassicExport.renderRepresentations(project: project)
    XCTAssertEqual(tiles.count, 10)
    let largest = try project.render(edge: 1024)
    XCTAssertEqual(try ExportFormat.icns.write(project: project, preview: largest, to: icns), largest)
    XCTAssertEqual(try ExportFormat.iconset.write(project: project, preview: largest, to: archive), largest)
    for (program, arguments) in [
      ("/usr/bin/iconutil", ["-c", "iconset", icns.path, "-o", converted.path]),
      ("/usr/bin/unzip", ["-q", archive.path, "-d", root.path]),
    ] {
      let process = Process()
      process.executableURL = URL(fileURLWithPath: program)
      process.arguments = arguments
      try process.run()
      process.waitUntilExit()
      XCTAssertEqual(process.terminationStatus, 0)
    }
    for points in [16, 32, 128, 256, 512] {
      for scale in [1, 2] {
        let edge = points * scale
        let file = "icon_\(points)x\(points)" + (scale == 2 ? "@2x" : "") + ".png"
        let tile = try XCTUnwrap(tiles.first { $0.points == points && $0.scale == scale })
        let expected = try project.render(edge: edge, pointSize: points)
        XCTAssertEqual(tile.png, expected, file)
        XCTAssertEqual(try Data(contentsOf: root.appendingPathComponent("Icon.iconset/" + file)), expected, file)
        // iconutil reconstructs the two small 1x PNGs from planar RGB and alpha.
        let decoded = try Data(contentsOf: converted.appendingPathComponent(file))
        XCTAssertEqual(try pixels(decoded, edge: edge), try pixels(expected, edge: edge), file)
      }
    }
    let retina16 = try Data(contentsOf: root.appendingPathComponent("Icon.iconset/icon_16x16@2x.png"))
    let standard32 = try Data(contentsOf: root.appendingPathComponent("Icon.iconset/icon_32x32.png"))
    XCTAssertNotEqual(retina16, standard32)
  }

  private func pixels(_ png: Data, edge: Int) throws -> Data {
    let image = try Artwork.decodedImage(png, maximum: edge)
    XCTAssertEqual(image.size, CGSize(width: edge, height: edge))
    let context = try Artwork.bitmap(edge, edge)
    context.draw(image.pixels, in: CGRect(x: 0, y: 0, width: edge, height: edge))
    return Data(bytes: try XCTUnwrap(context.data), count: edge * edge * 4)
  }
}
