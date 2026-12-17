import Foundation

public enum ExportFormat: String, Codable, CaseIterable, Sendable {
  case png = "PNG"
  case icns = "ICNS"
  case iconset = "iconset ZIP"

  case composer = "应用图标 ZIP"
  case materials = "分层素材 ZIP"

  public var title: String {
    switch self {
    case .composer: return localized("App Icon ZIP")
    case .materials: return localized("Layer Assets ZIP")
    default: return rawValue
    }
  }

  public var layered: Bool { self == .composer || self == .materials }

  public func previewEdge(pngSize: Int) -> Int {
    switch self {
    case .png: return pngSize
    case .icns, .iconset, .composer, .materials: return IconProject.canvasEdge
    }
  }

  public var suffix: String {
    switch self {
    case .png: return "png"
    case .icns: return "icns"
    case .iconset, .composer, .materials: return "zip"
    }
  }

  /// Static exports supply their largest PNG. Layered archives have no single rendered image.
  @discardableResult
  public func write(project: IconProject, preview: Data? = nil, applePreview: AppleIconPreview? = nil, to url: URL) throws -> Data? {
    if layered {
      try LayeredExport.write(project, materials: self == .materials, to: url)
      return nil
    }
    guard let classic = ClassicExport(rawValue: rawValue) else {
      throw EditorError.message(localized("Unrecognized export format."))
    }
    if project.template == .application {
      guard project.hasVisibleLayers, let applePreview else { throw PNGError.renderFailed }
      return try classic.write(applePreview: applePreview, size: project.size, to: url)
    } else {
      return try classic.write(project: project, preview: preview, to: url)
    }
  }

  static func archive(_ directory: URL, to url: URL) throws {
    let zip = directory.deletingLastPathComponent().appendingPathComponent("export.zip")
    defer { try? FileManager.default.removeItem(at: zip) }
    let task = Process()
    task.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
    task.arguments = ["-c", "-k", "--norsrc", "--keepParent", directory.path, zip.path]
    try task.run()
    task.waitUntilExit()
    guard task.terminationStatus == 0 else { throw EditorError.message(localized("Could not save the ZIP.")) }
    try Data(contentsOf: zip, options: .mappedIfSafe).write(to: url, options: .atomic)
  }
}
