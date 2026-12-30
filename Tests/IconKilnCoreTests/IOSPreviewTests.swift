import Foundation
import XCTest

@testable import IconKilnCore

final class IOSPreviewTests: XCTestCase {
  func testIOSKeepsTheFullBleedImageAtEverySizeWhileMacUsesFinderMargins() throws {
    var project = IconProject()
    project.template = .original
    project.transparent = false
    let master = try project.render(edge: 1024)
    let ios = try AppleIconPreview(png: master, version: "fixture", isIOS: true)
    let mac = try AppleIconPreview(png: master, version: "fixture")
    XCTAssertEqual(ios.png, master)
    XCTAssertTrue(ios.isIOS)
    XCTAssertFalse(mac.isIOS)
    XCTAssertThrowsError(try ios.png(at: 0))
    XCTAssertThrowsError(try ios.png(at: 1025))
    for edge in [16, 60, 87, 120, 180, 256, 1024] {
      for preview in [mac, ios] {
        let image = try Artwork.image(preview.png(at: edge), maximum: edge)
        XCTAssertEqual(image.width, edge)
        XCTAssertEqual(image.height, edge)
        let ctx = try Artwork.bitmap(edge, edge)
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: edge, height: edge))
        let bytes = try XCTUnwrap(ctx.data?.assumingMemoryBound(to: UInt8.self))
        let inset = preview.isIOS ? 0 : edge * 100 / 1024
        for x in 0..<edge {
          let alpha = bytes[((edge / 2) * edge + x) * 4 + 3]
          XCTAssertEqual(alpha, (inset..<(edge - inset)).contains(x) ? 255 : 0)
        }
      }
    }
  }

  func testOnlyTintedIOSPreviewsUseAValidTint() throws {
    typealias Rendition = AppleIconPreview.Rendition
    for appearance in IOSAppearance.allCases {
      let arguments = try Rendition.iOS(appearance, tint: 0.25).arguments()
      let tint = appearance == .tinted ? ["--tint-color", "0.25", "--tint-strength", "0.75"] : []
      XCTAssertEqual(arguments, ["--platform", "iOS", "--rendition", appearance.rawValue] + tint)
    }
    for appearance in AppleIconPreview.Appearance.allCases {
      XCTAssertEqual(try Rendition.macOS(appearance).arguments(),
                     ["--platform", "macOS", "--rendition", appearance.rawValue])
    }
    for invalid in [Double.nan, .infinity, -0.01, 1.01] {
      XCTAssertThrowsError(try Rendition.iOS(.tinted, tint: invalid).arguments())
    }
    for valid in [0.0, 1.0] {
      XCTAssertNoThrow(try Rendition.iOS(.tinted, tint: valid).arguments())
    }
  }

  func testIOSRequestUsesTheSelectedGenerationAndNeverFallsBackToMac() async throws {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try manager.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? manager.removeItem(at: root) }
    let tool = root.appendingPathComponent("ictool")
    let script = """
      #!/bin/sh
      if [ "$1" = "--version" ]; then
        echo '{"short-bundle-version":"27.3","bundle-version":"151"}'
        exit 0
      fi
      output="$4"
      project="$1"
      shift 4
      case "$*" in
      "--platform iOS --rendition TintedDark --tint-color 0.25 --tint-strength 0.75 --width 1024 --height 1024 --scale 1 --design-generation 26") ;;
      "--platform iOS --rendition Dark --width 1024 --height 1024 --scale 1 --design-generation 27") ;;
      *) exit 1 ;;
      esac
      /bin/cp "$project/Assets/layer-01.png" "$output"
      """
    try Data(script.utf8).write(to: tool)
    try manager.setAttributes([.posixPermissions: 0o700], ofItemAtPath: tool.path)
    var project = IconProject()
    project.template = .application
    project.layers = [IconLayer(name: "K", content: .text("K"))]
    for (generation, appearance) in [(26, IOSAppearance.tinted), (27, .dark)] {
      let result = try await AppleIconPreview.renderWithTool(project, generation: generation,
        rendition: .iOS(appearance, tint: 0.25), tools: [tool])
      XCTAssertTrue(result.preview.isIOS)
      XCTAssertEqual(result.preview.version, "27.3 (151)")
    }

    // The tool echoes its first input layer. Even an opaque grayscale image
    // must reach it byte for byte, without reapplying the original composition.
    project.hasAppBackground = true
    project.padding = 0.12
    project.ios.adjustments.tintedBrightness = 0.25
    project.ios.adjustments.darkBrightness = -0.2
    for (generation, appearance, variant) in [
      (26, IOSAppearance.tinted, IOSAppIcon.Variant.tinted), (27, .dark, .dark)
    ] {
      let asset = try IOSAppIcon.png(project, variant: variant)
      let result = try await AppleIconPreview.renderWithTool(project, generation: generation,
        rendition: .iOS(appearance, tint: 0.25, catalogAsset: asset), tools: [tool])
      XCTAssertEqual(result.preview.png, asset)
    }
  }

  func testCatalogPreviewUsesOneUnmodifiedPNGAndNoAdditionalFill() throws {
    var project = IconProject()
    project.template = .application
    project.hasAppBackground = true
    project.layers = [IconLayer(name: "Front", content: .text("A")), IconLayer(name: "Back", content: .text("B"))]
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? manager.removeItem(at: root) }
    let asset = try IOSAppIcon.png(project)
    try LayeredExport.writeCatalogPreview(asset, to: root)
    let data = try Data(contentsOf: root.appendingPathComponent("icon.json"))
    let manifest = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    XCTAssertNil(manifest["fill"])
    let groups = try XCTUnwrap(manifest["groups"] as? [[String: Any]])
    XCTAssertEqual(groups.count, 1)
    let layers = try XCTUnwrap(groups.first?["layers"] as? [[String: String]])
    XCTAssertEqual(layers.count, 1)
    let file = try XCTUnwrap(layers.first?["image-name"])
    XCTAssertEqual(try Data(contentsOf: root.appendingPathComponent("Assets").appendingPathComponent(file)), asset)
  }
}
