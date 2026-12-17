import Foundation

extension IconProject {
  /// Batch inputs replace the first visible image in the back-to-front layer order.
  public var batchImageIndex: Int? {
    layers.firstIndex { layer in
      if case .image = layer.content { return layer.isVisible }
      return false
    }
  }
}

public struct BatchInput: Identifiable, Sendable {
  public let id = UUID()
  public let source: URL
  public let filename: String

  public static func plan(_ urls: [URL], format: ExportFormat) throws -> [Self] {
    guard !urls.isEmpty, urls.count <= 32 else {
      throw EditorError.message(localized("Choose between 1 and 32 files per batch."))
    }
    var names = Set<String>()
    return urls.map { url in
      let raw = url.deletingPathExtension().lastPathComponent
      var stem = String(raw.prefix(60)).trimmingCharacters(in: .whitespacesAndNewlines)
      while stem.utf8.count > 160 { stem.removeLast() }
      if stem.isEmpty || stem.hasPrefix(".") { stem = "icon" }
      var index = 1
      var name = stem + "." + format.suffix
      // Full case folding also catches APFS aliases such as µ and μ.
      while !names.insert(name.folding(options: .caseInsensitive, locale: nil)).inserted {
        index += 1
        name = "\(stem)-\(index).\(format.suffix)"
      }
      return Self(source: url, filename: name)
    }
  }

  public func write(
    template: IconProject, format: ExportFormat, to directory: URL, fitAppIcons: Bool = true,
    remainingBytes: Int = BatchFiles.byteLimit
  ) async throws -> Int {
    try Task.checkCancellation()
    var project = template
    // Hidden originals remain in the editor and do not consume the batch's layer or byte budget.
    project.layers.removeAll { !$0.isVisible }
    if let index = project.batchImageIndex {
      try project.layers[index].replaceImage(from: source, fitAppIcons: fitAppIcons)
    } else {
      project.layers.insert(try IconLayer.importing(source, fitAppIcons: fitAppIcons), at: 0)
    }
    try project.validated()
    try Task.checkCancellation()
    var applePreview: AppleIconPreview?
    if project.template == .application && !format.layered {
      applePreview = try await AppleIconPreview.render(
        project, generation: project.generation, appearance: project.appearance)
    }
    try Task.checkCancellation()
    // Only finished, in-budget files belong in the directory archived by Save ZIP.
    // A failed retry must never overwrite or remove a previous success.
    let pending = directory.deletingLastPathComponent().appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: pending) }
    try format.write(project: project, applePreview: applePreview, to: pending)
    guard let size = try pending.resourceValues(forKeys: [.fileSizeKey]).fileSize, size > 0
    else { throw PNGError.renderFailed }
    guard size <= remainingBytes else {
      throw EditorError.message(localized("Batch output is limited to 256 MiB. Try a smaller batch."))
    }
    try Task.checkCancellation()
    try FileManager.default.moveItem(at: pending, to: directory.appendingPathComponent(filename))
    return size
  }
}

public final class BatchFiles: Sendable {
  public static let byteLimit = 256 * 1024 * 1024
  public let directory: URL

  public init() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    directory = root.appendingPathComponent("Icons")
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
  }

  public func save(to url: URL) throws {
    try ExportFormat.archive(directory, to: url)
  }

  deinit { try? FileManager.default.removeItem(at: directory.deletingLastPathComponent()) }
}
