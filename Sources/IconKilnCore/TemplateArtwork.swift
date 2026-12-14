import AppKit
import UniformTypeIdentifiers

extension IconProject {
  func systemArtwork(in ctx: CGContext) throws -> CGRect {
    guard let icon = template.systemIcon, let image = icon.image else {
      throw PNGError.renderFailed
    }
    let bounds = CGRect(x: 0, y: 0, width: 1024, height: 1024)
    ctx.draw(image, in: bounds)
    switch icon {
    case .document: return CGRect(x: 292, y: 232, width: 440, height: 480)
    // Place artwork on the small drive printed on the disk-image document.
    case .diskImage: return CGRect(x: 352, y: 384, width: 320, height: 320)
    case .disk, .removable:
      // The face spans rows 73–843 above the thick bottom edge. Move the
      // clipping frame with the artwork so cropping and layer offsets agree.
      let originY: CGFloat = centersOnDriveFace == true ? 379 : 332
      return CGRect(x: 325, y: originY, width: 374, height: 374)
    case .folder: break
    case .application: throw PNGError.renderFailed
    }
    if template == .finderTinted {
      ctx.saveGState()
      // Tint an opaque backing so the color blend cannot build up alpha in
      // the shadow. Apply the original folder's transparency exactly once.
      ctx.setBlendMode(.destinationOver)
      ctx.setFillColor(CGColor(gray: 0, alpha: 1))
      ctx.fill(bounds)
      ctx.setBlendMode(.color)
      ctx.setFillColor(background.cg)
      ctx.fill(bounds)
      ctx.setBlendMode(.destinationIn)
      ctx.draw(image, in: bounds)
      ctx.restoreGState()
    }
    let cover = template == .finderCover
    let frame =
      cover
      ? CGRect(x: 140, y: 238, width: 744, height: 420)
      : CGRect(x: 346, y: 290, width: 332, height: 332)
    if cover {
      ctx.addPath(CGPath(roundedRect: frame, cornerWidth: 34, cornerHeight: 34, transform: nil))
      ctx.clip()
    }
    return frame
  }

  func storageDevice(in ctx: CGContext) -> CGRect {
    func body(_ rect: CGRect, radius: CGFloat, color: CGColor) {
      ctx.addPath(
        CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
      ctx.setFillColor(color)
      ctx.fillPath()
    }
    let metal = Ink(177, 184, 194).cg
    let dark = Ink(46, 50, 58).cg
    switch template {
    case .drive:
      body(CGRect(x: 164, y: 176, width: 696, height: 668), radius: 74, color: dark)
      body(CGRect(x: 164, y: 234, width: 696, height: 624), radius: 74, color: metal)
      body(CGRect(x: 728, y: 198, width: 46, height: 12), radius: 6, color: Ink(112, 224, 172).cg)
      return CGRect(x: 230, y: 290, width: 564, height: 488)
    case .usb:
      body(CGRect(x: 362, y: 650, width: 300, height: 250), radius: 18, color: metal)
      for x in [408, 550] {
        body(CGRect(x: x, y: 780, width: 66, height: 54), radius: 5, color: dark)
      }
      body(CGRect(x: 266, y: 118, width: 492, height: 562), radius: 78, color: background.cg)
      return CGRect(x: 308, y: 176, width: 408, height: 446)
    default:  // SD card with a chamfered corner and exposed contacts.
      ctx.addLines(between: [
        .init(x: 206, y: 94), .init(x: 818, y: 94), .init(x: 818, y: 928),
        .init(x: 370, y: 928), .init(x: 206, y: 764),
      ])
      ctx.closePath()
      ctx.setFillColor(dark)
      ctx.fillPath()
      for x in stride(from: 390, through: 730, by: 66) {
        body(CGRect(x: x, y: 814, width: 40, height: 88), radius: 5, color: Ink(212, 175, 94).cg)
      }
      let label = CGRect(x: 240, y: 136, width: 544, height: 566)
      body(label, radius: 24, color: background.cg)
      return label.insetBy(dx: 18, dy: 18)
    }
  }

  func photoStack(in ctx: CGContext) -> CGRect {
    let frame = CGRect(x: 136, y: 186, width: 752, height: 650)
    for (angle, gray) in [(-0.13, 0.60), (0.085, 0.80), (0.0, 0.97)] {
      ctx.saveGState()
      ctx.translateBy(x: 512, y: 512)
      ctx.rotate(by: angle)
      ctx.translateBy(x: -512, y: -512)
      ctx.setFillColor(CGColor(gray: gray, alpha: 1))
      ctx.fill(frame)
      ctx.restoreGState()
    }
    return CGRect(
      x: frame.minX + 28, y: frame.minY + 76, width: frame.width - 56, height: frame.height - 104)
  }
}
