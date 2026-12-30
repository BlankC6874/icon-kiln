import Foundation
import IconKilnCore

/// Suggestions for the native save panel. Only the panel supplies a destination.
struct ExportNames {
  private let stem: String?
  private let size: Int

  init(project: IconProject, projectURL: URL?) {
    size = project.size
    if let url = projectURL {
      stem = Self.safeStem(url.deletingPathExtension().lastPathComponent)
    } else {
      stem = project.layers.lazy.compactMap { layer -> String? in
        guard layer.isVisible, case .image = layer.content else { return nil }
        let name = layer.name as NSString
        let extensions = ["png", "jpg", "jpeg", "svg", "app", "tif", "tiff"]
        return Self.safeStem(extensions.contains(name.pathExtension.lowercased())
          ? name.deletingPathExtension : layer.name)
      }.first
    }
  }

  private static func safeStem(_ value: String) -> String? {
    // Layer names can come from shared projects. Keep a single visible component
    // and reserve space for both the format suffix and the file extension.
    let separators = CharacterSet(charactersIn: "/:\\").union(.controlCharacters).union(.newlines)
    let trimmed = value.components(separatedBy: separators).joined(separator: "-")
      .trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: ".-")))
    var result = ""
    for character in trimmed {
      guard result.utf8.count + character.utf8.count <= 180 else { break }
      result.append(character)
    }
    return result.isEmpty ? nil : result
  }

  var project: String { (stem ?? "Icon") + ".iconkiln" }
  var batch: String { stem.map { $0 + "-batch.zip" } ?? "icons.zip" }

  func ios(_ format: IOSOptions.Format) -> String {
    let prefix = stem.map { $0 + "-" } ?? ""
    switch format {
    case .composer: return export(.composer)
    case .catalog: return prefix + "app-icon-set.zip"
    case .png: return prefix + "app-icon.png"
    }
  }

  func export(_ format: ExportFormat) -> String {
    let prefix = stem.map { $0 + "-" } ?? ""
    switch format {
    case .png: return "\(stem ?? "icon")-\(size).png"
    case .icns: return (stem ?? "icon") + ".icns"
    case .iconset: return prefix + "iconset.zip"
    case .composer: return prefix + "app-icon.zip"
    case .materials: return prefix + (stem == nil ? "icon-layers.zip" : "layers.zip")
    }
  }
}
