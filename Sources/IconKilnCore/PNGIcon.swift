import Foundation
import ImageIO
import UniformTypeIdentifiers

public enum PNGError: LocalizedError {
  case sizeLimit, pixelLimit, invalidFile, invalidSize, renderFailed

  public var errorDescription: String? {
    switch self {
    case .sizeLimit: return "文件超过 8 MiB，请选择较小的图片。"
    case .pixelLimit: return "图片超过 1600 万像素，请缩小原图。"
    case .invalidFile: return "无法读取图片，请检查文件格式和内容。"
    case .invalidSize: return "请选择列表中的输出尺寸。"
    case .renderFailed: return "无法生成图标，请重新选择图片。"
    }
  }
}

public struct PNGIcon: Sendable {
  public static let sizes = [64, 128, 256, 512, 1024]
  public static let maxBytes = 8 * 1024 * 1024
  private let original: Data

  public init(file: URL) throws {
    try self.init(data: boundedRead(file, limit: Self.maxBytes))
  }

  public init(data: Data) throws {
    guard data.count <= Self.maxBytes else { throw PNGError.sizeLimit }
    let source = try Artwork.rasterSource(data)
    guard CGImageSourceGetType(source) as String? == UTType.png.identifier else {
      throw PNGError.invalidFile
    }
    original = data
  }

  public func render(size: Int) throws -> Data {
    guard Self.sizes.contains(size) else { throw PNGError.invalidSize }
    var project = IconProject()
    project.template = .original
    project.layers = [IconLayer(name: "PNG", content: .image(original))]
    return try project.render(edge: size)
  }
}
