import IconKilnCore
import XCTest

@testable import IconKiln

final class EditorSessionTests: XCTestCase {
  @MainActor
  private func waitForFileOperation(_ session: EditorSession) async throws {
    let deadline = ContinuousClock.now + .seconds(10)
    while session.busy && ContinuousClock.now < deadline {
      try await Task.sleep(for: .milliseconds(10))
    }
    XCTAssertFalse(session.busy, "The file operation should have finished")
  }

  @MainActor
  func testStorageStyleFollowsTheCurrentProject() async throws {
    let session = EditorSession()
    XCTAssertEqual(session.storageMode, .systemDiskImage)
    session.selectTemplate(.systemDisk)
    session.selectTemplate(.systemRemovable)
    session.undo()
    XCTAssertEqual(session.storageMode, .systemDisk)
    session.redo()
    session.selectTemplate(.systemDocument)
    XCTAssertEqual(session.storageMode, .systemRemovable)

    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands-v1.iconkiln")
    session.load([fixture])
    try await waitForFileOperation(session)
    XCTAssertEqual(session.storageMode, .systemDiskImage)
    session.selectTemplate(.systemDisk)
    session.clear()
    XCTAssertEqual(session.storageMode, .systemDiskImage)
  }

  @MainActor
  func testSaveAndReopenTrackUnsavedEditsAcrossUndoAndRedo() async throws {
    let url = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString).appendingPathExtension("iconkiln")
    defer { try? FileManager.default.removeItem(at: url) }
    let session = EditorSession()
    XCTAssertFalse(session.hasUnsavedChanges)
    let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("fixtures/alpha-bands.png")
    session.load([fixture])
    try await waitForFileOperation(session)
    XCTAssertTrue(session.hasUnsavedChanges)
    session.saveProject(to: url) { _ in }
    try await waitForFileOperation(session)
    XCTAssertFalse(session.hasUnsavedChanges)
    XCTAssertEqual(try IconProject.open(url), session.project)

    session.edit { $0.padding = 0.25 }
    XCTAssertTrue(session.hasUnsavedChanges)
    session.undo()
    XCTAssertFalse(session.hasUnsavedChanges)
    session.redo()
    XCTAssertTrue(session.hasUnsavedChanges)
    session.load([url])
    try await waitForFileOperation(session)
    XCTAssertFalse(session.hasUnsavedChanges)
    XCTAssertEqual(try IconProject.open(url), session.project)
  }

  @MainActor
  func testSaveAndClearKeepsCanvasOnFailureAndPreservesNewerChanges() async throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: directory) }
    let file = directory.appendingPathComponent("saved.iconkiln")
    let session = EditorSession()
    session.edit {
      $0.template = .original
      $0.layers = [IconLayer(name: "A", content: .text("A"))]
    }
    let first = session.project
    session.saveProject(to: directory.appendingPathComponent("missing/A.iconkiln")) { _ in session.clear() }
    try await waitForFileOperation(session)
    XCTAssertEqual(session.project, first)
    XCTAssertTrue(session.hasUnsavedChanges)
    XCTAssertTrue(session.canUndo)

    session.saveProject(to: file) { _ in session.clear() }
    session.edit { $0.layers.append(IconLayer(name: "B", content: .text("B"))) }
    try await waitForFileOperation(session)
    XCTAssertEqual(try IconProject.open(file), first)
    XCTAssertEqual(session.project.layers.count, 2)
    XCTAssertTrue(session.hasUnsavedChanges)
    let second = session.project
    session.saveProject(to: file) { _ in session.clear() }
    try await waitForFileOperation(session)
    XCTAssertEqual(try IconProject.open(file), second)
    XCTAssertEqual(session.project, IconProject())
    XCTAssertFalse(session.canUndo)
    XCTAssertFalse(session.hasUnsavedChanges)
  }
}
