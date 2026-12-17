import CryptoKit
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// The complete PNG read on first import, before any fitting or layer edits.
public struct AppIconBackup: Codable, Equatable, Sendable {
  public let name: String
  public let bundleIdentifier: String?
  public let version: String?
  public let wasCustom: Bool?
  public let png: Data
  public let sha256: String

  /// Returns nil when Finder metadata cannot be read reliably.
  public static func hasCustomIcon(at url: URL) -> Bool? {
    Artwork.hasCustomIcon(at: url)
  }

  fileprivate init(name: String, icon: Artwork.ApplicationIcon) {
    self.name = name
    bundleIdentifier = icon.bundle.bundleIdentifier.flatMap { Self.validIdentifier($0) ? $0 : nil }
    version = ["CFBundleShortVersionString", "CFBundleVersion"].compactMap {
      icon.bundle.infoDictionary?[$0] as? String
    }.first { Self.validLabel($0, limit: 256) }
    wasCustom = icon.wasCustom
    png = icon.png
    sha256 = Self.digest(png)
  }

  private static func digest(_ data: Data) -> String {
    SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
  }

  fileprivate var identity: String {
    if let bundleIdentifier { return "id:" + bundleIdentifier.lowercased() }
    return "name:" + name.lowercased()
  }

  private static func validLabel(_ text: String, limit: Int) -> Bool {
    text.utf8.count <= limit && text.contains(where: { !$0.isWhitespace })
      && text.rangeOfCharacter(from: .controlCharacters) == nil
      && !text.contains("/") && !text.contains("\\")
  }

  private static func validIdentifier(_ text: String) -> Bool {
    validLabel(text, limit: 256) && !text.contains(where: \.isWhitespace)
  }

  fileprivate func validateMetadata() throws {
    guard Self.validLabel(name, limit: 1024), name.count > 4, name.lowercased().hasSuffix(".app"),
      bundleIdentifier.map(Self.validIdentifier) != false,
      version.map({ Self.validLabel($0, limit: 256) }) != false,
      png.count <= PNGIcon.maxBytes
    else { throw EditorError.message(localized("Invalid app icon backup.")) }
  }

  /// Check untrusted project data and recheck before restoration. Ordinary
  /// canvas edits need no rehash or decode of these immutable snapshots.
  public func validate() throws {
    try validateMetadata()
    try validatePNG()
  }

  fileprivate func validatePNG() throws {
    guard sha256.utf8.count == 64, sha256 == Self.digest(png),
      png.starts(with: [0x89, 0x50, 0x4e, 0x47, 13, 10, 26, 10]),
      png.suffix(12).elementsEqual([0, 0, 0, 0, 0x49, 0x45, 0x4e, 0x44, 0xae, 0x42, 0x60, 0x82]),
      let source = try? Artwork.rasterSource(png),
      CGImageSourceGetType(source) as String? == UTType.png.identifier,
      CGImageSourceGetCount(source) == 1,
      let metadata = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
      metadata[kCGImagePropertyPixelWidth] as? Int == IconProject.canvasEdge,
      metadata[kCGImagePropertyPixelHeight] as? Int == IconProject.canvasEdge,
      let image = CGImageSourceCreateImageAtIndex(
        source, 0, [kCGImageSourceShouldCacheImmediately: true] as CFDictionary),
      image.width == IconProject.canvasEdge, image.height == IconProject.canvasEdge,
      CGImageSourceGetStatusAtIndex(source, 0) == .statusComplete
    else { throw EditorError.message(localized("Invalid app icon backup.")) }
  }
}

// Bound the collection before decoding images, including repeated references
// to the same binary plist object. Only the PNG and display metadata persist.
struct AppIconBackups: Codable, Equatable, Sendable {
  private static let limit = 16
  private(set) var entries: [AppIconBackup] = []

  init() {}

  mutating func record(name: String, icon: Artwork.ApplicationIcon) throws {
    try append(AppIconBackup(name: name, icon: icon), fromDisk: false)
  }

  private mutating func append(_ backup: AppIconBackup, fromDisk: Bool) throws {
    try backup.validateMetadata()
    if entries.contains(where: { $0.identity == backup.identity }) {
      if fromDisk { throw EditorError.message(localized("Invalid app icon backup.")) }
      return
    }
    guard entries.count < Self.limit,
      entries.reduce(0, { $0 + $1.png.count }) + backup.png.count <= IconProject.assetLimit
    else {
      throw EditorError.message(localized("A project can store up to 16 app icon backups totaling 32 MiB."))
    }
    if fromDisk { try backup.validatePNG() }
    entries.append(backup)
  }

  init(from decoder: Decoder) throws {
    var list = try decoder.unkeyedContainer()
    guard let count = list.count, (1...Self.limit).contains(count) else {
      throw EditorError.message(localized("Invalid app icon backup."))
    }
    while !list.isAtEnd {
      try append(list.decode(AppIconBackup.self), fromDisk: true)
    }
  }

  func encode(to encoder: Encoder) throws {
    try entries.encode(to: encoder)
  }
}
