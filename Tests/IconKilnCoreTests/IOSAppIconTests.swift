import Foundation
import ImageIO
import XCTest

@testable import IconKilnCore

final class IOSAppIconTests: XCTestCase {
  private func project(hole: Bool = false) throws -> IconProject {
    let bitmap = try Artwork.bitmap(1024, 1024)
    bitmap.setFillColor(Ink(206, 32, 80).cg)
    bitmap.fill(CGRect(x: 0, y: 0, width: 1024, height: 1024))
    if hole {
      bitmap.setBlendMode(.copy)
      bitmap.setFillColor(CGColor(gray: 1, alpha: 0.75))
      bitmap.fill(CGRect(x: 732, y: 885, width: 1, height: 1))
    }
    let source = try Artwork.png(XCTUnwrap(bitmap.makeImage()))
    var project = IconProject()
    project.template = .application
    project.hasAppBackground = false
    project.layers = [IconLayer(name: "Square", content: .image(source))]
    return project
  }

  private func pixels(_ data: Data, type: UInt8) throws -> Data {
    let source = try Artwork.rasterSource(data)
    let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(source, 0, nil))
    XCTAssertEqual(image.width, 1024)
    XCTAssertEqual(image.height, 1024)
    // Inspect the PNG IHDR directly. Decoders can expand RGB to four bytes per pixel.
    XCTAssertEqual(data[24], 8)
    XCTAssertEqual(data[25], type)
    let rgba = try Artwork.bitmap(1024, 1024)
    rgba.draw(image, in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
    return Data(bytes: try XCTUnwrap(rgba.data), count: 1024 * 1024 * 4)
  }

  func testFullBleedSourceNeedsNoFillOrAppleMask() throws {
    var project = try project()
    project.size = 64
    project.appearance = .mono
    let png = try IOSAppIcon.png(project)
    let any = try pixels(png, type: 2)
    let dark = try pixels(IOSAppIcon.png(project, variant: .dark), type: 6)
    XCTAssertEqual(any, dark)
    XCTAssertEqual(Array(any.prefix(4)), [206, 32, 80, 255])
    XCTAssertEqual(Array(any.suffix(4)), [206, 32, 80, 255])
    project.generation = 26
    project.appearance = .dark
    XCTAssertEqual(try IOSAppIcon.png(project), png)
  }

  func testFittedTintedArtworkWithPaddingAndHiddenLayers() throws {
    var project = try project()
    var hidden = project.layers[0].duplicated()
    hidden.isVisible = false
    project.layers.append(hidden)
    project.layers[0].appIconBounds = CGRect(x: 256, y: 0, width: 512, height: 1024)
    project.layers[0].composerTint = Ink(32, 196, 86)
    project.layers[0].isLocked = true
    project.appBackgroundColor = Ink(20, 30, 40)
    project.padding = 0.125
    let snapshot = project
    let any = try pixels(IOSAppIcon.png(project), type: 2)
    let dark = try pixels(IOSAppIcon.png(project, variant: .dark), type: 6)
    let tinted = try pixels(IOSAppIcon.png(project, variant: .tinted), type: 0)
    XCTAssertEqual(project, snapshot)
    for (x, y) in [(0, 0), (512, 64), (275, 512), (760, 512)] {
      let i = (y * 1024 + x) * 4
      XCTAssertEqual(Array(any[i..<i + 4]), [20, 30, 40, 255])
      XCTAssertEqual(dark[i + 3], 0)
    }
    for (x, y) in [(512, 512), (340, 200), (685, 815)] {
      let i = (y * 1024 + x) * 4
      XCTAssertEqual(Array(any[i..<i + 4]), [32, 196, 86, 255])
      XCTAssertEqual(dark[i..<i + 4], any[i..<i + 4])
      XCTAssertEqual(tinted[i], tinted[i + 1])
      XCTAssertEqual(tinted[i], tinted[i + 2])
      XCTAssertGreaterThan(tinted[i], tinted[0])
    }
  }

  func testTransparentInteriorBlocksAnyAndArchiveWithoutOverwritingDestination() throws {
    var project = try project(hole: true)
    let output = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: output) }
    let original = Data("existing output".utf8)
    try original.write(to: output)
    XCTAssertThrowsError(try IOSAppIcon.png(project)) { error in
      XCTAssertEqual(error.localizedDescription, localized("The iOS app icon has transparent pixels. Choose Color for the background or use opaque artwork that fills the canvas."))
    }
    XCTAssertThrowsError(try IOSAppIcon.write(project, to: output))
    XCTAssertEqual(try Data(contentsOf: output), original)
    let dark = try IOSAppIcon.png(project, variant: .dark)
    project.appBackgroundColor = Ink(22, 50, 140)
    XCTAssertNoThrow(try IOSAppIcon.png(project))
    XCTAssertEqual(try IOSAppIcon.png(project, variant: .dark), dark)
  }

  func testIndependentBrightnessPreservesTransparencyAndGrayEncoding() throws {
    var project = try project()
    project.appBackgroundColor = Ink(188, 192, 201)
    project.layers[0].opacity = 0.5
    project.padding = 0.25
    let any = try IOSAppIcon.png(project)
    let dark = try IOSAppIcon.png(project, variant: .dark)
    let tinted = try IOSAppIcon.png(project, variant: .tinted)
    let middle = (512 * 1024 + 512) * 4
    let original = try pixels(dark, type: 6)
    let gray = try pixels(tinted, type: 0)
    XCTAssertEqual(Int(original[middle + 3]), 128, accuracy: 1)
    for amount in [-0.5, 0.5] {
      var settings = IOSAppIcon.Adjustments()
      settings.darkBrightness = amount
      let adjusted = try pixels(IOSAppIcon.png(project, variant: .dark, adjustments: settings), type: 6)
      XCTAssertEqual(adjusted[3], 0)
      XCTAssertEqual(adjusted[middle + 3], original[middle + 3])
      XCTAssertEqual(adjusted[middle] > original[middle], amount > 0)
      XCTAssertNotEqual(adjusted[middle], original[middle])
      XCTAssertEqual(try IOSAppIcon.png(project, variant: .tinted, adjustments: settings), tinted)
      settings.tintedBrightness = -amount
      let adjustedGray = try pixels(IOSAppIcon.png(project, variant: .tinted, adjustments: settings), type: 0)
      XCTAssertEqual(adjustedGray[middle] > gray[middle], amount < 0)
      XCTAssertNotEqual(adjustedGray[middle], gray[middle])
      XCTAssertEqual(try IOSAppIcon.png(project, adjustments: settings), any)
    }
  }

  func testArchiveMatchesEachPreviewAndContainsOnlySingleSizeIOSAssets() throws {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? manager.removeItem(at: root) }
    try manager.createDirectory(at: root, withIntermediateDirectories: true)
    let archive = root.appendingPathComponent("icon.zip")
    let contents = root.appendingPathComponent("unpacked")
    var project = try project()
    project.appBackgroundColor = Ink(22, 95, 146)
    project.padding = 0.2
    var settings = IOSAppIcon.Adjustments()
    settings.darkBrightness = 0.2
    settings.tintedBrightness = -0.1
    project.ios.enabled = true
    project.ios.format = .catalog
    project.ios.variant = .dark
    project.ios.adjustments = settings
    let saved = root.appendingPathComponent("artwork.iconkiln")
    try project.save(to: saved)
    project = try IconProject.open(saved)
    XCTAssertEqual(try IOSAppIcon.png(project), try IOSAppIcon.png(project, variant: .standard))
    try IOSAppIcon.write(project, to: archive)
    let unzip = Process()
    unzip.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
    unzip.arguments = ["-q", archive.path, "-d", contents.path]
    try unzip.run()
    unzip.waitUntilExit()
    XCTAssertEqual(unzip.terminationStatus, 0)
    XCTAssertEqual(try manager.contentsOfDirectory(atPath: contents.path), ["AppIcon.appiconset"])
    let set = contents.appendingPathComponent("AppIcon.appiconset")
    let names = ["AppIcon.png", "AppIcon-Dark.png", "AppIcon-Tinted.png"]
    XCTAssertEqual(try manager.contentsOfDirectory(atPath: set.path).sorted(), (names + ["Contents.json"]).sorted())
    let data = try Data(contentsOf: set.appendingPathComponent("Contents.json"))
    let catalog = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let info = try XCTUnwrap(catalog["info"] as? [String: Any])
    XCTAssertEqual(info["author"] as? String, "xcode")
    XCTAssertEqual(info["version"] as? Int, 1)
    let entries = try XCTUnwrap(catalog["images"] as? [[String: Any]])
    XCTAssertEqual(entries.count, 3)
    for (variant, name) in zip(IOSAppIcon.Variant.allCases, names) {
      let entry = try XCTUnwrap(entries.first { $0["filename"] as? String == name })
      XCTAssertEqual(entry["idiom"] as? String, "universal")
      XCTAssertEqual(entry["platform"] as? String, "ios")
      XCTAssertEqual(entry["size"] as? String, "1024x1024")
      if variant == .standard {
        XCTAssertNil(entry["appearances"])
      } else {
        XCTAssertEqual(entry["appearances"] as? [[String: String]],
          [["appearance": "luminosity", "value": variant.rawValue]])
      }
      let output = try Data(contentsOf: set.appendingPathComponent(name))
      XCTAssertEqual(output, try IOSAppIcon.png(project, variant: variant, adjustments: settings))
      XCTAssertEqual(output, try IOSAppIcon.png(project, variant: variant))
      if variant != .standard {
        XCTAssertNotEqual(output, try IOSAppIcon.png(project, variant: variant, adjustments: .init()))
      }
    }
  }

  func testRejectsMissingArtworkWrongTemplateAndInvalidAdjustments() throws {
    var project = try project()
    var settings = IOSAppIcon.Adjustments()
    settings.darkBrightness = .nan
    XCTAssertThrowsError(try IOSAppIcon.png(project, variant: .dark, adjustments: settings))
    settings.darkBrightness = 0
    settings.tintedBrightness = 0.51
    XCTAssertThrowsError(try IOSAppIcon.png(project, variant: .tinted, adjustments: settings))
    project.template = .original
    XCTAssertThrowsError(try IOSAppIcon.png(project))
    project.template = .application
    project.layers[0].isVisible = false
    XCTAssertThrowsError(try IOSAppIcon.png(project))
    project.layers = []
    XCTAssertThrowsError(try IOSAppIcon.png(project))
  }
}
