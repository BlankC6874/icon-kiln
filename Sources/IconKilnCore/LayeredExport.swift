import AppKit
import Foundation

extension Ink {
  var composerColor: String {
    let channels = [red, green, blue].map {
      String(format: "%.5f", locale: Locale(identifier: "en_US_POSIX"), Double($0) / 255)
    }
    return "extended-srgb:" + (channels + ["1.00000"]).joined(separator: ",")
  }
}

enum LayeredExport {
  static func write(_ project: IconProject, materials: Bool, to url: URL) throws {
    try project.validated()
    let manager = FileManager.default
    let scratch = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let root = scratch.appendingPathComponent(materials ? "Icon-Layers" : "AppIcon.icon")
    defer { try? manager.removeItem(at: scratch) }
    try writeDirectory(project, materials: materials, to: root)
    try ExportFormat.archive(root, to: url)
  }

  static func writeDirectory(_ project: IconProject, materials: Bool, to root: URL) throws {
    guard project.hasVisibleLayers else { throw PNGError.renderFailed }
    let manager = FileManager.default
    let assets = root.appendingPathComponent("Assets")
    try manager.createDirectory(at: assets, withIntermediateDirectories: true)
    var layers: [[String: Any]] = []
    var parameters: [[String: Any]] = []
    for (index, layer) in project.layers.reversed().filter(\.isVisible).enumerated() {
      try Task.checkCancellation()
      let stem = String(format: "layer-%02d", index + 1)
      let image = try asset(for: layer, project: project)
      let filename = stem + "." + image.ext
      try image.data.write(to: assets.appendingPathComponent(filename))
      var item: [String: Any] = ["name": layer.name, "image-name": filename]
      if let tint = layer.composerTint { item["fill"] = ["solid": tint.composerColor] }
      layers.append(item)
      if materials {
        var record: [String: Any] = [
          "name": layer.name, "asset": "Assets/" + filename,
          "scale": layer.scale, "x": layer.x, "y": layer.y, "opacity": layer.opacity,
          "fillFrame": layer.fillFrame, "removeBackground": layer.removeBackground,
        ]
        if let tint = layer.composerTint { record["solid"] = tint.composerColor }
        if let bounds = layer.trimmedBounds {
          record["trimmedBounds"] = ["x": bounds.minX, "y": bounds.minY, "width": bounds.width, "height": bounds.height]
        }
        if let bounds = layer.appIconBounds {
          record["appIconBounds"] = ["x": bounds.minX, "y": bounds.minY, "width": bounds.width, "height": bounds.height]
        }
        switch layer.content {
        case .text(let value): record["text"] = value
        case .image(let data):
          let ext =
            data.starts(with: [0x89, 0x50])
            ? "png" : data.starts(with: [0xff, 0xd8]) ? "jpg" : "svg"
          let source = "Sources/" + stem + "." + ext
          try manager.createDirectory(
            at: root.appendingPathComponent("Sources"), withIntermediateDirectories: true)
          try data.write(to: root.appendingPathComponent(source))
          record["source"] = source
        }
        parameters.append(record)
      }
    }
    let fill = project.hasAppBackground ? project.background.composerColor : nil
    if !materials {
      try writeIconManifest(layers, fill: fill, to: root)
      return
    }
    var manifest: [String: Any] = [
      "version": 1, "canvas": [IconProject.canvasEdge, IconProject.canvasEdge], "order": "front-to-back",
      "coordinates": "x right, y down; offsets are fractions of the canvas",
      "assets": "PNG assets include geometry and opacity. Solid tints are separate.",
      "padding": project.padding, "layers": parameters,
    ]
    if let fill { manifest["backgroundAutomaticGradient"] = fill }
    try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted, .sortedKeys])
      .write(to: root.appendingPathComponent("layers.json"))
  }

  // Composer needs an .icon document. The catalog PNG already contains all
  // transforms, brightness adjustments and any fill. Keep its bytes intact.
  static func writeCatalogPreview(_ png: Data, to root: URL) throws {
    let assets = root.appendingPathComponent("Assets")
    try FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)
    let name = "layer-01.png"
    try png.write(to: assets.appendingPathComponent(name))
    try writeIconManifest([["name": "AppIcon", "image-name": name]], fill: nil, to: root)
  }

  private static func writeIconManifest(_ layers: [[String: Any]], fill: String?, to root: URL) throws {
    var manifest: [String: Any] = [
      "groups": [[
        "layers": layers,
        "shadow": ["kind": "neutral", "opacity": fill != nil ? 0.5 : 0],
        "translucency": ["enabled": fill != nil, "value": fill != nil ? 0.3 : 0],
      ]],
      "supported-platforms": ["circles": ["watchOS"], "squares": "shared"],
    ]
    if let fill { manifest["fill"] = ["automatic-gradient": fill] }
    try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted, .sortedKeys])
      .write(to: root.appendingPathComponent("icon.json"))
  }

  private static func asset(for layer: IconLayer, project: IconProject) throws -> (
    data: Data, ext: String
  ) {
    if case .image(let data) = layer.content, layer.trimmedBounds == nil, project.padding == 0, layer.scale == 1,
      layer.x == 0, layer.y == 0, layer.opacity == 1,
      !data.starts(with: [0x89, 0x50]), !data.starts(with: [0xff, 0xd8])
    {
      let svg = try StaticSVG.sanitized(data)
      if NSImage(data: svg)?.size == CGSize(width: IconProject.canvasEdge, height: IconProject.canvasEdge) {
        // Switching one layer to PNG can change the colors of the whole group
        // in Composer. Rasterize only if we actually removed opaque pixels.
        if layer.removeBackground,
          let cutout = try Artwork.clearingCornerColor(Artwork.image(data, maximum: IconProject.canvasEdge))
        {
          return (try Artwork.png(cutout), "png")
        }
        return (svg, "svg")
      }
    }
    var canvas = project
    canvas.layers = [layer]
    // Keep the same framing as the preview. Composer supplies the tint and fill.
    canvas.layers[0].composerTint = nil
    canvas.hasAppBackground = false
    return (try canvas.render(edge: IconProject.canvasEdge, layeredPreview: true), "png")
  }
}
