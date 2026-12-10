import AppKit
import UniformTypeIdentifiers

public enum TemplateFamily: CaseIterable, Sendable {
  case application, folder, document, storage

  public var title: String {
    switch self {
    case .application: return localized("App Icon")
    case .folder: return localized("Folder")
    case .document: return localized("Document")
    case .storage: return localized("Storage Media")
    }
  }

  public func template(folderMode: IconTemplate, storageMode: IconTemplate) -> IconTemplate {
    switch self {
    case .application: return .application
    case .folder: return folderMode.family == .folder ? folderMode : .finderBadge
    case .document: return .systemDocument
    case .storage: return storageMode.family == .storage ? storageMode : .systemDiskImage
    }
  }
}

/// The unmodified Finder artwork for a concrete template style.
public enum SystemIcon: CaseIterable, Sendable {
  case application, folder, document, diskImage, disk, removable

  private var type: UTType? {
    switch self {
    case .application: return .applicationBundle
    case .folder: return .folder
    case .document: return .data
    case .diskImage: return UTType(filenameExtension: "dmg")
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
}

extension IconTemplate {
  public static let storageStyles: [Self] = [.systemDiskImage, .systemDisk, .systemRemovable]

  public var family: TemplateFamily? {
    switch systemIcon {
    case .application: return .application
    case .folder: return .folder
    case .document: return .document
    case .diskImage, .disk, .removable: return .storage
    case nil: return nil
    }
  }

  public var systemIcon: SystemIcon? {
    switch self {
    case .application: return .application
    case .finderBadge, .finderTinted, .finderCover: return .folder
    case .systemDocument: return .document
    case .systemDiskImage: return .diskImage
    case .systemDisk: return .disk
    case .systemRemovable: return .removable
    default: return nil  // Saved compositions from earlier builds.
    }
  }
}
