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
  case systemDocument, adaptiveDocument, systemDisk, systemRemovable, systemDiskImage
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
    case .adaptiveDocument: return localized("Adaptive Document")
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
  public private(set) var id: UUID
  public var name: String
  public var content: Content
  // Omit the key for visible layers so showing a layer restores its legacy encoding.
  private var hidden: Bool?
  public var isVisible: Bool {
    get { hidden != true }
    set { hidden = newValue ? nil : true }
  }
  // A lock protects edits. It never removes a layer from the composition.
  private var locked: Bool?
  public var isLocked: Bool {
    get { locked == true }
    set { locked = newValue ? true : nil }
  }
  // Only the App Icon canvas uses this crop. Keep the complete PNG as the source.
  var appIconBounds: CGRect?
  // A snapshot imported with app fitting off is still an app, even after a rename.
  private var unfittedAppIcon: Bool?
  public private(set) var trimmedBounds: CGRect?

  public var canTrimTransparency: Bool {
    guard case .image(let data) = content, appIconBounds == nil, unfittedAppIcon != true else { return false }
    return !data.starts(with: [0xff, 0xd8])
  }

  @discardableResult
  public mutating func trimTransparency() throws -> Bool {
    guard !isLocked, canTrimTransparency, case .image(let data) = content,
      let bounds = try Artwork.contentBounds(data) else { return false }
    trimmedBounds = bounds
    return true
  }

  public mutating func restoreBounds() {
    if !isLocked { trimmedBounds = nil }
  }

  public var scale = 1.0
  public var x = 0.0, y = 0.0
  public var composerTint: Ink?
  public var opacity = 1.0
  public var fillFrame = false
  // Legacy projects keep this effect only for the original artwork and its copies.
  public var removeBackground = false
  public var ink = Ink(32, 32, 36)
  public init(name: String, content: Content) {
    id = UUID()
    self.name = name
    self.content = content
  }

  public func duplicated() -> Self {
    var copy = self
    copy.id = UUID()
    copy.isLocked = false
    return copy
  }

  public static let importTypes: [UTType] = [.png, .jpeg, .svg, .applicationBundle]

  public static func pasted(_ data: Data, isTIFF: Bool) throws -> Self {
    let bytes = isTIFF ? try Artwork.clipboardPNG(fromTIFF: data) : data
    _ = try Artwork.image(bytes, maximum: 256)
    return Self(name: localized("Pasted Image"), content: .image(bytes))
  }

  public static func importing(_ url: URL, fitAppIcons: Bool = true) throws -> Self {
    try read(url, fitAppIcons: fitAppIcons).layer
  }

  fileprivate static func read(_ url: URL, fitAppIcons: Bool) throws
    -> (layer: Self, icon: Artwork.ApplicationIcon?)
  {
    if url.pathExtension.lowercased() == "app" {
      let icon = try Artwork.applicationIcon(at: url, fitToFrame: fitAppIcons)
      var layer = Self(name: url.lastPathComponent, content: .image(icon.png))
      layer.appIconBounds = icon.bounds
      if icon.bounds == nil { layer.unfittedAppIcon = true }
      return (layer, icon)
    }
    let bytes = try boundedRead(url, limit: PNGIcon.maxBytes)
    _ = try Artwork.image(bytes, maximum: 256)
    return (Self(name: url.lastPathComponent, content: .image(bytes)), nil)
  }

  // Fitting bounds belong to the source, while adjustments belong to the layer.
  public mutating func replaceImage(from url: URL, fitAppIcons: Bool) throws {
    guard !isLocked, case .image = content else { throw EditorError.message(localized("Invalid layer settings.")) }
    try replaceImage(with: Self.importing(url, fitAppIcons: fitAppIcons))
  }

  fileprivate mutating func replaceImage(with imported: Self) throws {
    var source = imported
    if trimmedBounds != nil { try source.trimTransparency() }
    removeBackground = false
    trimmedBounds = source.trimmedBounds
    unfittedAppIcon = source.unfittedAppIcon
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
  // Store only nonempty labels. RawRepresentable rejects malformed strings
  // during decoding, both in projects and in locally saved presets.
  private struct DocumentLabel: RawRepresentable, Codable, Equatable, Sendable {
    static let maxBytes = 128
    let rawValue: String

    init?(rawValue: String) {
      guard !rawValue.isEmpty, rawValue.utf8.count <= Self.maxBytes,
        IconProject.normalizedDocumentExtension(rawValue) == rawValue else { return nil }
      self.rawValue = rawValue
    }
  }

  public static func normalizedDocumentExtension(_ raw: String) -> String {
    let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: ".+-_"))
    var label = ""
    for character in raw.uppercased() where character.unicodeScalars.allSatisfy(allowed.contains) {
      if label.isEmpty && character == "." { continue }
      // A single displayed character can contain many combining marks.
      guard label.utf8.count + character.utf8.count <= DocumentLabel.maxBytes else { break }
      label.append(character)
      if label.count == 12 { break }
    }
    return label
  }

  private var documentLabel: DocumentLabel? {
    didSet { updateFileVersion() }
  }
  public var documentExtension: String {
    get { documentLabel?.rawValue ?? "" }
    set { documentLabel = DocumentLabel(rawValue: Self.normalizedDocumentExtension(newValue)) }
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

  // A missing key keeps v1–v6 files readable. Reset all options to restore
  // the minimum version required by the rest of the artwork.
  private var iosOptions: IOSOptions? {
    didSet { updateFileVersion() }
  }
  public var ios: IOSOptions {
    get { iosOptions ?? IOSOptions() }
    set { iosOptions = newValue == IOSOptions() ? nil : newValue }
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
    get { appBackgroundChoice ?? !layers.contains { $0.isVisible && $0.appIconBounds != nil } }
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
  public var hasVisibleLayers: Bool { layers.contains(where: \.isVisible) }
  private var backups: AppIconBackups?
  public var appIconBackups: [AppIconBackup] { backups?.entries ?? [] }
  public init() {}

  /// Only an import into a project records a snapshot. Batch replacements and
  /// legacy image layers do not infer an application's identity from its name.
  public mutating func importArtwork(
    from url: URL, replacing index: Int? = nil, fitAppIcons: Bool = true
  ) throws {
    if let index {
      guard layers.indices.contains(index), !layers[index].isLocked, case .image = layers[index].content else {
        throw EditorError.message(localized("Invalid layer settings."))
      }
    } else if layers.count >= Self.layerLimit {
      throw EditorError.message(localized("A project can contain up to 16 layers."))
    }
    var updated = self
    let (layer, icon) = try IconLayer.read(url, fitAppIcons: fitAppIcons)
    if let icon {
      var history = updated.backups ?? AppIconBackups()
      try history.record(name: layer.name, icon: icon)
      updated.backups = history
    }
    if let index {
      try updated.layers[index].replaceImage(with: layer)
    } else {
      updated.layers.append(layer)
    }
    try updated.validated()
    self = updated
  }

  // Older readers ignore unknown keys. Refuse a lossy downgrade even when a
  // fitted layer or an explicit no-fill choice is hidden by another template.
  private static let fileVersions = 1...7
  private static let legacyFileLimit = assetLimit + 1024 * 1024
  private static let fileLimit = legacyFileLimit + assetLimit
  private var requiredFileVersion: Int {
    if iosOptions != nil { return 7 }
    if template == .adaptiveDocument || documentLabel != nil { return 6 }
    if layers.contains(where: \.isLocked) { return 5 }
    if layers.contains(where: { !$0.isVisible || $0.trimmedBounds != nil }) { return 4 }
    if backups != nil { return 3 }
    let needsNewTemplate = template == .systemDiskImage ||
      (template.family == .storage && centersOnDriveFace == true)
    let needsAppSettings = appBackgroundChoice == false || layers.contains { $0.appIconBounds != nil }
    return needsNewTemplate || needsAppSettings ? 2 : 1
  }

  private func validateFileVersion() throws {
    // Early v1 and v2 files can have interchangeable version tags.
    let required = requiredFileVersion
    guard Self.fileVersions.contains(version), version == required || (version <= 2 && required <= 2)
    else { throw EditorError.message(localized("This project version is not supported.")) }
    if let iosOptions, iosOptions == IOSOptions() || !iosOptions.isValid {
      throw EditorError.message(localized("Could not read the Icon Kiln project."))
    }
    if version >= 6, template != .application, exportFormat?.layered == true {
      throw EditorError.message(localized("Unrecognized export format."))
    }
  }

  private mutating func updateFileVersion() {
    guard Self.fileVersions.contains(version) else { return }
    version = requiredFileVersion
  }

  public func validated(checkImages: Bool = false) throws {
    try validateFileVersion()
    guard layers.count <= Self.layerLimit, Set(layers.map(\.id)).count == layers.count,
      [26, 27].contains(generation), PNGIcon.sizes.contains(size), (0...0.4).contains(padding)
    else {
      throw EditorError.message(localized("Invalid project dimensions, padding, or layer count (maximum 16 layers)."))
    }
    var total = 0
    for layer in layers {
      if let bounds = layer.trimmedBounds {
        guard layer.canTrimTransparency, bounds.size.width > 0, bounds.size.height > 0,
          bounds.minX >= 0, bounds.minY >= 0, bounds.maxX <= 16_000_000, bounds.maxY <= 16_000_000,
          bounds.integral == bounds
        else { throw EditorError.message(localized("Invalid layer settings.")) }
      }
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
          // Keep the saved framing even if another OS rasterizes an SVG edge differently.
          if let bounds = layer.trimmedBounds, !Artwork.trimCanvas(data, size: image.size).contains(bounds) {
            throw EditorError.message(localized("Invalid layer settings."))
          }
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
    let data = try encoder.encode(self)
    guard data.count <= (backups == nil ? Self.legacyFileLimit : Self.fileLimit) else {
      throw EditorError.message(localized("Invalid app icon backup."))
    }
    try data.write(to: url, options: .atomic)
  }

  public static func open(_ url: URL) throws -> Self {
    let data = try boundedRead(url, limit: fileLimit)
    let unreadable = EditorError.message(localized("Could not read the Icon Kiln project."))
    guard data.starts(with: Data("bplist00".utf8)) else { throw unreadable }
    var project: Self
    do {
      project = try PropertyListDecoder().decode(Self.self, from: data)
    } catch let error as EditorError {
      throw error
    } catch {
      throw unreadable
    }
    // Check the stored version before any migration can update it.
    try project.validateFileVersion()
    guard project.backups != nil || data.count <= legacyFileLimit
    else { throw EditorError.message(localized("Invalid app icon backup.")) }
    // Earlier projects identified the app canvas by its layered export format.
    if project.version < 6, project.exportFormat?.layered == true { project.template = .application }
    // Older app projects stored a chosen color without a separate fill setting.
    if project.version < 4, project.template == .application, project.appBackgroundChoice == nil,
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

extension IconProject {
  // Explicitly list reusable settings. Source data, names, IDs, fitted bounds,
  // app icon backups and iOS options belong exclusively to the destination project.
  public struct Preset: Codable, Sendable {
    private struct Layer: Codable, Sendable {
      let isText: Bool
      let scale, x, y, opacity: Double
      let fillFrame, removeBackground: Bool
      let ink: Ink
      let composerTint: Ink?

      static func containsText(_ layer: IconLayer) -> Bool {
        if case .text = layer.content { return true }
        return false
      }

      init(_ layer: IconLayer) {
        isText = Self.containsText(layer)
        scale = layer.scale
        x = layer.x
        y = layer.y
        opacity = layer.opacity
        fillFrame = layer.fillFrame
        // Older builds require this key. Presets no longer transfer the effect.
        removeBackground = false
        ink = layer.ink
        composerTint = layer.composerTint
      }

      func apply(to layer: inout IconLayer) {
        layer.scale = scale
        layer.x = x
        layer.y = y
        layer.opacity = opacity
        layer.fillFrame = fillFrame
        layer.ink = ink
        layer.composerTint = composerTint
      }
    }

    private let template: IconTemplate
    private let documentLabel: DocumentLabel?
    private let centersOnDriveFace: Bool?
    private let generation: Int?
    private let appearance: AppleIconPreview.Appearance?
    private let background: Ink
    private let appBackground: Bool?
    private let transparent: Bool
    private let padding: Double
    private let format: ExportFormat?
    private let size: Int
    private let layers: [Layer]

    public init(_ project: IconProject) {
      template = project.template
      documentLabel = template == .adaptiveDocument ? project.documentLabel : nil
      centersOnDriveFace = project.centersOnDriveFace
      generation = project.designGeneration
      appearance = project.previewAppearance
      background = project.background
      // Automatic fill depends on the source artwork. Capture the choice the
      // user sees on the app canvas before swapping between apps and images.
      appBackground = template == .application ? project.hasAppBackground : project.appBackgroundChoice
      transparent = project.transparent
      padding = project.padding
      format = project.exportFormat
      size = project.size
      layers = project.layers.map(Layer.init)
    }

    public func applying(to project: IconProject) throws -> IconProject {
      var result = project
      if !layers.isEmpty {
        guard layers.map(\.isText) == project.layers.map(Layer.containsText) else {
          let order = layers.reversed().map { $0.isText ? localized("Text") : localized("Image") }
            .joined(separator: " · ")
          throw EditorError.message(localized("Match these layers from top to bottom, including hidden layers.\n\(order)"))
        }
        for index in layers.indices {
          layers[index].apply(to: &result.layers[index])
          let original = project.layers[index]
          if original.isLocked && result.layers[index] != original {
            throw EditorError.message(localized("Unlock “\(original.name)” before applying this preset."))
          }
        }
      }
      result.centersOnDriveFace = centersOnDriveFace
      result.template = template
      if template == .adaptiveDocument { result.documentLabel = documentLabel }
      result.designGeneration = generation
      result.previewAppearance = appearance
      result.background = background
      result.appBackgroundChoice = appBackground
      result.transparent = transparent
      result.padding = padding
      result.exportFormat = format
      result.size = size
      guard result.availableFormats.contains(format ?? .png) else {
        throw EditorError.message(localized("Unrecognized export format."))
      }
      try result.validated()
      return result
    }
  }
}
