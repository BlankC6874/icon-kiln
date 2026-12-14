import Foundation
import ImageIO

public struct AppleIconPreview: Sendable {
  public enum Appearance: String, CaseIterable, Codable, Sendable {
    case standard = "Default"
    case dark = "Dark"
    case mono = "Mono"
    public var title: String {
      switch self {
      case .standard: return localized("Default")
      case .dark: return localized("Dark")
      case .mono: return localized("Mono")
      }
    }
  }

  // ictool renders the face edge to edge. Finder displays a smaller face
  // inside the same pixel dimensions. Always scale from the unframed render.
  private let face: CGImage
  public let png: Data
  public let version: String

  init(png: Data, version: String) throws {
    let source = try Artwork.rasterSource(png)
    let edge = IconProject.canvasEdge
    guard let face = CGImageSourceCreateImageAtIndex(source, 0, nil),
      face.width == edge, face.height == edge
    else { throw PNGError.renderFailed }
    self.face = face
    self.png = try Self.framedPNG(face, edge: edge)
    self.version = version
  }

  // Finder and Calculator on macOS 27: 100 px per side at 1024 px.
  // Round the inset down to whole pixels, including 1 px at 16 and 12 at 128.
  public static func faceEdge(at edge: Int) -> Int {
    let inset = edge * 100 / IconProject.canvasEdge
    return edge - 2 * inset
  }

  private static func framedPNG(_ face: CGImage, edge: Int) throws -> Data {
    let side = faceEdge(at: edge)
    let inset = (edge - side) / 2
    let canvas = try Artwork.bitmap(edge, edge, colorSpace: face.colorSpace)
    canvas.draw(face, in: CGRect(x: inset, y: inset, width: side, height: side))
    guard let image = canvas.makeImage() else { throw PNGError.renderFailed }
    return try Artwork.png(image)
  }

  public func png(at edge: Int) throws -> Data {
    guard (1...IconProject.canvasEdge).contains(edge) else { throw PNGError.invalidSize }
    if edge == IconProject.canvasEdge { return png }
    return try Self.framedPNG(face, edge: edge)
  }

  public static func render(_ project: IconProject, generation: Int, appearance: Appearance)
    async throws -> Self
  {
    let tool = URL(fileURLWithPath: "/Applications/Icon Composer.app/Contents/Executables/ictool")
    return try await render(project, generation: generation, appearance: appearance, tool: tool)
  }

  private static var incompatibleTool: EditorError {
    .message(localized("Install a compatible version of Icon Composer in Applications."))
  }

  private static var failedRender: EditorError {
    .message(localized("Icon Composer could not render the selected style or appearance."))
  }

  static func render(_ project: IconProject, generation: Int, appearance: Appearance,
                     tool: URL, timeout: Duration = .seconds(20)) async throws -> Self {
    try Task.checkCancellation()
    let manager = FileManager.default
    guard manager.isExecutableFile(atPath: tool.path) else { throw incompatibleTool }
    let scratch = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try manager.createDirectory(at: scratch, withIntermediateDirectories: true)
    defer { try? manager.removeItem(at: scratch) }
    let document = scratch.appendingPathComponent("AppIcon.icon")
    try LayeredExport.writeDirectory(project, materials: false, to: document)
    let metadata = scratch.appendingPathComponent("version.json")
    let output = scratch.appendingPathComponent("preview.png")
    // The version probe and the export share one time budget.
    let deadline = ContinuousClock.now + timeout
    try await run(tool, arguments: ["--version"], deadline: deadline, stdout: metadata)
    struct Version: Decodable {
      let release: String
      let build: String
      enum CodingKeys: String, CodingKey {
        case release = "short-bundle-version"
        case build = "bundle-version"
      }
    }
    guard let data = try? boundedRead(metadata, limit: 64 * 1024),
      let version = try? JSONDecoder().decode(Version.self, from: data),
      !version.release.isEmpty, !version.build.isEmpty
    else { throw incompatibleTool }
    let edge = IconProject.canvasEdge
    try await run(
      tool,
      arguments: [
        document.path, "--export-image", "--output-file", output.path,
        "--platform", "macOS", "--rendition", appearance.rawValue, "--width", String(edge), "--height",
        String(edge),
        "--scale", "1", "--design-generation", String(generation),
      ], deadline: deadline)
    guard let png = try? boundedRead(output, limit: PNGIcon.maxBytes),
      png.starts(with: [0x89, 0x50, 0x4e, 0x47]),
      let preview = try? Self(png: png, version: "\(version.release) (\(version.build))")
    else { throw failedRender }
    return preview
  }

  private static func run(_ executable: URL, arguments: [String], deadline: ContinuousClock.Instant,
                          stdout: URL? = nil) async throws {
    try Task.checkCancellation()
    let task = Process()
    task.executableURL = executable
    task.arguments = arguments
    var handle: FileHandle?
    if let stdout {
      try Data().write(to: stdout)
      handle = try FileHandle(forWritingTo: stdout)
    }
    defer { try? handle?.close() }
    task.standardOutput = handle ?? .nullDevice
    task.standardError = FileHandle.nullDevice
    do { try task.run() } catch { throw incompatibleTool }
    defer { if task.isRunning { task.terminate() } }
    while task.isRunning {
      guard ContinuousClock.now < deadline else { throw EditorError.message(localized("Apple rendering timed out.")) }
      try await Task.sleep(for: .milliseconds(40))
    }
    try Task.checkCancellation()
    guard task.terminationStatus == 0 else {
      throw stdout == nil ? failedRender : incompatibleTool
    }
  }
}
