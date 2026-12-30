import Foundation
import ImageIO
import XCTest

@testable import IconKilnCore

final class LayeredExportTests: XCTestCase {
  private func extract(_ archive: URL, to root: URL) throws {
    let unzip = Process()
    unzip.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
    unzip.arguments = ["-q", archive.path, "-d", root.path]
    try unzip.run()
    unzip.waitUntilExit()
    XCTAssertEqual(unzip.terminationStatus, 0)
  }

  func testComposerSearchPrefersSelectedXcodeThenStandardXcodeThenStandalone() {
    let suffix = "/Icon Composer.app/Contents/Executables/ictool"
    let standard = "/Applications/Xcode.app/Contents/Applications" + suffix
    let standalone = "/Applications" + suffix
    func paths(_ developer: String?) -> [String] {
      AppleIconPreview.candidateTools(developerDirectory: developer).map(\.path)
    }
    XCTAssertEqual(paths("/Volumes/Dev/Xcode Beta.app/Contents/Developer"),
      ["/Volumes/Dev/Xcode Beta.app/Contents/Applications" + suffix, standard, standalone])
    for developer in [nil, "/Library/Developer/CommandLineTools", "/Applications/Xcode.app/Contents/Developer"] {
      XCTAssertEqual(paths(developer), [standard, standalone])
    }
  }

  func testComposerFallsBackOnlyWhenNeededAndNeverReusesAnotherToolsOutput() async throws {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? manager.removeItem(at: root) }
    let tools = AppleIconPreview.candidateTools(developerDirectory: nil, applications: root)
    var project = IconProject()
    project.template = .application
    project.layers = [IconLayer(name: "K", content: .text("K"))]
    let copy = #"/bin/cp "$1/Assets/layer-01.png" "$4""#
    func install(_ tool: URL, build: Int, export: String, valid: Bool = true) throws {
      try manager.createDirectory(at: tool.deletingLastPathComponent(), withIntermediateDirectories: true)
      let body = """
        #!/bin/sh
        if [ "$1" = "--version" ]; then
          echo '{"short-bundle-version":"27","bundle-version":"\(build)"}'
          exit \(valid ? 0 : 1)
        fi
        \(export)
        """
      try Data(body.utf8).write(to: tool, options: .atomic)
      try manager.setAttributes([.posixPermissions: 0o700], ofItemAtPath: tool.path)
    }
    func check(_ index: Int, _ build: Int) async throws {
      let result = try await AppleIconPreview.renderWithTool(
        project, generation: 27, appearance: .standard, tools: tools)
      XCTAssertEqual(result.tool, tools[index])
      XCTAssertEqual(result.preview.version, "27 (\(build))")
    }
    try install(tools[1], build: 129, export: copy)
    try await check(1, 129)
    try install(tools[0], build: 151, export: copy)
    try await check(0, 151)
    try install(tools[0], build: 151, export: copy, valid: false)
    try await check(1, 129)
    try install(tools[0], build: 151, export: "echo invalid > \"$4\"")
    try await check(1, 129)
    try install(tools[0], build: 151, export: "exec /bin/sleep 10")
    let fallback = try await AppleIconPreview.renderWithTool(
      project, generation: 27, appearance: .standard, tools: tools, timeout: .seconds(2))
    XCTAssertEqual(fallback.tool, tools[1])
    try install(tools[0], build: 151, export: copy + "\nexit 1")
    try install(tools[1], build: 129, export: "exit 0")
    do {
      _ = try await AppleIconPreview.renderWithTool(project, generation: 27, appearance: .standard, tools: tools)
      XCTFail("Accepted output from a failed tool")
    } catch {
      XCTAssertEqual(error.localizedDescription, localized("Icon Composer could not render the selected style or appearance."))
    }
  }

  func testComposerFailuresBlockStaticExportsButKeepBothLayeredArchivesAndRetry() async throws {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try manager.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? manager.removeItem(at: root) }
    var project = IconProject()
    project.template = .application
    project.hasAppBackground = false
    project.layers = [IconLayer(name: "K", content: .text("K"))]
    let approximate = try project.render(edge: project.size, layeredPreview: true)

    // Run a local stand-in. The real installation and its permissions stay intact.
    let tool = root.appendingPathComponent("ictool")
    let probe = """
      if [ "$1" = "--version" ]; then
        echo '{"short-bundle-version":"27","bundle-version":"42"}'
        exit 0
      fi

      """
    func install(_ body: String) throws {
      try Data(("#!/bin/sh\n" + body + "\n").utf8).write(to: tool, options: .atomic)
      try manager.setAttributes([.posixPermissions: 0o700], ofItemAtPath: tool.path)
    }
    func expectFailure(_ message: String, timeout: Duration = .seconds(5)) async {
      do {
        _ = try await AppleIconPreview.renderWithTool(
          project, generation: 27, appearance: .mono, tools: [tool], timeout: timeout)
        XCTFail("Unexpected render")
      } catch {
        XCTAssertEqual(error.localizedDescription, message)
      }
    }

    let incompatible = localized("Install or update Xcode or Icon Composer in Applications.")
    let failed = localized("Icon Composer could not render the selected style or appearance.")
    await expectFailure(incompatible)
    try install("echo 'unknown version'")
    await expectFailure(incompatible)
    try install(probe + "exit 1")
    await expectFailure(failed)
    try install(probe + "echo invalid > \"$4\"")
    await expectFailure(failed)
    try install("exec /bin/sleep 10")
    await expectFailure(localized("Apple rendering timed out."), timeout: .milliseconds(100))
    let stale = Task { [project] in
      try await AppleIconPreview.renderWithTool(project, generation: 26, appearance: .dark, tools: [tool])
    }
    try await Task.sleep(for: .milliseconds(100))
    stale.cancel()
    do {
      _ = try await stale.value
      XCTFail("Cancelled render returned a result")
    } catch is CancellationError {}

    for format in ExportFormat.allCases {
      let target = root.appendingPathComponent(UUID().uuidString + "." + format.suffix)
      if format.layered {
        try format.write(project: project, to: target)
        try extract(target, to: root)
        let manifest = format == .composer ? "AppIcon.icon/icon.json" : "Icon-Layers/layers.json"
        let data = try Data(contentsOf: root.appendingPathComponent(manifest))
        XCTAssertTrue(try JSONSerialization.jsonObject(with: data) is [String: Any])
      } else {
        let original = Data("existing icon".utf8)
        try original.write(to: target)
        XCTAssertThrowsError(try format.write(project: project, preview: approximate, to: target))
        XCTAssertEqual(try Data(contentsOf: target), original)
      }
    }
    try install(probe + #"/bin/cp "$1/Assets/layer-01.png" "$4""#)
    let retry = try await AppleIconPreview.renderWithTool(project, generation: 27, appearance: .mono, tools: [tool])
    XCTAssertEqual(retry.preview.version, "27 (42)")
    let png = root.appendingPathComponent("retry.png")
    try ExportFormat.png.write(project: project, applePreview: retry.preview, to: png)
    XCTAssertEqual(try Data(contentsOf: png), try retry.preview.png(at: project.size))
  }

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

  func testHiddenLayersExcludedFromBothLayerArchivesAndApproximation() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let back = IconLayer(name: "Back", content: .text("A"))
    let front = IconLayer(name: "重命名", content: .text("B"))
    var hidden = IconLayer(name: "Hidden", content: .image(
      Data("<svg width='128' height='128'><rect width='128' height='128'/></svg>".utf8)))
    hidden.isVisible = false
    var project = IconProject()
    project.template = .application
    project.layers = [back, front]
    let expected = try project.render(edge: 128, layeredPreview: true)
    project.layers.insert(hidden, at: 1)
    project.layers[0].isLocked = true
    project.layers[1].isLocked = true
    XCTAssertEqual(try project.render(edge: 128, layeredPreview: true), expected)
    for format in [ExportFormat.composer, .materials] {
      let archive = root.appendingPathComponent("\(format).zip")
      try format.write(project: project, to: archive)
      try extract(archive, to: root)
      let contents = root.appendingPathComponent(format == .composer ? "AppIcon.icon" : "Icon-Layers")
      let manifest = contents.appendingPathComponent(format == .composer ? "icon.json" : "layers.json")
      let object = try JSONSerialization.jsonObject(with: Data(contentsOf: manifest))
      let json = try XCTUnwrap(object as? [String: Any])
      let group = (json["groups"] as? [[String: Any]])?.first ?? json
      let layers = try XCTUnwrap(group["layers"] as? [[String: Any]])
      XCTAssertEqual(layers.map { $0["name"] as? String }, [front.name, back.name])
      let assets = try FileManager.default.contentsOfDirectory(atPath: contents.appendingPathComponent("Assets").path)
      XCTAssertEqual(assets.sorted(), ["layer-01.png", "layer-02.png"])
      XCTAssertFalse(FileManager.default.fileExists(atPath: contents.appendingPathComponent("Sources").path))
    }
  }

  func testTrimmedSVGKeepsOrientationAndExportsCroppedPixelsWithTheOriginalSource() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    let input = Data("""
      <svg width="1024" height="1024">
        <rect x="128" y="64" width="256" height="64" fill="red"/>
        <rect x="128" y="128" width="256" height="64" fill="blue"/>
      </svg>
      """.utf8)
    var project = IconProject()
    project.template = .application
    project.hasAppBackground = false
    project.layers = [IconLayer(name: "Bands", content: .image(input))]
    XCTAssertTrue(try project.layers[0].trimTransparency())
    XCTAssertEqual(project.layers[0].trimmedBounds, CGRect(x: 256, y: 128, width: 512, height: 256))
    let expected = try project.render(edge: 1024, layeredPreview: true)
    let pixels = try Artwork.bitmap(1024, 1024)
    pixels.draw(try Artwork.image(expected, maximum: 1024), in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
    let bytes = try XCTUnwrap(pixels.data?.assumingMemoryBound(to: UInt8.self))
    // The two bands should fill the middle half, with red above blue.
    XCTAssertEqual(bytes[(100 * 1024 + 512) * 4 + 3], 0)
    XCTAssertEqual(bytes[(320 * 1024 + 32) * 4], 255)
    XCTAssertEqual(bytes[(704 * 1024 + 992) * 4 + 2], 255)
    XCTAssertEqual(bytes[(924 * 1024 + 512) * 4 + 3], 0)
    for format in [ExportFormat.composer, .materials] {
      let archive = root.appendingPathComponent("\(format).zip")
      try format.write(project: project, to: archive)
      try extract(archive, to: root)
      let contents = root.appendingPathComponent(format == .composer ? "AppIcon.icon" : "Icon-Layers")
      XCTAssertEqual(try Data(contentsOf: contents.appendingPathComponent("Assets/layer-01.png")), expected)
      if format == .materials {
        XCTAssertEqual(try Data(contentsOf: contents.appendingPathComponent("Sources/layer-01.svg")), input)
        let data = try Data(contentsOf: contents.appendingPathComponent("layers.json"))
        let manifest = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let layer = try XCTUnwrap((manifest["layers"] as? [[String: Any]])?.first)
        XCTAssertEqual(layer["trimmedBounds"] as? [String: Int], ["x": 256, "y": 128, "width": 512, "height": 256])
      }
    }
    // Removing the original transparent corner must not erase the red band.
    project.layers[0].removeBackground = true
    XCTAssertEqual(try project.render(edge: 1024, layeredPreview: true), expected)
  }

  func testRemovingColorKeepsVectorsWhenTheCornerIsNotOpaque() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: root) }
    let samples = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("Experiments/AppleIcon/Samples")
    var project = IconProject()
    project.template = .application
    for file in ["back.svg", "front.svg"] { try project.importArtwork(from: samples.appendingPathComponent(file)) }
    let baseline = root.appendingPathComponent("0")
    for mask in 0..<4 {
      project.layers[0].removeBackground = mask & 1 != 0
      project.layers[1].removeBackground = mask & 2 != 0
      let folder = root.appendingPathComponent(String(mask))
      try LayeredExport.writeDirectory(project, materials: false, to: folder)
      for path in ["icon.json", "Assets/layer-01.svg", "Assets/layer-02.svg"] {
        XCTAssertEqual(try Data(contentsOf: folder.appendingPathComponent(path)),
                       try Data(contentsOf: baseline.appendingPathComponent(path)))
      }
    }
  }

  func testOnlyAnOpaqueSVGCornerTriggersRasterRemoval() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: root) }
    var project = IconProject()
    project.template = .application
    project.hasAppBackground = false
    for opacity in ["0.5", "1"] {
      let svg = Data("""
        <svg width="1024" height="1024">
          <rect width="1024" height="1024" fill="white" opacity="\(opacity)"/>
          <circle cx="512" cy="512" r="400" fill="red"/>
          <circle cx="512" cy="512" r="100" fill="white"/>
        </svg>
        """.utf8)
      project.layers = [IconLayer(name: "logo", content: .image(svg))]
      project.layers[0].removeBackground = true
      for materials in [false, true] {
        let folder = root.appendingPathComponent("\(opacity)-\(materials)")
        try LayeredExport.writeDirectory(project, materials: materials, to: folder)
        let asset = folder.appendingPathComponent("Assets/layer-01")
        if opacity == "0.5" {
          XCTAssertEqual(try Data(contentsOf: asset.appendingPathExtension("svg")), try StaticSVG.sanitized(svg))
        } else {
          let data = try Data(contentsOf: asset.appendingPathExtension("png"))
          let ctx = try Artwork.bitmap(1024, 1024)
          ctx.draw(try Artwork.image(data, maximum: 1024), in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
          let bytes = try XCTUnwrap(ctx.data?.assumingMemoryBound(to: UInt8.self))
          XCTAssertEqual(bytes[3], 0)
          XCTAssertEqual(bytes[(512 * 1024 + 512) * 4 + 3], 0)
          XCTAssertEqual(bytes[(512 * 1024 + 768) * 4 + 3], 255)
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
    try extract(archive, to: root)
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
