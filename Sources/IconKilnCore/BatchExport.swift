import Foundation

extension IconLayer {
  var isVisibleImage: Bool {
    if case .image = content { return isVisible }
    return false
  }

  public var canReplaceInBatch: Bool { isVisibleImage && !isLocked }
}

extension IconProject {
  /// Default to the first editable visible image in back-to-front layer order.
  public var batchImageIndex: Int? {
    layers.firstIndex(where: \.canReplaceInBatch)
  }

  // Inserting below a locked image could hide every input behind the original.
  public var batchRequiresUnlock: Bool {
    batchImageIndex == nil && layers.contains(where: \.isVisibleImage)
  }
}

public struct BatchInput: Identifiable, Sendable {
  public let id = UUID()
  public let source: URL
  public let filename: String
  public let replacementID: UUID?

  public static func plan(_ urls: [URL], format: ExportFormat, replacementID: UUID? = nil) throws -> [Self] {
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
      return Self(source: url, filename: name, replacementID: replacementID)
    }
  }

  public func write(
    template: IconProject, format: ExportFormat, to directory: URL, fitAppIcons: Bool = true,
    remainingBytes: Int = BatchFiles.byteLimit
  ) async throws -> Int {
    try await write(template: template, format: format, to: directory, fitAppIcons: fitAppIcons,
                    remainingBytes: remainingBytes, previews: nil).bytes
  }

  public func writeWithPreview(
    template: IconProject, format: ExportFormat, to files: BatchFiles, fitAppIcons: Bool = true,
    remainingBytes: Int = BatchFiles.byteLimit
  ) async throws -> (bytes: Int, thumbnail: Data?) {
    try await write(template: template, format: format, to: files.directory, fitAppIcons: fitAppIcons,
                    remainingBytes: remainingBytes, previews: files)
  }

  private func write(
    template: IconProject, format: ExportFormat, to directory: URL, fitAppIcons: Bool,
    remainingBytes: Int, previews: BatchFiles?
  ) async throws -> (bytes: Int, thumbnail: Data?) {
    try Task.checkCancellation()
    var project = template
    // Hidden originals remain in the editor and do not consume the batch's layer or byte budget.
    project.layers.removeAll { !$0.isVisible }
    let target: Int?
    if let replacementID {
      guard let found = project.layers.firstIndex(where: { $0.id == replacementID }),
        project.layers[found].canReplaceInBatch else {
        throw EditorError.message(localized("Choose a visible, unlocked image layer."))
      }
      target = found
    } else {
      target = project.batchImageIndex
    }
    if let index = target {
      try project.layers[index].replaceImage(from: source, fitAppIcons: fitAppIcons)
    } else {
      guard !project.batchRequiresUnlock else {
        throw EditorError.message(localized("Unlock a visible image layer before choosing inputs."))
      }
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
    var png = try format.write(project: project, applePreview: applePreview, to: pending)
    guard let size = try pending.resourceValues(forKeys: [.fileSizeKey]).fileSize, size > 0
    else { throw PNGError.renderFailed }
    guard size <= remainingBytes else {
      throw EditorError.message(localized("Batch output is limited to 256 MiB. Try a smaller batch."))
    }
    try Task.checkCancellation()
    if previews != nil && format.layered {
      // The editable canvas is an approximation, independent of Composer availability.
      png = try? project.render(edge: IconProject.canvasEdge, layeredPreview: true)
      try Task.checkCancellation()
    }
    try FileManager.default.moveItem(at: pending, to: directory.appendingPathComponent(filename))
    // Publication commits this result. A preview failure must never make it retryable.
    guard let previews, let png else { return (size, nil) }
    let thumbnail = try? previews.storePreview(png, for: self, format: format)
    return (size, thumbnail)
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

  // Keep large previews off the row model and outside the directory archived by Save ZIP.
  private func previewURL(for input: BatchInput, format: ExportFormat) -> URL {
    if format == .png { return directory.appendingPathComponent(input.filename) }
    return directory.deletingLastPathComponent().appendingPathComponent(input.id.uuidString + ".png")
  }

  fileprivate func storePreview(_ png: Data, for input: BatchInput, format: ExportFormat) throws -> Data {
    if format != .png { try png.write(to: previewURL(for: input, format: format), options: .atomic) }
    return try Artwork.png(Artwork.image(png, maximum: 96))
  }

  public func preview(for input: BatchInput, format: ExportFormat) throws -> Data {
    try boundedRead(previewURL(for: input, format: format), limit: PNGIcon.maxBytes)
  }

  public func save(to url: URL) throws {
    try ExportFormat.archive(directory, to: url)
  }

  deinit { try? FileManager.default.removeItem(at: directory.deletingLastPathComponent()) }
}
