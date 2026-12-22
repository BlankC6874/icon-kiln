import CoreGraphics
import CoreText
import Foundation

extension IconProject {
  static let compactDocumentMaxPoints = 32

  // The document is drawn on the same 1024-unit canvas as the other templates.
  // Choose the layout in points so a Retina slot keeps its intended proportions.
  func adaptiveDocument(in ctx: CGContext, pointSize: Int) throws -> CGRect {
    let compact = pointSize <= Self.compactDocumentMaxPoints
    // Align both edges of the badge to whole pixels at 16 and 32 pt, at either scale.
    let insetX, insetY, foldSize, side: CGFloat
    if pointSize <= 16 {
      (insetX, insetY, foldSize, side) = (160, 64, 320, 512)
    } else if compact {
      (insetX, insetY, foldSize, side) = (176, 80, 256, 576)
    } else {
      (insetX, insetY, foldSize, side) = (184, 73, 227, 416)
    }
    let paper = CGRect(x: 0, y: 0, width: 1024, height: 1024).insetBy(dx: insetX, dy: insetY)
    let radius: CGFloat = compact ? 48 : 32
    let crease = CGPoint(x: paper.maxX - foldSize, y: paper.maxY - foldSize)
    let upperLeft = CGPoint(x: paper.minX, y: paper.maxY)
    let upperRight = CGPoint(x: paper.maxX, y: paper.maxY)
    let lowerRight = CGPoint(x: paper.maxX, y: paper.minY)
    let top = CGPoint(x: crease.x, y: paper.maxY)
    let right = CGPoint(x: paper.maxX, y: crease.y)
    let page = CGMutablePath()
    let start = CGPoint(x: paper.minX, y: paper.midY)
    page.move(to: start)
    page.addArc(tangent1End: upperLeft, tangent2End: top, radius: radius)
    page.addArc(tangent1End: top, tangent2End: right, radius: radius * 1.5)
    page.addArc(tangent1End: right, tangent2End: lowerRight, radius: radius * 1.5)
    page.addArc(tangent1End: lowerRight, tangent2End: paper.origin, radius: radius)
    page.addArc(tangent1End: paper.origin, tangent2End: start, radius: radius)
    page.closeSubpath()

    let fold = CGMutablePath()
    fold.move(to: CGPoint(x: top.x - radius, y: top.y))
    fold.addArc(tangent1End: top, tangent2End: crease, radius: radius)
    fold.addArc(tangent1End: crease, tangent2End: right, radius: radius)
    fold.addArc(tangent1End: right, tangent2End: lowerRight, radius: radius)
    fold.addLine(to: upperRight)
    fold.closeSubpath()

    // CGContext shadows use device units, while the gradients use canvas units.
    let unit = ctx.ctm.a
    // Keep the clipping path active so both the fold and artwork stay on the paper.
    func shade(_ path: CGPath, from: CGPoint, to: CGPoint, light: UInt8, dark: UInt8,
               offset: CGSize, blur: CGFloat, opacity: CGFloat) throws {
      let colors = [Ink(light, light, light).cg, Ink(dark, dark, dark).cg] as CFArray
      guard let gradient = CGGradient(colorsSpace: ctx.colorSpace, colors: colors, locations: nil)
      else { throw PNGError.renderFailed }
      ctx.saveGState()
      ctx.setShadow(offset: CGSize(width: offset.width * unit, height: offset.height * unit),
                    blur: blur * unit, color: CGColor(gray: 0, alpha: opacity))
      ctx.setFillColor(CGColor(gray: 1, alpha: 1))
      ctx.addPath(path)
      ctx.fillPath()
      ctx.restoreGState()
      ctx.addPath(path)
      ctx.clip()
      ctx.drawLinearGradient(gradient, start: from, end: to, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }

    try shade(page, from: CGPoint(x: 512, y: 512), to: CGPoint(x: 760, y: 760), light: 239, dark: compact ? 219 : 228,
              offset: CGSize(width: 0, height: -8), blur: 30, opacity: 0.48)
    ctx.saveGState()
    let highlight = CGPoint(x: crease.x + foldSize / 4, y: crease.y + foldSize / 4)
    try shade(fold, from: highlight, to: CGPoint(x: crease.x + foldSize / 2, y: crease.y + foldSize / 2),
              light: 249, dark: compact ? 233 : 225, offset: CGSize(width: -6, height: -8),
              blur: compact ? 72 : 34, opacity: compact ? 0.27 : 0.18)
    ctx.restoreGState()

    if compact {
      // Cut the folded corner out of the editable area for every layer, including text.
      ctx.addRect(paper)
      ctx.addPath(fold)
      ctx.clip(using: .evenOdd)
    } else if !documentExtension.isEmpty {
      drawExtension(in: ctx)
    }

    return CGRect(x: paper.midX - side / 2, y: paper.midY - side / 2, width: side, height: side)
  }

  private func drawExtension(in ctx: CGContext) {
    let font = CTFontCreateUIFontForLanguage(.system, 116, nil)
      ?? CTFontCreateWithName("HelveticaNeue-Light" as CFString, 114, nil)
    let label = NSAttributedString(string: documentExtension, attributes: [
      .init(kCTFontAttributeName as String): font,
      .init(kCTForegroundColorAttributeName as String): Ink(177, 177, 177).cg,
    ])
    let line = CTLineCreateWithAttributedString(label)
    let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    guard !bounds.isEmpty else { return }
    let scale = min(1, 512 / bounds.width, 86 / bounds.height)
    ctx.saveGState()
    ctx.translateBy(x: 512, y: 179)
    ctx.scaleBy(x: scale, y: scale)
    ctx.textPosition = CGPoint(x: -bounds.midX, y: -bounds.midY)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
  }
}
