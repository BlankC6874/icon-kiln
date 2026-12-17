import Accelerate
import Foundation
import ImageIO

public enum ClassicExport: String, Sendable {
  case png = "PNG"
  case icns = "ICNS"
  case iconset = "iconset ZIP"

  // The two small 1× slots use planar RGB and a separate 8-bit mask.
  private static let slots = [
    (16, "is32", "ic11"), (32, "il32", "ic12"), (128, "ic07", "ic13"),
    (256, "ic08", "ic14"), (512, "ic09", "ic10"),
  ]

  // Return the exact PNG written to disk or embedded in the largest slot.
  @discardableResult
  public func write(project: IconProject, preview: Data? = nil, to url: URL) throws -> Data? {
    guard project.layers.isEmpty || project.hasVisibleLayers else { throw PNGError.renderFailed }
    return try write(size: project.size, to: url) { edge in
      // The editor's PNG preview is already the exact single-image output.
      // Each multi-size member is drawn from the composition at its own edge.
      if self == .png, let preview { return preview }
      return try project.render(edge: edge)
    }
  }

  func write(applePreview: AppleIconPreview, size: Int, to url: URL) throws -> Data? {
    try write(size: size, to: url, render: applePreview.png(at:))
  }

  private func write(size: Int, to url: URL, render: (Int) throws -> Data) throws -> Data? {
    if self == .png {
      let png = try render(size)
      try png.write(to: url, options: .atomic)
      return png
    }
    var images: [Int: Data] = [:]
    var members: [(file: String, tag: String, png: Data)] = []
    for (base, standard, retina) in Self.slots {
      for (scale, tag) in [(1, standard), (2, retina)] {
        let edge = base * scale
        try Task.checkCancellation()
        let png = try images[edge] ?? render(edge)
        images[edge] = png
        let suffix = scale == 2 ? "@2x" : ""
        members.append(("icon_\(base)x\(base)\(suffix).png", tag, png))
      }
    }
    if self == .icns {
      var payload = Data()
      for member in members {
        switch member.tag {
        case "is32", "il32":
          let planes = try Self.smallIconPlanes(member.png)
          payload.append(Self.chunk(member.tag, data: planes.rgb))
          payload.append(Self.chunk(member.tag == "is32" ? "s8mk" : "l8mk", data: planes.alpha))
        default:
          payload.append(Self.chunk(member.tag, data: member.png))
        }
      }
      try Self.chunk("icns", data: payload).write(to: url, options: .atomic)
      return images[IconProject.canvasEdge]
    }
    let manager = FileManager.default
    let scratch = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let set = scratch.appendingPathComponent("Icon.iconset")
    try manager.createDirectory(at: set, withIntermediateDirectories: true)
    defer { try? manager.removeItem(at: scratch) }
    for member in members { try member.png.write(to: set.appendingPathComponent(member.file)) }
    try ExportFormat.archive(set, to: url)
    return images[IconProject.canvasEdge]
  }

  private static func smallIconPlanes(_ png: Data) throws -> (rgb: Data, alpha: Data) {
    guard let source = CGImageSourceCreateWithData(png as CFData, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil),
      let space = CGColorSpace(name: CGColorSpace.sRGB),
      var format = vImage_CGImageFormat(
        bitsPerComponent: 8, bitsPerPixel: 32, colorSpace: space,
        bitmapInfo: CGBitmapInfo(
          rawValue: CGImageAlphaInfo.last.rawValue | CGBitmapInfo.byteOrder32Big.rawValue))
    else { throw PNGError.renderFailed }
    var buffer = vImage_Buffer()
    guard
      vImageBuffer_InitWithCGImage(&buffer, &format, nil, image, vImage_Flags(kvImageNoFlags))
        == kvImageNoError
    else { throw PNGError.renderFailed }
    defer { free(buffer.data) }
    var planes = [Data](repeating: Data(), count: 4)
    for y in 0..<image.height {
      let row = buffer.data.advanced(by: y * buffer.rowBytes).assumingMemoryBound(to: UInt8.self)
      for x in 0..<image.width {
        for channel in 0..<4 { planes[channel].append(row[4 * x + channel]) }
      }
    }
    // ICNS literal runs contain one to 128 samples with a length-minus-one prefix.
    var rgb = Data()
    for plane in planes.prefix(3) {
      for start in stride(from: 0, to: plane.count, by: 128) {
        let end = min(start + 128, plane.count)
        rgb.append(UInt8(end - start - 1))
        rgb.append(plane[start..<end])
      }
    }
    return (rgb, planes[3])
  }

  private static func chunk(_ tag: String, data: Data) -> Data {
    var result = Data(tag.utf8)
    var length = UInt32(data.count + 8).bigEndian
    withUnsafeBytes(of: &length) { result.append(contentsOf: $0) }
    result.append(data)
    return result
  }
}
