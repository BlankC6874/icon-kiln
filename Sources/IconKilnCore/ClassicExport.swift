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

  private struct Member {
    let points: Int
    let scale: Int
    let tag: String
    let png: Data

    var file: String {
      let suffix = scale == 2 ? "@2x" : ""
      return "icon_\(points)x\(points)\(suffix).png"
    }
  }

  // Use the same ten drawings for the size gallery, ICNS and iconset ZIP.
  public static func renderRepresentations(project: IconProject, applePreview: AppleIconPreview? = nil)
    throws -> [(points: Int, scale: Int, png: Data)]
  {
    try members(project: project, applePreview: applePreview).map { ($0.points, $0.scale, $0.png) }
  }

  private static func members(project: IconProject, applePreview: AppleIconPreview?) throws -> [Member] {
    var images: [Int: Data] = [:]
    var members: [Member] = []
    for (points, standard, retina) in slots {
      for (scale, tag) in [(1, standard), (2, retina)] {
        try Task.checkCancellation()
        let edge = points * scale
        let png: Data
        if project.template == .adaptiveDocument && points <= IconProject.compactDocumentMaxPoints {
          // 16 pt @2x and 32 pt @1x share a pixel count but have different layouts.
          png = try project.render(edge: edge, pointSize: points)
        } else if let cached = images[edge] {
          png = cached
        } else {
          png = try render(project, applePreview: applePreview, edge: edge, pointSize: points)
          images[edge] = png
        }
        members.append(Member(points: points, scale: scale, tag: tag, png: png))
      }
    }
    return members
  }

  private static func render(
    _ project: IconProject, applePreview: AppleIconPreview?, edge: Int, pointSize: Int? = nil,
    preview: Data? = nil
  ) throws -> Data {
    if project.template == .application {
      guard project.hasVisibleLayers, let applePreview, !applePreview.isIOS else { throw PNGError.renderFailed }
      return try applePreview.png(at: edge)
    }
    return try preview ?? project.render(edge: edge, pointSize: pointSize)
  }

  // Return the exact PNG written to disk or embedded in the largest slot.
  @discardableResult
  public func write(
    project: IconProject, preview: Data? = nil, applePreview: AppleIconPreview? = nil, to url: URL
  ) throws -> Data? {
    guard project.layers.isEmpty || project.hasVisibleLayers else { throw PNGError.renderFailed }
    if self == .png {
      // A standalone PNG uses the editor preview at its chosen pixel size.
      let png = try Self.render(project, applePreview: applePreview, edge: project.size, preview: preview)
      try png.write(to: url, options: .atomic)
      return png
    }
    let members = try Self.members(project: project, applePreview: applePreview)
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
      return members.last?.png
    }
    let manager = FileManager.default
    let scratch = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let set = scratch.appendingPathComponent("Icon.iconset")
    try manager.createDirectory(at: set, withIntermediateDirectories: true)
    defer { try? manager.removeItem(at: scratch) }
    for member in members { try member.png.write(to: set.appendingPathComponent(member.file)) }
    try ExportFormat.archive(set, to: url)
    return members.last?.png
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
