import AppKit
import IconKilnCore
import XCTest

@testable import IconKiln

final class AppIconRestorationTests: XCTestCase {
  // Use fresh, disposable bundles. No test locates or edits an installed app.
  private func application(
    _ name: String = "Sample.app", id: String? = "test." + UUID().uuidString, version: String = "1"
  ) throws -> URL {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let app = root.appendingPathComponent(name, isDirectory: true)
    let contents = app.appendingPathComponent("Contents")
    let bin = contents.appendingPathComponent("MacOS")
    try fm.createDirectory(at: bin, withIntermediateDirectories: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: root) }
    try fm.copyItem(at: URL(fileURLWithPath: "/usr/bin/true"), to: bin.appendingPathComponent("Sample"))
    var info = ["CFBundleExecutable": "Sample", "CFBundlePackageType": "APPL", "CFBundleVersion": version]
    info["CFBundleIdentifier"] = id
    try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
      .write(to: contents.appendingPathComponent("Info.plist"))
    return app
  }

  private func backup(_ app: URL) throws -> AppIconBackup {
    var project = IconProject()
    try project.importArtwork(from: app)
    return try XCTUnwrap(project.appIconBackups.first)
  }

  @MainActor
  private func paint(_ app: URL, _ color: NSColor) {
    let image = NSImage(size: CGSize(width: 512, height: 512), flipped: false) { bounds in
      color.setFill()
      NSBezierPath(ovalIn: bounds.insetBy(dx: 48, dy: 48)).fill()
      return true
    }
    XCTAssertTrue(NSWorkspace.shared.setIcon(image, forFile: app.path, options: []))
    XCTAssertEqual(AppIconBackup.hasCustomIcon(at: app), true)
  }

  @MainActor
  private func center(_ image: NSImage) throws -> NSColor {
    var rect = CGRect(x: 0, y: 0, width: 128, height: 128)
    let cg = try XCTUnwrap(image.cgImage(forProposedRect: &rect, context: nil, hints: nil))
    let color = NSBitmapImageRep(cgImage: cg).colorAt(x: cg.width / 2, y: cg.height / 2)
    return try XCTUnwrap(color?.usingColorSpace(.sRGB))
  }

  @MainActor
  func testRestoresTheImportedPNGAsACustomIconThenClearsIt() async throws {
    let app = try application()
    let workspace = NSWorkspace.shared
    XCTAssertEqual(AppIconBackup.hasCustomIcon(at: app), false)
    paint(app, .red)
    let saved = try backup(app)
    XCTAssertEqual(saved.wasCustom, true)
    let source = try center(XCTUnwrap(NSImage(data: saved.png)))
    XCTAssertGreaterThan(source.redComponent, 0.9)
    XCTAssertLessThan(source.blueComponent, 0.1)

    paint(app, .blue)
    // Cancelling at the prompt simply discards this prepared operation.
    _ = try AppIconRestoration(target: app, backup: nil)
    let restore = try AppIconRestoration(target: app, backup: saved)
    XCTAssertGreaterThan(try center(workspace.icon(forFile: app.path)).blueComponent, 0.9)
    try restore.apply()
    XCTAssertEqual(AppIconBackup.hasCustomIcon(at: app), true)
    let restored = try center(workspace.icon(forFile: app.path))
    XCTAssertGreaterThan(restored.redComponent, 0.9)
    XCTAssertLessThan(restored.blueComponent, 0.1)
    try AppIconRestoration(target: app, backup: nil).apply()
    XCTAssertEqual(AppIconBackup.hasCustomIcon(at: app), false)
    try AppIconRestoration(target: app, backup: nil).apply()
    XCTAssertEqual(AppIconBackup.hasCustomIcon(at: app), false)
  }

  @MainActor
  func testRequiresMatchingIDsOrTwoMissingIDsAndMatchingNames() async throws {
    let id = "test." + UUID().uuidString
    let saved = try backup(application(id: id))
    let updated = try application("Renamed.app", id: id.lowercased(), version: "2")
    try AppIconRestoration(target: updated, backup: saved).apply()
    XCTAssertEqual(AppIconBackup.hasCustomIcon(at: updated), true)
    let other = try application()
    XCTAssertThrowsError(try AppIconRestoration(target: other, backup: saved))
    let noID = try application(id: nil)
    XCTAssertThrowsError(try AppIconRestoration(target: noID, backup: saved))
    let unnamed = try backup(noID)
    XCTAssertThrowsError(try AppIconRestoration(target: other, backup: unnamed))
    XCTAssertThrowsError(try AppIconRestoration(target: application("Other.app", id: nil), backup: unnamed))
    XCTAssertNoThrow(try AppIconRestoration(target: application(id: nil), backup: unnamed))
    XCTAssertEqual(AppIconBackup.hasCustomIcon(at: other), false)
  }

  @MainActor
  func testRejectsChangesDuringConfirmationEvenWithTheSameIdentifier() async throws {
    let app = try application()
    paint(app, .red)
    let old = try AppIconRestoration(target: app, backup: nil)
    paint(app, .blue)
    XCTAssertThrowsError(try old.apply())
    XCTAssertGreaterThan(try center(NSWorkspace.shared.icon(forFile: app.path)).blueComponent, 0.9)

    let pending = try AppIconRestoration(target: app, backup: nil)
    let moved = app.deletingLastPathComponent().appendingPathComponent("Moved.app")
    try FileManager.default.moveItem(at: app, to: moved)
    try FileManager.default.copyItem(at: moved, to: app)
    XCTAssertThrowsError(try pending.apply())
    XCTAssertEqual(AppIconBackup.hasCustomIcon(at: app), true)
    XCTAssertEqual(AppIconBackup.hasCustomIcon(at: moved), true)
  }

  @MainActor
  func testRefusesToOverwriteUnrelatedDataInTheFinderIconFile() async throws {
    let app = try application()
    paint(app, .red)
    let resource = app.appendingPathComponent("Icon\r")
    let marker = Data("Keep this file".utf8)
    try marker.write(to: resource)
    XCTAssertThrowsError(try AppIconRestoration(target: app, backup: nil))
    XCTAssertEqual(try Data(contentsOf: resource), marker)
    XCTAssertEqual(AppIconBackup.hasCustomIcon(at: app), true)
  }

  @MainActor
  func testRejectsInvalidBundlesReadOnlyAppsAndSymbolicLinks() async throws {
    let fm = FileManager.default
    let app = try application()
    try fm.setAttributes([.posixPermissions: 0o555], ofItemAtPath: app.path)
    if !fm.isWritableFile(atPath: app.path) {
      XCTAssertThrowsError(try AppIconRestoration(target: app, backup: nil))
    }
    try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: app.path)
    let alias = app.deletingLastPathComponent().appendingPathComponent("Link.app")
    try fm.createSymbolicLink(at: alias, withDestinationURL: app)
    XCTAssertThrowsError(try AppIconRestoration(target: alias, backup: nil))
    let info = app.appendingPathComponent("Contents/Info.plist")
    XCTAssertThrowsError(try AppIconRestoration(target: info, backup: nil))
    try fm.createSymbolicLink(at: app.appendingPathComponent("Icon\r"), withDestinationURL: info)
    XCTAssertThrowsError(try AppIconRestoration(target: app, backup: nil))
    XCTAssertEqual(AppIconBackup.hasCustomIcon(at: app), false)
  }
}
