import XCTest
@testable import IconKiln
@testable import IconKilnCore

final class CompositionPresetsTests: XCTestCase {
  private func preferences() throws -> UserDefaults {
    let suite = "test.presets." + UUID().uuidString
    let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
    addTeardownBlock { UserDefaults(suiteName: suite)?.removePersistentDomain(forName: suite) }
    return defaults
  }

  private func artwork(_ path: String = "Experiments/AppleIcon/Samples/front.svg") throws -> IconLayer {
    let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
      .deletingLastPathComponent()
    return try IconLayer.importing(root.appendingPathComponent(path))
  }

  @MainActor
  func testSaveReloadAndDeleteWithoutKeepingArtworkOrLayerIdentity() async throws {
    let defaults = try preferences()
    let presets = CompositionPresets(defaults: defaults)
    var sample = IconProject()
    sample.layers = [try artwork(), IconLayer(name: "Unique Layer", content: .text("Original Text"))]
    try presets.save(sample, as: "  Caption  ")
    for duplicate in ["Caption", "caption", " CAPTION ", "", "\n", "A\nB"] {
      XCTAssertThrowsError(try presets.save(IconProject(), as: duplicate))
    }
    let stored = try XCTUnwrap(defaults.dictionary(forKey: "compositionPresets.v1")?["Caption"] as? Data)
    let value = try PropertyListSerialization.propertyList(from: stored, format: nil)
    let xml = try PropertyListSerialization.data(fromPropertyList: value, format: .xml, options: 0)
    let serialized = String(decoding: xml, as: UTF8.self)
    for forbidden in ["<data>", "Original Text", "backups"] + sample.layers.flatMap({ [$0.name, $0.id.uuidString] }) {
      XCTAssertFalse(serialized.contains(forbidden))
    }
    let reloaded = CompositionPresets(defaults: defaults)
    XCTAssertEqual(reloaded.names, ["Caption"])
    reloaded.delete("Caption")
    XCTAssertTrue(CompositionPresets(defaults: defaults).names.isEmpty)
  }

  @MainActor
  func testReusesLayoutInOneEditKeepingTheDestinationLayers() async throws {
    var sample = IconProject()
    sample.template = .application
    sample.generation = 26
    sample.appearance = .dark
    sample.exportFormat = .materials
    sample.size = 128
    sample.background = Ink(2, 20, 200)
    sample.hasAppBackground = false
    sample.padding = 0.12
    sample.layers = [try artwork("Tests/fixtures/alpha-bands.png"), IconLayer(name: "Caption", content: .text("Old"))]
    sample.layers[0].x = -0.25
    sample.layers[0].fillFrame = true
    sample.layers[0].removeBackground = true
    sample.layers[0].composerTint = Ink(80, 192, 200)
    sample.layers[1].ink = Ink(222, 30, 40)
    sample.layers[1].scale = 0.35
    sample.layers[1].y = 0.62
    sample.layers[1].opacity = 0.72

    let defaults = try preferences()
    try CompositionPresets(defaults: defaults).save(sample, as: "Layered")
    let library = CompositionPresets(defaults: defaults)
    let session = EditorSession()
    var image = try artwork()
    image.name = "Another logo"
    XCTAssertTrue(try image.trimTransparency())
    var caption = IconLayer(name: "New caption", content: .text("New"))
    caption.isVisible = false
    session.edit { $0.layers = [image, caption] }
    session.selected = image.id
    let original = session.project
    let revision = session.revision
    try library.apply("Layered", to: session)
    var expected = sample
    image.x = -0.25
    image.fillFrame = true
    image.composerTint = Ink(80, 192, 200)
    caption.ink = Ink(222, 30, 40)
    caption.scale = 0.35
    caption.y = 0.62
    caption.opacity = 0.72
    expected.layers = [image, caption]
    XCTAssertEqual(session.project, expected)
    XCTAssertEqual(session.selected, image.id)
    try library.apply("Layered", to: session)
    XCTAssertEqual(session.revision, revision + 1)
    session.undo()
    XCTAssertEqual(session.project, original)
    session.redo()
    XCTAssertEqual(session.project, expected)
  }

  func testPresetsLeaveLegacyColorRemovalWithTheOriginalArtwork() throws {
    var original = IconProject()
    original.layers = [try artwork()]
    original.layers[0].removeBackground = true
    let preset = IconProject.Preset(original)
    XCTAssertTrue(try preset.applying(to: original).layers[0].removeBackground)

    // Recreate a preset saved before the checkbox was retired.
    let data = try PropertyListEncoder().encode(preset)
    var plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
    var layers = try XCTUnwrap(plist["layers"] as? [[String: Any]])
    XCTAssertEqual(layers.first?["removeBackground"] as? Bool, false)
    layers[0]["removeBackground"] = true
    plist["layers"] = layers
    let oldData = try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
    let legacy = try PropertyListDecoder().decode(IconProject.Preset.self, from: oldData)
    var destination = IconProject()
    destination.layers = [try artwork("Experiments/AppleIcon/Samples/back.svg")]
    XCTAssertFalse(try legacy.applying(to: destination).layers[0].removeBackground)
  }

  @MainActor
  func testRejectsMissingReorderedAndBrokenPresetsWithoutChangingHistory() async throws {
    let defaults = try preferences()
    defaults.set(["Broken": Data([1, 2])], forKey: "compositionPresets.v1")
    let library = CompositionPresets(defaults: defaults)
    let image = try artwork()
    let label = IconLayer(name: "Label", content: .text("OK"))
    var source = IconProject()
    source.template = .systemDiskImage
    source.layers = [image, label]
    try library.save(source, as: "Caption")
    let session = EditorSession()
    for layers in [[], [image], [label, image]] {
      session.edit { $0.layers = layers }
      let original = session.project
      session.edit { $0.padding = 0.1 }
      session.undo()
      let revision = session.revision
      for name in ["Caption", "Broken", "Missing"] {
        XCTAssertThrowsError(try library.apply(name, to: session))
      }
      XCTAssertEqual(session.revision, revision)
      XCTAssertEqual(session.project, original)
      XCTAssertTrue(session.canRedo)
    }
  }

  @MainActor
  func testApplyingPresetRespectsLockedLayersWithoutPartialEdits() async throws {
    let library = CompositionPresets(defaults: try preferences())
    var source = IconProject()
    source.layers = [try artwork(), IconLayer(name: "Caption", content: .text("K"))]
    source.layers[0].x = 0.3
    source.layers[1].opacity = 0.4
    source.size = 128
    try library.save(source, as: "Offset")
    let session = EditorSession()
    session.edit {
      $0.layers = source.layers
      $0.layers[0].x = 0
      $0.layers[1].opacity = 1
      $0.layers[1].isLocked = true
    }
    let before = session.project
    let revision = session.revision
    XCTAssertThrowsError(try library.apply("Offset", to: session)) { error in
      XCTAssertTrue(error.localizedDescription.contains("Caption"))
    }
    XCTAssertEqual(session.project, before)
    XCTAssertEqual(session.revision, revision)
    source.layers[1].opacity = 1
    try library.save(source, as: "Compatible")
    try library.apply("Compatible", to: session)
    XCTAssertEqual(session.project.layers[0].x, 0.3)
    XCTAssertEqual(session.project.layers[1], before.layers[1])
    XCTAssertEqual(session.project.version, 5)
    session.undo()
    XCTAssertEqual(session.project, before)
  }

  func testPresetKeepsVisibleAppBackgroundWhenArtworkChanges() throws {
    var regular = IconProject()
    regular.template = .application
    regular.layers = [try artwork("macos/app-icon.png")]
    var fitted = regular
    fitted.layers[0].appIconBounds = CGRect(x: 100, y: 100, width: 824, height: 824)
    XCTAssertFalse(fitted.hasAppBackground)
    XCTAssertTrue(regular.hasAppBackground)
    let clear = try IconProject.Preset(fitted).applying(to: regular)
    XCTAssertFalse(clear.hasAppBackground)
    XCTAssertEqual(clear.layers, regular.layers)
    XCTAssertEqual(clear.version, 2)
    let colored = try IconProject.Preset(regular).applying(to: fitted)
    XCTAssertTrue(colored.hasAppBackground)
    XCTAssertEqual(colored.layers, fitted.layers)
  }

  func testCanvasOnlyPresetAcceptsDifferentLayerCountsAndPreservesFitting() throws {
    var canvas = IconProject()
    canvas.template = .systemDisk
    canvas.exportFormat = .icns
    canvas.padding = 0.2
    let preset = IconProject.Preset(canvas)
    var project = IconProject()
    XCTAssertEqual(try preset.applying(to: project), canvas)
    var image = try artwork("macos/app-icon.png")
    image.appIconBounds = CGRect(x: 30, y: 20, width: 815, height: 920)
    project.layers = [image, IconLayer(name: "Keep", content: .text("Keep"))]
    canvas.layers = project.layers
    XCTAssertEqual(try preset.applying(to: project), canvas)
  }

  func testInvalidSettingsAndUnsupportedFormatsAreRejected() {
    var source = IconProject()
    source.padding = 0.8
    XCTAssertThrowsError(try IconProject.Preset(source).applying(to: IconProject()))
    source.padding = 0.2
    source.exportFormat = .composer
    XCTAssertThrowsError(try IconProject.Preset(source).applying(to: IconProject()))
  }
}
