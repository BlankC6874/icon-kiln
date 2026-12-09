import Foundation

// Rebuild a static SVG from a small vocabulary before handing it to the system vector renderer.
final class StaticSVG: NSObject, XMLParserDelegate {
  private let elements: Set<String> = [
    "svg", "g", "path", "rect", "circle", "ellipse", "line", "polygon", "polyline",
  ]
  private let attributes: Set<String> = [
    "xmlns", "width", "height", "viewBox", "x", "y", "x1", "x2", "y1", "y2", "cx", "cy", "rx", "ry",
    "r", "d", "points", "fill", "stroke", "stroke-width", "stroke-linecap", "stroke-linejoin",
    "fill-rule", "opacity", "fill-opacity", "stroke-opacity", "transform",
  ]
  private var output = ""
  private var depth = 0
  private var count = 0
  private var rejected = false

  static func sanitized(_ data: Data) throws -> Data {
    let error = EditorError.message(localized("SVG supports static paths, basic shapes and solid fills. Export other SVG artwork as PNG first."))
    guard data.count <= 1024 * 1024, let text = String(data: data, encoding: .utf8),
      !text.contains("<!"), !text.contains("&"), !text.contains("\0")
    else { throw error }
    let parser = XMLParser(data: Data(text.utf8))
    let filter = StaticSVG()
    parser.delegate = filter
    parser.shouldResolveExternalEntities = false
    guard parser.parse(), !filter.rejected, filter.depth == 0, filter.count > 0 else { throw error }
    return Data(filter.output.utf8)
  }

  func parser(
    _ parser: XMLParser, didStartElement element: String, namespaceURI: String?,
    qualifiedName: String?, attributes attrs: [String: String]
  ) {
    count += 1
    guard elements.contains(element), (depth == 0) == (element == "svg"),
      depth < 32, count <= 4096
    else {
      rejected = true
      parser.abortParsing()
      return
    }
    var attributesToWrite = attrs
    if depth == 0 {
      guard let extent = Self.canvas(attrs) else {
        rejected = true
        parser.abortParsing()
        return
      }
      attributesToWrite["width"] = String(Double(extent.width))
      attributesToWrite["height"] = String(Double(extent.height))
    }
    output += "<" + element
    for (key, value) in attributesToWrite.sorted(by: { $0.key < $1.key }) {
      if key == "xmlns", value == "http://www.w3.org/2000/svg" { continue }
      guard attributes.contains(key), key != "xmlns",
        value.range(of: "^[a-zA-Z0-9#.,+%() \\t\\r\\n-]+$", options: .regularExpression) != nil,
        !value.lowercased().contains("url")
      else {
        rejected = true
        parser.abortParsing()
        return
      }
      output += " " + key + "=\"" + value + "\""
    }
    if element == "svg" { output += " xmlns=\"http://www.w3.org/2000/svg\"" }
    output += ">"
    depth += 1
  }
  private static func canvas(_ attributes: [String: String]) -> CGSize? {
    func length(_ value: String?) -> Double? {
      guard let value else { return nil }
      return Double(value.hasSuffix("px") ? String(value.dropLast(2)) : value)
    }
    let width: Double
    let height: Double
    if attributes["width"] != nil || attributes["height"] != nil {
      guard let w = length(attributes["width"]), let h = length(attributes["height"]) else {
        return nil
      }
      width = w
      height = h
    } else {
      let parts = (attributes["viewBox"] ?? "").split { $0.isWhitespace || $0 == "," }
      guard parts.count == 4, let w = Double(parts[2]), let h = Double(parts[3]) else { return nil }
      width = w
      height = h
    }
    guard width.isFinite, height.isFinite, width >= 1, height >= 1,
      width <= 16_000, height <= 16_000, width * height <= 16_000_000
    else { return nil }
    return CGSize(width: width, height: height)
  }

  func parser(
    _ parser: XMLParser, didEndElement element: String, namespaceURI: String?,
    qualifiedName: String?
  ) {
    depth -= 1
    output += "</" + element + ">"
  }
}
