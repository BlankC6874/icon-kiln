import AppKit
import CoreGraphics
import CoreText
import Darwin
import Foundation
import ImageIO
import UniformTypeIdentifiers

enum Artwork {
  static func image(_ data: Data, maximum: Int) throws -> CGImage {
    try decodedImage(data, maximum: maximum).pixels
  }

  private static let svgMeasurementEdge = 2048

  static func trimCanvas(_ data: Data, size: CGSize) -> CGRect {
    if data.starts(with: [0x89, 0x50]) { return CGRect(origin: .zero, size: size) }
    let scale = CGFloat(svgMeasurementEdge) / max(size.width, size.height)
    return CGRect(x: 0, y: 0, width: max(1, (size.width * scale).rounded()),
                  height: max(1, (size.height * scale).rounded()))
  }

  // Measure once, before any size-dependent downsampling. A single nonzero
  // alpha pixel counts, including a translucent edge or an isolated dot.
  static func contentBounds(_ data: Data) throws -> CGRect? {
    let edge: Int
    if data.starts(with: [0x89, 0x50]) {
      let size = try rasterInfo(data).size
      edge = Int(max(size.width, size.height))
    } else {
      edge = svgMeasurementEdge
    }
    let image = try image(data, maximum: edge)
    let width = image.width, height = image.height
    let ctx = try bitmap(width, height)
    let full = CGRect(x: 0, y: 0, width: width, height: height)
    ctx.draw(image, in: full)
    guard let pixels = ctx.data?.assumingMemoryBound(to: UInt8.self) else { throw PNGError.renderFailed }
    var left = width, top = height, right = -1, bottom = -1
    for y in 0..<height {
      if y.isMultiple(of: 128) { try Task.checkCancellation() }
      let row = pixels.advanced(by: y * ctx.bytesPerRow)
      var first = 0
      while first < width && row[first * 4 + 3] == 0 { first += 1 }
      if first == width { continue }
      var last = width - 1
      while last > first && row[last * 4 + 3] == 0 { last -= 1 }
      left = min(left, first)
      right = max(right, last)
      top = min(top, y)
      bottom = y
    }
    guard right >= left else { return nil }
    let result = CGRect(x: left, y: top, width: right - left + 1, height: bottom - top + 1)
    return result == full ? nil : result
  }

  static func decodedImage(_ data: Data, maximum: Int, trim: CGRect? = nil) throws -> (pixels: CGImage, size: CGSize) {
    guard data.count <= PNGIcon.maxBytes else { throw PNGError.sizeLimit }
    let raster = data.starts(with: [0x89, 0x50, 0x4e, 0x47]) || data.starts(with: [0xff, 0xd8])
    if !raster {
      let prefix = data.starts(with: [0xef, 0xbb, 0xbf]) ? data.dropFirst(3) : data[...]
      guard prefix.first(where: { ![9, 10, 13, 32].contains($0) }) == 60 else {
        throw PNGError.invalidFile
      }
      let clean = try StaticSVG.sanitized(data)
      guard let vector = NSImage(data: clean), vector.size.width > 0, vector.size.height > 0
      else { throw PNGError.invalidFile }
      var source = CGRect(origin: .zero, size: vector.size)
      if let trim {
        // Render the measured portion from the vector at the requested resolution.
        // CGImage bounds start at the top, NSImage source coordinates at the bottom.
        let canvas = trimCanvas(data, size: vector.size)
        guard canvas.contains(trim) else { throw PNGError.renderFailed }
        let w = canvas.width, h = canvas.height
        source = CGRect(x: trim.minX * vector.size.width / w, y: (h - trim.maxY) * vector.size.height / h,
                        width: trim.width * vector.size.width / w, height: trim.height * vector.size.height / h)
      }
      let factor = CGFloat(maximum) / max(source.width, source.height)
      let width = max(1, Int((source.width * factor).rounded()))
      let height = max(1, Int((source.height * factor).rounded()))
      let ctx = try bitmap(width, height)
      NSGraphicsContext.saveGraphicsState()
      defer { NSGraphicsContext.restoreGraphicsState() }
      NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
      vector.draw(in: CGRect(x: 0, y: 0, width: width, height: height), from: source, operation: .sourceOver, fraction: 1)
      guard let image = ctx.makeImage() else { throw PNGError.renderFailed }
      return (image, source.size)
    }
    let (source, size) = try rasterInfo(data)
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: trim == nil ? maximum : Int(max(size.width, size.height)), kCGImageSourceShouldCacheImmediately: true,
    ]
    guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
      CGImageSourceGetStatusAtIndex(source, 0) == .statusComplete
    else { throw PNGError.invalidFile }
    if let trim {
      guard CGRect(origin: .zero, size: size).contains(trim),
        let cropped = image.cropping(to: trim) else { throw PNGError.renderFailed }
      return (cropped, trim.size)
    }
    return (image, size)
  }

  struct ApplicationIcon {
    let png: Data
    let bounds: CGRect?
    let bundle: Bundle
    let wasCustom: Bool?
  }

  static func applicationIcon(at url: URL, fitToFrame: Bool) throws -> ApplicationIcon {
    let values = try url.resourceValues(forKeys: [.isDirectoryKey, .isApplicationKey])
    guard url.isFileURL, values.isDirectory == true, values.isApplication == true,
      let bundle = Bundle(url: url), bundle.executableURL != nil
    else { throw EditorError.message(localized("Choose a valid Mac application (.app).")) }

    let bounds = CGRect(x: 0, y: 0, width: 1024, height: 1024)
    let ctx = try bitmap(1024, 1024)
    var sourceBounds: CGRect?
    let custom = hasCustomIcon(at: bundle.bundleURL)
    if custom == false, let source = originalApplicationIcon(in: bundle) {
      let image = source.image
      let scale = bounds.width / CGFloat(max(image.width, image.height))
      let width = CGFloat(image.width) * scale, height = CGFloat(image.height) * scale
      ctx.draw(image, in: CGRect(x: (bounds.width - width) / 2, y: (bounds.height - height) / 2,
                                 width: width, height: height))
      // A catalog can hold either a traditional cutout or a system-rendered app
      // icon. Use the original cutout before Finder adds its own backplate.
      let face = iconFace(in: ctx, catalog: source.catalog)
      if !source.catalog || face.isCutout { sourceBounds = face.bounds }
    }
    if sourceBounds == nil {
      ctx.clear(bounds)
      let icon = NSWorkspace.shared.icon(forFile: url.path)
      NSGraphicsContext.saveGraphicsState()
      defer { NSGraphicsContext.restoreGraphicsState() }
      NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
      icon.draw(in: bounds, from: .zero, operation: .sourceOver, fraction: 1)
    }
    guard let result = ctx.makeImage() else { throw PNGError.renderFailed }
    let fitted = fitToFrame ? (sourceBounds ?? iconFace(in: ctx).bounds) : nil
    return ApplicationIcon(png: try png(result), bounds: fitted, bundle: bundle, wasCustom: custom)
  }

  // Finder includes a faint, asymmetric shadow outside the icon face.
  // Measure the snapshot once, relative to its strongest alpha so translucent
  // artwork can also be fitted. CGImage cropping uses the same top-down rows.
  private static func iconFace(in context: CGContext, catalog: Bool = false) -> (bounds: CGRect, isCutout: Bool) {
    let width = context.width, height = context.height
    let full = CGRect(x: 0, y: 0, width: width, height: height)
    guard let pixels = context.data?.assumingMemoryBound(to: UInt8.self) else { return (full, false) }
    var peak: UInt8 = 0
    for i in stride(from: 3, to: height * context.bytesPerRow, by: 4) {
      peak = max(peak, pixels[i])
      if peak == 255 { break }
    }
    guard peak > 0 else { return (full, false) }
    // Named cutouts can include a stronger baked-in drop shadow. Keep the
    // existing quarter-peak crop for Finder snapshots and standalone icons.
    let divisor = catalog ? 3 : 4
    let threshold = UInt8((Int(peak) + divisor - 1) / divisor)
    var visible = 0
    var hasGap = false
    var left = width, right = 0, top = height, bottom = 0
    for y in 0..<height {
      let row = pixels.advanced(by: y * context.bytesPerRow)
      var lastVisible: Int?
      for x in 0..<width where row[4 * x + 3] >= threshold {
        // A solid rounded square has one continuous span on each row.
        // Even a small hole can otherwise be filled by Finder's backplate.
        if let lastVisible, x > lastVisible + 1 { hasGap = true }
        lastVisible = x
        visible += 1
        left = min(left, x)
        right = max(right, x)
        top = min(top, y)
        bottom = y
      }
    }
    guard right > left, bottom > top else { return (full, false) }
    let bounds = CGRect(x: left, y: top, width: right - left + 1, height: bottom - top + 1)
    // System faces are opaque, nearly square and cover 94–96% of their
    // tight square. Preserve transparent and narrow catalog artwork too.
    let side = max(bounds.width, bounds.height)
    let cutout = peak < 255 || hasGap || min(bounds.width, bounds.height) < 0.95 * side
      || CGFloat(visible) < 0.93 * side * side
    return (bounds, cutout)
  }

  static func hasCustomIcon(at url: URL) -> Bool? {
    // NSURLCustomIconKey is unimplemented. The Finder flags live at bytes 8–9,
    // in big-endian order, with kHasCustomIcon at 0x0400.
    var finderInfo = [UInt8](repeating: 0, count: 32)
    let length = getxattr(url.path, XATTR_FINDERINFO_NAME, &finderInfo, 32, 0, 0)
    if length < 0 {
      return errno == ENOATTR || errno == ENOTSUP ? false : nil
    }
    guard length == finderInfo.count else { return nil }
    return finderInfo[8] & 0x04 != 0
  }

  private static func originalApplicationIcon(in bundle: Bundle) -> (image: CGImage, catalog: Bool)? {
    let root = bundle.bundleURL.resolvingSymlinksInPath()
    if let asset = bundle.object(forInfoDictionaryKey: "CFBundleIconName") as? String,
      !asset.isEmpty, let catalog = bundle.url(forResource: "Assets", withExtension: "car") {
      // Read the named rendition, never an unrelated or obsolete fallback ICNS.
      guard asset == (asset as NSString).lastPathComponent, asset != ".", asset != "..",
        catalog.resolvingSymlinksInPath().path.hasPrefix(root.path + "/"),
        (try? catalog.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true,
        let icon = bundle.image(forResource: asset),
        let rep = icon.representations.filter({
          $0.pixelsHigh > 0 && $0.pixelsWide > 0 && $0.pixelsWide <= 16_000_000 / $0.pixelsHigh
        }).max(by: { $0.pixelsWide < $1.pixelsWide }),
        let image = rep.cgImage(forProposedRect: nil, context: nil, hints: nil),
        image.height > 0, image.width <= 16_000_000 / image.height
      else { return nil }
      return (image, true)
    }
    guard let name = bundle.object(forInfoDictionaryKey: "CFBundleIconFile") as? String,
      !name.isEmpty, name == (name as NSString).lastPathComponent,
      let resources = bundle.resourceURL
    else { return nil }
    let filename = (name as NSString).pathExtension.isEmpty ? name + ".icns" : name
    let file = resources.appendingPathComponent(filename).resolvingSymlinksInPath()
    guard file.path.hasPrefix(root.path + "/"),
      let bytes = try? boundedRead(file, limit: PNGIcon.maxBytes),
      bytes.starts(with: Data("icns".utf8)) || bytes.starts(with: [0x89, 0x50, 0x4e, 0x47]),
      let source = CGImageSourceCreateWithData(bytes as CFData, nil),
      CGImageSourceGetStatus(source) == .statusComplete
    else { return nil }

    // ICNS can contain several point sizes and Retina representations.
    // Compare pixel dimensions instead of relying on their order in the file.
    var bestIndex: Int?
    var bestWidth = 0
    for index in 0..<CGImageSourceGetCount(source) {
      guard let props = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any],
        let width = props[kCGImagePropertyPixelWidth] as? Int,
        let height = props[kCGImagePropertyPixelHeight] as? Int,
        width > bestWidth, height > 0, width <= 16_000_000 / height
      else { continue }
      bestIndex = index
      bestWidth = width
    }
    guard let bestIndex, let image = CGImageSourceCreateImageAtIndex(source, bestIndex, nil)
    else { return nil }
    return (image, false)
  }

  static func png(_ image: CGImage) throws -> Data {
    let bytes = NSMutableData()
    guard
      let dest = CGImageDestinationCreateWithData(bytes, UTType.png.identifier as CFString, 1, nil)
    else { throw PNGError.renderFailed }
    CGImageDestinationAddImage(dest, image, nil)
    guard CGImageDestinationFinalize(dest) else { throw PNGError.renderFailed }
    return bytes as Data
  }

  static func rasterSource(_ data: Data) throws -> CGImageSource {
    try rasterInfo(data).source
  }

  // TIFF is a clipboard transport only. Store an orientation-correct PNG so
  // project readers and transparency trimming see the same supported formats.
  static func clipboardPNG(fromTIFF data: Data) throws -> Data {
    guard data.count <= PNGIcon.maxBytes else { throw PNGError.sizeLimit }
    let (source, size) = try rasterInfo(data, types: [.tiff])
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: Int(max(size.width, size.height)),
      kCGImageSourceShouldCacheImmediately: true,
    ]
    guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
      CGImageSourceGetStatusAtIndex(source, 0) == .statusComplete
    else { throw PNGError.invalidFile }
    return try png(image)
  }

  private static func rasterInfo(_ data: Data, types: [UTType] = [.png, .jpeg]) throws
    -> (source: CGImageSource, size: CGSize)
  {
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
      CGImageSourceGetCount(source) > 0, CGImageSourceGetStatus(source) == .statusComplete
    else {
      throw PNGError.invalidFile
    }
    guard let type = CGImageSourceGetType(source) as String?,
      types.contains(where: { $0.identifier == type }),
      let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
      let w = props[kCGImagePropertyPixelWidth] as? Int, w > 0,
      let h = props[kCGImagePropertyPixelHeight] as? Int, h > 0
    else { throw PNGError.invalidFile }
    guard w <= 16_000_000 / h else { throw PNGError.pixelLimit }
    let orientation = props[kCGImagePropertyOrientation] as? Int ?? 1
    let size = (5...8).contains(orientation) ? CGSize(width: h, height: w) : CGSize(width: w, height: h)
    return (source, size)
  }

  static func bitmap(_ width: Int, _ height: Int, colorSpace: CGColorSpace? = nil) throws -> CGContext {
    guard let space = colorSpace ?? CGColorSpace(name: CGColorSpace.sRGB),
      let ctx = CGContext(
        data: nil, width: width, height: height, bitsPerComponent: 8,
        bytesPerRow: width * 4, space: space,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
          | CGBitmapInfo.byteOrder32Big.rawValue)
    else { throw PNGError.renderFailed }
    ctx.interpolationQuality = .high
    return ctx
  }

  // nil means no color was sampled. Composer can then keep the original vector.
  static func clearingCornerColor(_ image: CGImage) throws -> CGImage? {
    let ctx = try bitmap(image.width, image.height)
    ctx.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    guard let pixels = ctx.data?.assumingMemoryBound(to: UInt8.self) else { throw PNGError.renderFailed }
    guard pixels[3] == 255 else { return nil }
    let sample = (pixels[0], pixels[1], pixels[2])
    for i in stride(from: 0, to: image.width * image.height * 4, by: 4) where pixels[i + 3] == 255 {
      if pixels[i] == sample.0, pixels[i + 1] == sample.1, pixels[i + 2] == sample.2 {
        for channel in 0..<4 { pixels[i + channel] = 0 }
      }
    }
    guard let result = ctx.makeImage() else { throw PNGError.renderFailed }
    return result
  }
}

extension IconProject {
  // All formats use this canvas. Coordinates are normalized; positive y in the editor is down.
  public func render(
    edge: Int, pointSize: Int? = nil, layeredPreview: Bool = false,
    cropAvailability: ((UUID, Bool) -> Void)? = nil,
    layerFrame: ((CGRect) -> Void)? = nil
  ) throws -> Data {
    guard (1...1024).contains(edge) else { throw PNGError.invalidSize }
    let ctx = try Artwork.bitmap(edge, edge)
    let unit = CGFloat(edge) / 1024
    ctx.scaleBy(x: unit, y: unit)
    let frame: CGRect
    if layeredPreview {
      frame = CGRect(x: 0, y: 0, width: 1024, height: 1024)
      if hasAppBackground {
        ctx.setFillColor(background.cg)
        ctx.fill(frame)
      }
    } else {
      frame = try drawTemplate(in: ctx, pointSize: pointSize ?? edge)
    }
    let area = frame.insetBy(dx: frame.width * padding, dy: frame.height * padding)
    layerFrame?(area)
    for layer in layers where layer.isVisible {
      try Task.checkCancellation()
      ctx.saveGState()
      ctx.clip(to: area)
      ctx.setAlpha(layer.opacity)
      let tint = layeredPreview ? layer.composerTint : nil
      if tint != nil { ctx.beginTransparencyLayer(auxiliaryInfo: nil) }
      let center = CGPoint(x: area.midX + layer.x * 1024, y: area.midY - layer.y * 1024)
      switch layer.content {
      case .image(let data):
        let pixels: CGImage
        let size: CGSize
        if layeredPreview, let bounds = layer.appIconBounds {
          let source = try Artwork.image(data, maximum: Self.canvasEdge)
          guard let fitted = source.cropping(to: bounds) else { throw PNGError.renderFailed }
          pixels = fitted
          size = bounds.size
        } else {
          (pixels, size) = try Artwork.decodedImage(
            data, maximum: min(4096, max(edge, Int(Double(edge) * layer.scale))), trim: layer.trimmedBounds)
        }
        // Trimming a transparent corner must not sample a different, opaque color.
        let keepsCorner = layer.trimmedBounds.map { $0.origin == .zero } ?? true
        let image = layer.removeBackground && keepsCorner ? try Artwork.clearingCornerColor(pixels) ?? pixels : pixels
        let sx = area.width / size.width
        let sy = area.height / size.height
        let cover = !layeredPreview && (template == .documentCover || template == .finderCover)
        // Uniform padding and zoom preserve the frame's aspect ratio.
        cropAvailability?(layer.id, !cover && frame.width * size.height != frame.height * size.width)
        let ratio = (layer.fillFrame || cover ? max(sx, sy) : min(sx, sy)) * layer.scale
        let w = size.width * ratio
        let h = size.height * ratio
        ctx.draw(image, in: CGRect(x: center.x - w / 2, y: center.y - h / 2, width: w, height: h))
      case .text(let text):
        let font = CTFontCreateWithName("HelveticaNeue-Bold" as CFString, 220, nil)
        let string = NSAttributedString(
          string: text,
          attributes: [
            .init(kCTFontAttributeName as String): font,
            .init(kCTForegroundColorAttributeName as String): layer.ink.cg,
          ])
        let line = CTLineCreateWithAttributedString(string)
        let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        let scale = min(1, area.width / max(1, bounds.width)) * layer.scale
        ctx.saveGState()
        ctx.translateBy(x: center.x, y: center.y)
        ctx.scaleBy(x: scale, y: scale)
        ctx.textPosition = CGPoint(x: -bounds.midX, y: -bounds.midY)
        CTLineDraw(line, ctx)
        ctx.restoreGState()
      }
      if let tint {
        ctx.setBlendMode(.sourceIn)
        ctx.setFillColor(tint.cg)
        ctx.fill(ctx.boundingBoxOfClipPath)
        ctx.endTransparencyLayer()
      }
      ctx.restoreGState()
    }
    guard let image = ctx.makeImage() else { throw PNGError.renderFailed }
    return try Artwork.png(image)
  }

  private func drawTemplate(in ctx: CGContext, pointSize: Int) throws -> CGRect {
    let canvas = CGRect(x: 0, y: 0, width: 1024, height: 1024)
    ctx.setFillColor(background.cg)
    func rounded(_ rect: CGRect, _ radius: CGFloat) {
      ctx.addPath(
        CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
      ctx.fillPath()
    }
    func polygon(_ points: [CGPoint]) {
      ctx.beginPath()
      ctx.addLines(between: points)
      ctx.closePath()
      ctx.fillPath()
    }
    switch template {
    case .application:
      throw PNGError.renderFailed // App icon exports use the Apple-rendered image.
    case .original:
      if !transparent { ctx.fill(canvas) }
      return canvas
    case .tile:
      let tile = canvas.insetBy(dx: 54, dy: 54)
      rounded(tile, 188)
      return tile.insetBy(dx: 100, dy: 100)
    case .folder:
      rounded(CGRect(x: 58, y: 160, width: 908, height: 632), 62)
      rounded(CGRect(x: 58, y: 676, width: 372, height: 180), 55)
      ctx.setFillColor(CGColor(gray: 1, alpha: 0.23))
      rounded(CGRect(x: 58, y: 160, width: 908, height: 540), 62)
      return CGRect(x: 144, y: 214, width: 736, height: 430)
    case .finderBadge, .finderTinted, .finderCover, .systemDocument, .systemDisk, .systemRemovable, .systemDiskImage:
      return try systemArtwork(in: ctx)
    case .drive, .usb, .sdCard:
      return storageDevice(in: ctx)
    case .photoStack:
      return photoStack(in: ctx)
    case .adaptiveDocument:
      return try adaptiveDocument(in: ctx, pointSize: pointSize)
    case .document, .documentCover:
      polygon([
        .init(x: 176, y: 56), .init(x: 848, y: 56), .init(x: 848, y: 738),
        .init(x: 624, y: 968), .init(x: 176, y: 968),
      ])
      ctx.setFillColor(CGColor(gray: 1, alpha: 0.5))
      polygon([.init(x: 624, y: 968), .init(x: 624, y: 738), .init(x: 848, y: 738)])
      if template == .documentCover {
        ctx.addLines(between: [
          .init(x: 176, y: 56), .init(x: 848, y: 56),
          .init(x: 848, y: 738), .init(x: 624, y: 738), .init(x: 624, y: 968),
          .init(x: 176, y: 968),
        ])
        ctx.closePath()
        ctx.clip()
        return CGRect(x: 176, y: 56, width: 672, height: 912)
      }
      return CGRect(x: 240, y: 156, width: 544, height: 548)
    }
  }
}
