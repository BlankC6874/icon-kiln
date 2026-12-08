import Accelerate
import Foundation
import ImageIO

public enum ClassicExport: String, CaseIterable, Sendable {
  case png = "PNG"
  case icns = "ICNS"
  case iconset = "iconset ZIP"

  public var suffix: String {
    switch self {
    case .png: return "png"
    case .icns: return "icns"
    case .iconset: return "zip"
    }
  }

  // The two small 1× slots use planar RGB and a separate 8-bit mask.
  private static let slots = [
    (16, "is32", "ic11"), (32, "il32", "ic12"), (128, "ic07", "ic13"),
    (256, "ic08", "ic14"), (512, "ic09", "ic10"),
  ]

  public func write(project: IconProject, preview: Data, to url: URL) throws {
    if self == .png {
      try preview.write(to: url, options: .atomic)
      return
    }
    var images = [project.size: preview]
    var members: [(file: String, tag: String, png: Data)] = []
    for (base, standard, retina) in Self.slots {
      for (scale, tag) in [(1, standard), (2, retina)] {
        let edge = base * scale
        let png = try images[edge] ?? project.render(edge: edge)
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
      return
    }
    let manager = FileManager.default
    let scratch = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let set = scratch.appendingPathComponent("Icon.iconset")
    try manager.createDirectory(at: set, withIntermediateDirectories: true)
    defer { try? manager.removeItem(at: scratch) }
    for member in members { try member.png.write(to: set.appendingPathComponent(member.file)) }
    let zip = scratch.appendingPathComponent("icon.zip")
    let task = Process()
    task.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
    task.arguments = ["-c", "-k", "--norsrc", "--keepParent", set.path, zip.path]
    try task.run()
    task.waitUntilExit()
    guard task.terminationStatus == 0 else { throw EditorError.message("无法打包 iconset ZIP。") }
    try Data(contentsOf: zip).write(to: url, options: .atomic)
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
