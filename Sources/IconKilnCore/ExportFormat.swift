import Foundation

public enum ExportFormat: String, Codable, CaseIterable, Sendable {
  case png = "PNG"
  case icns = "ICNS"
  case iconset = "iconset ZIP"

  case composer = "应用图标 ZIP"
  case materials = "分层素材 ZIP"

  public var layered: Bool { self == .composer || self == .materials }

  public var suffix: String {
    switch self {
    case .png: return "png"
    case .icns: return "icns"
    case .iconset, .composer, .materials: return "zip"
    }
  }

  public func write(project: IconProject, preview: Data, to url: URL) throws {
    if layered {
      try LayeredExport.write(project, materials: self == .materials, to: url)
      return
    }
    guard let classic = ClassicExport(rawValue: rawValue) else {
      throw EditorError.message("无法识别导出格式。")
    }
    try classic.write(project: project, preview: preview, to: url)
  }

  static func archive(_ directory: URL, to url: URL) throws {
    let zip = directory.deletingLastPathComponent().appendingPathComponent("export.zip")
    defer { try? FileManager.default.removeItem(at: zip) }
    let task = Process()
    task.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
    task.arguments = ["-c", "-k", "--norsrc", "--keepParent", directory.path, zip.path]
    try task.run()
    task.waitUntilExit()
    guard task.terminationStatus == 0 else { throw EditorError.message("无法保存 ZIP。") }
    try Data(contentsOf: zip, options: .mappedIfSafe).write(to: url, options: .atomic)
  }
}
