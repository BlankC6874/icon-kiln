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
  case original, tile, folder, document
  case finderBadge, finderTinted, finderCover, documentCover, drive, usb, sdCard, photoStack
  case systemDocument, systemDisk, systemRemovable
  public var title: String {
    switch self {
    case .original: return "原图"
    case .tile: return "底板"
    case .folder: return "文件夹"
    case .document: return "文档"
    case .finderBadge: return "原色徽标"
    case .finderTinted: return "着色徽标"
    case .finderCover: return "文件夹封面"
    case .documentCover: return "满版文档"
    case .drive: return "外置驱动器"
    case .usb: return "U 盘"
    case .sdCard: return "SD 卡"
    case .photoStack: return "照片堆栈"
    case .systemDocument: return "文档"
    case .systemDisk: return "系统盘"
    case .systemRemovable: return "可移动介质"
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

  public static func importing(_ url: URL) throws -> Self {
    if url.pathExtension.lowercased() == "app" {
      return Self(
        name: url.lastPathComponent, content: .image(try Artwork.applicationIcon(at: url)))
    }
    let bytes = try boundedRead(url, limit: PNGIcon.maxBytes)
    _ = try Artwork.image(bytes, maximum: 256)
    return Self(name: url.lastPathComponent, content: .image(bytes))
  }
}

func boundedRead(_ url: URL, limit: Int) throws -> Data {
  guard try url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else {
    throw EditorError.message("请选择普通文件。")
  }
  let handle = try FileHandle(forReadingFrom: url)
  defer { try? handle.close() }
  let data = try handle.read(upToCount: limit + 1) ?? Data()
  guard data.count <= limit else { throw EditorError.message("文件超过 \(limit / 1024 / 1024) MiB。") }
  return data
}

public struct IconProject: Codable, Equatable, Sendable {
  public static let layerLimit = 16
  public static let assetLimit = 32 * 1024 * 1024
  public private(set) var version = 1
  public var template: IconTemplate = .finderBadge
  public var exportFormat: ExportFormat?
  public var background = Ink(79, 142, 190)
  public var transparent = true
  public var padding = 0.0
  public var size = 256
  public var layers: [IconLayer] = []
  public init() {}

  public func validated(checkImages: Bool = false) throws {
    guard version == 1 else { throw EditorError.message("此项目版本暂不支持。") }
    guard layers.count <= Self.layerLimit, Set(layers.map(\.id)).count == layers.count,
      PNGIcon.sizes.contains(size), (0...0.4).contains(padding)
    else {
      throw EditorError.message("项目尺寸、留白或图层数量无效（最多 16 层）。")
    }
    var total = 0
    for layer in layers {
      guard (0.1...4).contains(layer.scale), (-1...1).contains(layer.x),
        (-1...1).contains(layer.y), (0...1).contains(layer.opacity),
        layer.name.utf8.count <= 1024
      else { throw EditorError.message("图层参数无效。") }
      switch layer.content {
      case .text(let text):
        guard !text.isEmpty, text.utf8.count <= 512 else {
          throw EditorError.message("文字须为 1 至 512 字节。")
        }
      case .image(let data):
        total += data.count
        guard data.count <= PNGIcon.maxBytes, total <= Self.assetLimit else {
          throw EditorError.message("单张图片限 8 MiB，项目素材合计限 32 MiB。")
        }
        if checkImages { _ = try Artwork.image(data, maximum: 256) }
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
      let project = try? PropertyListDecoder().decode(Self.self, from: data)
    else { throw EditorError.message("无法读取 Icon Kiln 项目。") }
    try project.validated(checkImages: true)
    return project
  }
}
