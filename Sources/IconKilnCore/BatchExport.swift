import Foundation

extension IconProject {
  /// Batch inputs replace the first image in the back-to-front layer order.
  public var batchImageIndex: Int? {
    layers.firstIndex { layer in
      if case .image = layer.content { return true }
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
      while !names.insert(name.precomposedStringWithCanonicalMapping.lowercased()).inserted {
        index += 1
        name = "\(stem)-\(index).\(format.suffix)"
      }
      return Self(source: url, filename: name)
    }
  }

  public func write(template: IconProject, format: ExportFormat, to directory: URL, fitAppIcons: Bool = true) async throws -> Int {
    let imported = try IconLayer.importing(source, fitAppIcons: fitAppIcons)
    var project = template
    if let index = project.batchImageIndex {
      project.layers[index].content = imported.content
      project.layers[index].name = imported.name
      project.layers[index].appIconBounds = imported.appIconBounds
    } else {
      project.layers.insert(imported, at: 0)
    }
    try project.validated()
    try Task.checkCancellation()
    var applePreview: AppleIconPreview?
    if project.template == .application && !format.layered {
      applePreview = try await AppleIconPreview.render(
        project, generation: project.generation, appearance: project.appearance)
    }
    let output = directory.appendingPathComponent(filename)
    try format.write(project: project, applePreview: applePreview, to: output)
    return try output.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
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
