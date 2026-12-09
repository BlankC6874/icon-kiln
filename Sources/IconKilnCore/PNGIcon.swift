import Foundation
import ImageIO
import UniformTypeIdentifiers

public enum PNGError: LocalizedError {
  case sizeLimit, pixelLimit, invalidFile, invalidSize, renderFailed

  public var errorDescription: String? {
    switch self {
    case .sizeLimit: return localized("The file exceeds 8 MiB. Choose a smaller image.")
    case .pixelLimit: return localized("The image exceeds 16 million pixels. Reduce its dimensions first.")
    case .invalidFile: return localized("Could not read the image. Check the file format and contents.")
    case .invalidSize: return localized("Choose one of the listed output sizes.")
    case .renderFailed: return localized("Could not render the icon. Try selecting the image again.")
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
