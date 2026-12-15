import CoreGraphics
import Foundation
import UniformTypeIdentifiers

public enum EditorError: LocalizedError {
  case message(String)
  public var errorDescription: String? {
    switch self {
    case .message(let reason): return reason
    }
  }
}

public enum IconTemplate: String, Codable, CaseIterable, Sendable {
  case application, original, tile, folder, document
  case finderBadge, finderTinted, finderCover, documentCover, drive, usb, sdCard, photoStack
  case systemDocument, systemDisk, systemRemovable, systemDiskImage
  public var title: String {
    switch self {
    case .application: return localized("App Icon")
    case .original: return localized("Original")
    case .tile: return localized("Base Plate")
    case .folder: return localized("Folder")
    case .document: return localized("Document")
    case .finderBadge: return localized("Full-Color Badge")
    case .finderTinted: return localized("Badge on a Tinted Folder")
    case .finderCover: return localized("Folder Cover")
    case .documentCover: return localized("Full-Bleed Document")
    case .drive: return localized("External Drive")
    case .usb: return localized("USB Drive")
    case .sdCard: return localized("SD Card")
    case .photoStack: return localized("Photo Stack")
    case .systemDocument: return localized("Plain Document")
    case .systemDiskImage: return localized("DMG Installer")
    case .systemDisk: return localized("System Drive")
    case .systemRemovable: return localized("Removable Media")
    }
  }
}

public struct Ink: Codable, Equatable, Sendable {
  public var red, green, blue: UInt8
  public init(_ red: UInt8, _ green: UInt8, _ blue: UInt8) {
    self.red = red
    self.green = green
    self.blue = blue
  }
  var cg: CGColor {
    CGColor(
      srgbRed: CGFloat(red) / 255, green: CGFloat(green) / 255,
      blue: CGFloat(blue) / 255, alpha: 1)
  }
}

public struct IconLayer: Codable, Identifiable, Equatable, Sendable {
  public enum Content: Codable, Equatable, Sendable {
    case image(Data)
    case text(String)
  }
  public let id: UUID
  public var name: String
  public var content: Content
  // Only the App Icon canvas uses this crop. Keep the complete PNG as the source.
  var appIconBounds: CGRect?
  public var scale = 1.0
  public var x = 0.0, y = 0.0
  public var composerTint: Ink?
  public var opacity = 1.0
  public var fillFrame = false
  public var removeBackground = false
  public var ink = Ink(32, 32, 36)
  public init(name: String, content: Content) {
    id = UUID()
    self.name = name
    self.content = content
  }
  public static let importTypes: [UTType] = [.png, .jpeg, .svg, .applicationBundle]

  public static func importing(_ url: URL, fitAppIcons: Bool = true) throws -> Self {
    if url.pathExtension.lowercased() == "app" {
      let icon = try Artwork.applicationIcon(at: url, fitToFrame: fitAppIcons)
      var layer = Self(name: url.lastPathComponent, content: .image(icon.png))
      layer.appIconBounds = icon.bounds
      return layer
    }
    let bytes = try boundedRead(url, limit: PNGIcon.maxBytes)
    _ = try Artwork.image(bytes, maximum: 256)
    return Self(name: url.lastPathComponent, content: .image(bytes))
  }

  // Fitting bounds belong to the source, while adjustments belong to the layer.
  public mutating func replaceImage(from url: URL, fitAppIcons: Bool) throws {
    guard case .image = content else { throw EditorError.message(localized("Invalid layer settings.")) }
    let imported = try Self.importing(url, fitAppIcons: fitAppIcons)
    name = imported.name
    content = imported.content
    appIconBounds = imported.appIconBounds
  }
}

func boundedRead(_ url: URL, limit: Int) throws -> Data {
  guard try url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else {
    throw EditorError.message(localized("Choose a regular file."))
  }
  let handle = try FileHandle(forReadingFrom: url)
  defer { try? handle.close() }
  let data = try handle.read(upToCount: limit + 1) ?? Data()
  guard data.count <= limit else { throw EditorError.message(localized("The file exceeds \(limit / 1024 / 1024) MiB.")) }
  return data
}

public struct IconProject: Codable, Equatable, Sendable {
  public static let canvasEdge = 1024
  public static let layerLimit = 16
  public static let assetLimit = 32 * 1024 * 1024
  public private(set) var version = 1
  public var template: IconTemplate = .finderBadge {
    didSet { updateFileVersion() }
  }
  // A missing value identifies projects saved before drive-face alignment.
  private(set) var centersOnDriveFace: Bool? = true
  public var exportFormat: ExportFormat?
  private var designGeneration: Int?
  private var previewAppearance: AppleIconPreview.Appearance?
  public var generation: Int {
    get { designGeneration ?? 27 }
    set { designGeneration = newValue }
  }
  public var appearance: AppleIconPreview.Appearance {
    get { previewAppearance ?? .standard }
    set { previewAppearance = newValue }
  }

  public var availableFormats: [ExportFormat] {
    ExportFormat.allCases.filter { template == .application || !$0.layered }
  }

  private static let defaultBackground = Ink(79, 142, 190)
  public var background = IconProject.defaultBackground
  private var appBackgroundChoice: Bool? {
    didSet { updateFileVersion() }
  }
  public var hasAppBackground: Bool {
    get { appBackgroundChoice ?? !layers.contains { $0.appIconBounds != nil } }
    set { appBackgroundChoice = newValue }
  }
  public var appBackgroundColor: Ink {
    get { background }
    set {
      background = newValue
      hasAppBackground = true
    }
  }
  public var transparent = true
  public var padding = 0.0
  public var size = 256
  public var layers: [IconLayer] = [] {
    didSet { updateFileVersion() }
  }
  public init() {}

  // Older readers ignore unknown keys. Refuse a lossy downgrade even when a
  // fitted layer or an explicit no-fill choice is hidden by another template.
  private static let fileVersions = 1...2
  private mutating func updateFileVersion() {
    guard Self.fileVersions.contains(version) else { return }
    let needsNewTemplate = template == .systemDiskImage ||
      (template.family == .storage && centersOnDriveFace == true)
    let needsAppSettings = appBackgroundChoice == false || layers.contains { $0.appIconBounds != nil }
    version = needsNewTemplate || needsAppSettings ? 2 : 1
  }

  public func validated(checkImages: Bool = false) throws {
    guard Self.fileVersions.contains(version) else {
      throw EditorError.message(localized("This project version is not supported."))
    }
    guard layers.count <= Self.layerLimit, Set(layers.map(\.id)).count == layers.count,
      [26, 27].contains(generation), PNGIcon.sizes.contains(size), (0...0.4).contains(padding)
    else {
      throw EditorError.message(localized("Invalid project dimensions, padding, or layer count (maximum 16 layers)."))
    }
    var total = 0
    for layer in layers {
      if let bounds = layer.appIconBounds {
        let canvas = CGRect(x: 0, y: 0, width: Self.canvasEdge, height: Self.canvasEdge)
        guard case .image = layer.content, bounds.size.width > 0, bounds.size.height > 0,
          bounds.integral == bounds, canvas.contains(bounds)
        else { throw EditorError.message(localized("Invalid layer settings.")) }
      }
      guard (0.1...4).contains(layer.scale), (-1...1).contains(layer.x),
        (-1...1).contains(layer.y), (0...1).contains(layer.opacity),
        layer.name.utf8.count <= 1024
      else { throw EditorError.message(localized("Invalid layer settings.")) }
      switch layer.content {
      case .text(let text):
        guard !text.isEmpty, text.utf8.count <= 512 else {
          throw EditorError.message(localized("Text must be between 1 and 512 bytes."))
        }
      case .image(let data):
        total += data.count
        guard data.count <= PNGIcon.maxBytes, total <= Self.assetLimit else {
          throw EditorError.message(localized("Each image is limited to 8 MiB, with a total of 32 MiB per project."))
        }
        if checkImages {
          let image = try Artwork.decodedImage(data, maximum: 256)
          if layer.appIconBounds != nil {
            guard data.starts(with: [0x89, 0x50, 0x4e, 0x47]),
              image.size == CGSize(width: Self.canvasEdge, height: Self.canvasEdge)
            else { throw EditorError.message(localized("Invalid layer settings.")) }
          }
        }
      }
    }
  }

  public func save(to url: URL) throws {
    try validated()
    let encoder = PropertyListEncoder()
    encoder.outputFormat = .binary
    try encoder.encode(self).write(to: url, options: .atomic)
  }

  public static func open(_ url: URL) throws -> Self {
    let data = try boundedRead(url, limit: assetLimit + 1024 * 1024)
    guard data.starts(with: Data("bplist00".utf8)),
      var project = try? PropertyListDecoder().decode(Self.self, from: data)
    else { throw EditorError.message(localized("Could not read the Icon Kiln project.")) }
    // Earlier projects identified the app canvas by its layered export format.
    if project.exportFormat?.layered == true { project.template = .application }
    // Older app projects stored a chosen color without a separate fill setting.
    if project.template == .application, project.appBackgroundChoice == nil,
      project.background != defaultBackground, project.hasAppBackground {
      project.hasAppBackground = true
    }
    if project.centersOnDriveFace == nil {
      project.centersOnDriveFace = project.template.family != .storage || project.layers.isEmpty
    }
    try project.validated(checkImages: true)
    // Synthesized decoding skips property observers. Early builds wrote new
    // settings under v1, so protect them on the next save too.
    project.updateFileVersion()
    return project
  }
}
