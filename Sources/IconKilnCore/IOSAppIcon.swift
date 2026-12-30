import Foundation
import ImageIO

/// Unmasked, single-size artwork for an iOS / iPadOS asset catalog.
public enum IOSAppIcon {
  public enum Variant: String, CaseIterable, Sendable {
    case standard, dark, tinted

    fileprivate var filename: String {
      switch self {
      case .standard: return "AppIcon.png"
      case .dark: return "AppIcon-Dark.png"
      case .tinted: return "AppIcon-Tinted.png"
      }
    }
  }

  public struct Adjustments: Equatable, Sendable {
    public var darkBrightness: Double = 0
    public var tintedBrightness: Double = 0
    public init() {}
  }

  public static func png(
    _ project: IconProject, variant: Variant = .standard, adjustments: Adjustments = .init()
  ) throws -> Data {
    try Canvas(project, adjustments: adjustments).png(variant)
  }

  public static func write(
    _ project: IconProject, to url: URL, adjustments: Adjustments = .init()
  ) throws {
    let canvas = try Canvas(project, adjustments: adjustments)
    let manager = FileManager.default
    let scratch = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let set = scratch.appendingPathComponent("AppIcon.appiconset")
    defer { try? manager.removeItem(at: scratch) }
    try manager.createDirectory(at: set, withIntermediateDirectories: true)
    var images: [[String: Any]] = []
    for variant in Variant.allCases {
      try canvas.png(variant).write(to: set.appendingPathComponent(variant.filename))
      var entry: [String: Any] = [
        "filename": variant.filename, "idiom": "universal", "platform": "ios", "size": "1024x1024",
      ]
      if variant != .standard {
        entry["appearances"] = [["appearance": "luminosity", "value": variant.rawValue]]
      }
      images.append(entry)
    }
    let manifest: [String: Any] = ["images": images, "info": ["author": "xcode", "version": 1]]
    try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted, .sortedKeys])
      .write(to: set.appendingPathComponent("Contents.json"))
    try Task.checkCancellation()
    try ExportFormat.archive(set, to: url)
  }

  private struct Canvas {
    let edge = IconProject.canvasEdge
    var bounds: CGRect { CGRect(x: 0, y: 0, width: edge, height: edge) }
    let foreground: CGImage
    let background: Ink?
    let adjustments: Adjustments

    init(_ project: IconProject, adjustments: Adjustments) throws {
      try Task.checkCancellation()
      try project.validated()
      guard project.template == .application, project.hasVisibleLayers else { throw PNGError.renderFailed }
      guard (-0.5...0.5).contains(adjustments.darkBrightness),
        (-0.5...0.5).contains(adjustments.tintedBrightness)
      else { throw EditorError.message(localized("Invalid layer settings.")) }
      self.adjustments = adjustments
      background = project.hasAppBackground ? project.background : nil
      // Keep all visible layer pixels, including any baked-in background. Only
      // the canvas fill is separate. Finder framing and Apple masks never enter this image.
      var layers = project
      layers.hasAppBackground = false
      let data = try layers.render(edge: edge, layeredPreview: true)
      guard let image = CGImageSourceCreateImageAtIndex(try Artwork.rasterSource(data), 0, nil)
      else { throw PNGError.renderFailed }
      foreground = image
    }

    func png(_ variant: Variant) throws -> Data {
      try Task.checkCancellation()
      switch variant {
      case .standard:
        return try Artwork.png(opaqueImage())
      case .dark:
        if adjustments.darkBrightness == 0 { return try Artwork.png(foreground) }
        let context = try Artwork.bitmap(edge, edge)
        context.draw(foreground, in: bounds)
        return try adjustedPNG(context, brightness: adjustments.darkBrightness)
      case .tinted:
        guard let gray = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2),
          let context = CGContext(data: nil, width: edge, height: edge, bitsPerComponent: 8,
            bytesPerRow: edge, space: gray, bitmapInfo: CGImageAlphaInfo.none.rawValue)
        else { throw PNGError.renderFailed }
        context.draw(try opaqueImage(), in: bounds)
        return try adjustedPNG(context, brightness: adjustments.tintedBrightness)
      }
    }

    private func opaqueImage() throws -> CGImage {
      // Check every pixel before dropping alpha. Even opaque edges can hide a translucent interior.
      if background == nil {
        let source = try Artwork.bitmap(edge, edge)
        source.draw(foreground, in: bounds)
        guard let bytes = source.data?.assumingMemoryBound(to: UInt8.self) else { throw PNGError.renderFailed }
        for y in 0..<edge {
          try Task.checkCancellation()
          let row = bytes.advanced(by: y * source.bytesPerRow)
          for x in 0..<edge where row[x * 4 + 3] != 255 {
            throw EditorError.message(localized("The iOS app icon has transparent pixels. Choose Color for the background or use opaque artwork that fills the canvas."))
          }
        }
      }
      guard let rgb = CGColorSpace(name: CGColorSpace.sRGB),
        let context = CGContext(data: nil, width: edge, height: edge, bitsPerComponent: 8,
          bytesPerRow: edge * 4, space: rgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
      else { throw PNGError.renderFailed }
      if let background {
        context.setFillColor(background.cg)
        context.fill(bounds)
      }
      context.draw(foreground, in: bounds)
      guard let image = context.makeImage() else { throw PNGError.renderFailed }
      return image
    }

    private func adjustedPNG(_ context: CGContext, brightness: Double) throws -> Data {
      // Source-atop mixes toward white or black without changing the destination alpha.
      if brightness != 0 {
        context.setBlendMode(.sourceAtop)
        context.setFillColor(CGColor(gray: brightness > 0 ? 1 : 0, alpha: abs(brightness)))
        context.fill(bounds)
      }
      guard let image = context.makeImage() else { throw PNGError.renderFailed }
      return try Artwork.png(image)
    }
  }
}
