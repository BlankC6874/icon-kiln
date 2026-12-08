import Foundation
import ImageIO
import UniformTypeIdentifiers

public enum PNGError: LocalizedError {
    case sizeLimit, pixelLimit, invalidFile, invalidSize, renderFailed

    public var errorDescription: String? {
        switch self {
        case .sizeLimit: return "文件超过 8 MiB，请选择较小的 PNG。"
        case .pixelLimit: return "图片超过 1600 万像素，请缩小原图。"
        case .invalidFile: return "无法读取完整的 PNG，请重新选择或导出原图。"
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
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        try self.init(data: handle.read(upToCount: Self.maxBytes + 1) ?? Data())
    }

    public init(data: Data) throws {
        guard data.count <= Self.maxBytes else { throw PNGError.sizeLimit }
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              CGImageSourceGetType(source) as String? == UTType.png.identifier,
              CGImageSourceGetCount(source) > 0,
              CGImageSourceGetStatus(source) == .statusComplete,
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = props[kCGImagePropertyPixelWidth] as? Int, width > 0,
              let height = props[kCGImagePropertyPixelHeight] as? Int, height > 0
        else { throw PNGError.invalidFile }
        guard width <= 16_000_000 / height else { throw PNGError.pixelLimit }
        original = data
    }

    public func render(size: Int) throws -> Data {
        guard Self.sizes.contains(size) else { throw PNGError.invalidSize }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: size,
            kCGImageSourceShouldCacheImmediately: true
        ]
        guard let source = CGImageSourceCreateWithData(original as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
              CGImageSourceGetStatusAtIndex(source, 0) == .statusComplete
        else { throw PNGError.invalidFile }
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                                      bytesPerRow: size * 4, space: colorSpace,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { throw PNGError.renderFailed }
        let edge = CGFloat(size)
        let scale = edge / CGFloat(max(image.width, image.height))
        let width = max(1, (CGFloat(image.width) * scale).rounded())
        let height = max(1, (CGFloat(image.height) * scale).rounded())
        context.clear(CGRect(x: 0, y: 0, width: edge, height: edge))
        context.interpolationQuality = .high
        context.draw(image, in: CGRect(x: floor((edge - width) / 2), y: floor((edge - height) / 2),
                                       width: width, height: height))
        let bytes = NSMutableData()
        guard let output = context.makeImage(),
              let dest = CGImageDestinationCreateWithData(bytes, UTType.png.identifier as CFString, 1, nil)
        else { throw PNGError.renderFailed }
        CGImageDestinationAddImage(dest, output, nil)
        guard CGImageDestinationFinalize(dest) else { throw PNGError.renderFailed }
        return bytes as Data
    }
}
