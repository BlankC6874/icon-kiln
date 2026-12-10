import AppKit
import UniformTypeIdentifiers

/// The unmodified Finder artwork for each template family. Ask the running OS
/// for a declared type instead of shipping copies of its icon resources.
public enum SystemIcon: CaseIterable, Sendable {
  case application, folder, document, disk, removable

  // The system drive artwork remains available to projects that already use it.
  public static let browserChoices: [Self] = [.application, .folder, .document, .removable]

  public var title: String {
    switch self {
    case .application: return localized("App Icon")
    case .folder: return localized("Folder")
    case .document: return localized("Document")
    case .disk: return localized("System Drive")
    case .removable: return localized("Removable Media")
    }
  }

  private var type: UTType? {
    switch self {
    case .application: return .applicationBundle
    case .folder: return .folder
    case .document: return .data
    // Finder's standard hard-disk and removable-media icon type codes.
    case .disk:
      return UTType(
        tag: "hdsk", tagClass: UTTagClass(rawValue: "com.apple.ostype"), conformingTo: nil)
    case .removable:
      return UTType(
        tag: "rmov", tagClass: UTTagClass(rawValue: "com.apple.ostype"), conformingTo: nil)
    }
  }

  private static let images: [Self: CGImage] = {
    var images: [Self: CGImage] = [:]
    for icon in allCases {
      guard let type = icon.type, type.isDeclared else { continue }
      let image = NSWorkspace.shared.icon(for: type)
      var bounds = CGRect(x: 0, y: 0, width: 1024, height: 1024)
      images[icon] = image.cgImage(forProposedRect: &bounds, context: nil, hints: nil)
    }
    return images
  }()

  public var image: CGImage? { Self.images[self] }

  public func template(folderMode: IconTemplate) -> IconTemplate {
    switch self {
    case .application: return .application
    case .folder: return folderMode.systemIcon == .folder ? folderMode : .finderBadge
    case .document: return .systemDocument
    case .disk: return .systemDisk
    case .removable: return .systemRemovable
    }
  }
}

extension IconTemplate {
  public var systemIcon: SystemIcon? {
    switch self {
    case .application: return .application
    case .finderBadge, .finderTinted, .finderCover: return .folder
    case .systemDocument: return .document
    case .systemDisk: return .disk
    case .systemRemovable: return .removable
    default: return nil  // Saved compositions from earlier builds.
    }
  }
}
