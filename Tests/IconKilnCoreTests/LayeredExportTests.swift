import Foundation
import ImageIO
import XCTest

@testable import IconKilnCore

final class LayeredExportTests: XCTestCase {
  func testAppBackgroundCanBeOmittedAndRestoredIndependentlyOfStaticTransparency() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let file = root.appendingPathComponent("canvas.iconkiln")
    var project = IconProject()
    project.template = .application
    project.transparent = false
    project.layers = [IconLayer(name: "A", content: .text("A"))]
    XCTAssertTrue(project.hasAppBackground)

    for enabled in [false, true] {
      project.hasAppBackground = enabled
      try project.save(to: file)
      let reopened = try IconProject.open(file)
      XCTAssertEqual(reopened.hasAppBackground, enabled)
      XCTAssertFalse(reopened.transparent)
      let preview = try reopened.render(edge: 128, layeredPreview: true)
      let pixels = try Artwork.bitmap(128, 128)
      pixels.draw(try Artwork.image(preview, maximum: 128), in: CGRect(x: 0, y: 0, width: 128, height: 128))
      XCTAssertEqual(try XCTUnwrap(pixels.data?.assumingMemoryBound(to: UInt8.self))[3], enabled ? 255 : 0)
      for materials in [false, true] {
        let output = root.appendingPathComponent(UUID().uuidString)
        try LayeredExport.writeDirectory(reopened, materials: materials, to: output)
        let data = try Data(contentsOf: output.appendingPathComponent(materials ? "layers.json" : "icon.json"))
        let manifest = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        if materials {
          XCTAssertEqual(manifest["backgroundAutomaticGradient"] as? String, enabled ? project.background.composerColor : nil)
        } else {
          XCTAssertEqual(manifest["fill"] as? [String: String], enabled ? ["automatic-gradient": project.background.composerColor] : nil)
          let group = try XCTUnwrap((manifest["groups"] as? [[String: Any]])?.first)
          let translucency = try XCTUnwrap(group["translucency"] as? [String: Any])
          XCTAssertEqual(translucency["enabled"] as? Bool, enabled)
        }
      }
    }
  }

  func testSeparateTransformedAssetsAndOriginalSources() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let input = Data(
      "<svg width='1024' height='1024'><circle cx='512' cy='512' r='70' fill='red'/></svg>".utf8)
    let back = IconLayer(name: "../same.svg", content: .image(input))
    var front = IconLayer(name: "../same.svg", content: .image(input))
    front.x = 0.25
    front.composerTint = Ink(0, 0, 255)
    var project = IconProject()
    project.size = 64
    project.layers = [back, front]
    let archive = root.appendingPathComponent("layers.zip")
    try ExportFormat.materials.write(project: project, preview: Data(), to: archive)
    let unzip = Process()
    unzip.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
    unzip.arguments = ["-q", archive.path, "-d", root.path]
    try unzip.run()
    unzip.waitUntilExit()
    XCTAssertEqual(unzip.terminationStatus, 0)
    let contents = root.appendingPathComponent("Icon-Layers")
    XCTAssertEqual(
      try Data(contentsOf: contents.appendingPathComponent("Sources/layer-01.svg")), input)
    XCTAssertTrue(
      FileManager.default.fileExists(
        atPath: contents.appendingPathComponent("Assets/layer-02.svg").path))
    let data = try Data(contentsOf: contents.appendingPathComponent("Assets/layer-01.png"))
    let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(Artwork.rasterSource(data), 0, nil))
    XCTAssertEqual(image.width, 1024)
    XCTAssertEqual(image.height, 1024)
    let ctx = try Artwork.bitmap(1024, 1024)
    ctx.draw(image, in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
    let bytes = try XCTUnwrap(ctx.data?.assumingMemoryBound(to: UInt8.self))
    XCTAssertEqual(bytes[(512 * 1024 + 512) * 4 + 3], 0)
    XCTAssertEqual(bytes[(512 * 1024 + 768) * 4], 255)
    XCTAssertNotEqual(
      try project.render(edge: 256), try project.render(edge: 256, layeredPreview: true))
  }
}
