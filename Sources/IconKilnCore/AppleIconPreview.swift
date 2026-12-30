import Foundation
import ImageIO

// Preview choices only. Keep these values out of the project's macOS appearance.
public enum IOSAppearance: String, CaseIterable, Codable, Sendable {
  case standard = "Default"
  case dark = "Dark"
  case mono = "Mono"
  case tinted = "TintedDark"

  public var title: String {
    switch self {
    case .standard: return localized("Default")
    case .dark: return localized("Dark")
    case .mono: return localized("Mono")
    case .tinted: return localized("ios.tinted")
    }
  }
}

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
  public let isIOS: Bool

  init(png: Data, version: String, isIOS: Bool = false) throws {
    let source = try Artwork.rasterSource(png)
    let edge = IconProject.canvasEdge
    guard let face = CGImageSourceCreateImageAtIndex(source, 0, nil),
      face.width == edge, face.height == edge
    else { throw PNGError.renderFailed }
    self.face = face
    self.isIOS = isIOS
    self.png = isIOS ? png : try Self.resizedPNG(face, edge: edge, isIOS: false)
    self.version = version
  }

  // Finder and Calculator on macOS 27: 100 px per side at 1024 px.
  // Round the inset down to whole pixels, including 1 px at 16 and 12 at 128.
  public static func faceEdge(at edge: Int) -> Int {
    let inset = edge * 100 / IconProject.canvasEdge
    return edge - 2 * inset
  }

  private static func resizedPNG(_ face: CGImage, edge: Int, isIOS: Bool) throws -> Data {
    let side = isIOS ? edge : faceEdge(at: edge)
    let inset = (edge - side) / 2
    let canvas = try Artwork.bitmap(edge, edge, colorSpace: face.colorSpace)
    canvas.draw(face, in: CGRect(x: inset, y: inset, width: side, height: side))
    guard let image = canvas.makeImage() else { throw PNGError.renderFailed }
    return try Artwork.png(image)
  }

  public func png(at edge: Int) throws -> Data {
    guard (1...IconProject.canvasEdge).contains(edge) else { throw PNGError.invalidSize }
    if edge == IconProject.canvasEdge { return png }
    return try Self.resizedPNG(face, edge: edge, isIOS: isIOS)
  }

  public static func render(_ project: IconProject, generation: Int, appearance: Appearance)
    async throws -> Self
  {
    try await renderWithTool(project, generation: generation, appearance: appearance).preview
  }

  public static func renderIOS(
    _ project: IconProject, generation: Int, appearance: IOSAppearance, tint: Double
  ) async throws -> Self {
    try await renderIOS(project, generation: generation, appearance: appearance, tint: tint, catalogAsset: nil)
  }

  package static func renderIOS(
    _ project: IconProject, generation: Int, appearance: IOSAppearance, tint: Double, catalogAsset: Data?
  ) async throws -> Self {
    try await renderWithTool(project, generation: generation,
      rendition: .iOS(appearance, tint: tint, catalogAsset: catalogAsset)).preview
  }

  enum Rendition: Sendable {
    case macOS(Appearance)
    case iOS(IOSAppearance, tint: Double, catalogAsset: Data? = nil)

    var isIOS: Bool {
      if case .iOS = self { return true }
      return false
    }

    func arguments() throws -> [String] {
      switch self {
      case .macOS(let appearance):
        return ["--platform", "macOS", "--rendition", appearance.rawValue]
      case .iOS(let appearance, let tint, _):
        var result = ["--platform", "iOS", "--rendition", appearance.rawValue]
        if appearance == .tinted {
          guard (0...1).contains(tint) else { throw ToolFailure.render }
          result += ["--tint-color", String(tint), "--tint-strength", "0.75"]
        }
        return result
      }
    }
  }

  // xcrun's Developer/usr/bin/ictool is an asset catalog tool, not Composer's renderer.
  static func candidateTools(
    developerDirectory: String?, applications: URL = URL(fileURLWithPath: "/Applications")
  ) -> [URL] {
    var roots = [URL]()
    if let path = developerDirectory, path.hasPrefix("/"), path.hasSuffix(".app/Contents/Developer") {
      roots.append(URL(fileURLWithPath: path).deletingLastPathComponent().appendingPathComponent("Applications"))
    }
    let standard = applications.appendingPathComponent("Xcode.app/Contents/Applications")
    if roots.first?.path != standard.path { roots.append(standard) }
    roots.append(applications)
    return roots.map { $0.appendingPathComponent("Icon Composer.app/Contents/Executables/ictool") }
  }

  private enum ToolFailure: LocalizedError {
    case incompatible, render, timeout

    var errorDescription: String? {
      switch self {
      case .incompatible: return localized("Install or update Xcode or Icon Composer in Applications.")
      case .render: return localized("Icon Composer could not render the selected style or appearance.")
      case .timeout: return localized("Apple rendering timed out.")
      }
    }
  }

  private static func installedTools(in scratch: URL) async throws -> [URL] {
    let selected = scratch.appendingPathComponent("developer.txt")
    do {
      try await run(URL(fileURLWithPath: "/usr/bin/xcode-select"), arguments: ["-p"],
                    deadline: .now + .seconds(1), stdout: selected)
      let developer = try? String(contentsOf: selected, encoding: .utf8).trimmingCharacters(in: .newlines)
      return candidateTools(developerDirectory: developer)
    } catch is ToolFailure {
      // Standalone Composer also works on Macs without a selected developer directory.
      return candidateTools(developerDirectory: nil)
    }
  }

  // The verification command uses the same discovery, version check and real export as the editor.
  package static func renderWithTool(
    _ project: IconProject, generation: Int, appearance: Appearance, tools: [URL]? = nil,
    timeout: Duration = .seconds(20)
  ) async throws -> (preview: Self, tool: URL) {
    try await renderWithTool(project, generation: generation, rendition: .macOS(appearance),
                             tools: tools, timeout: timeout)
  }

  static func renderWithTool(
    _ project: IconProject, generation: Int, rendition: Rendition, tools: [URL]? = nil,
    timeout: Duration = .seconds(20)
  ) async throws -> (preview: Self, tool: URL) {
    try Task.checkCancellation()
    guard generation == 26 || generation == 27 else { throw ToolFailure.render }
    let manager = FileManager.default
    let scratch = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try manager.createDirectory(at: scratch, withIntermediateDirectories: true)
    defer { try? manager.removeItem(at: scratch) }

    let candidates: [URL]
    if let tools { candidates = tools }
    else { candidates = try await installedTools(in: scratch) }
    try Task.checkCancellation()
    let available = candidates.filter { manager.isExecutableFile(atPath: $0.path) }
    guard !available.isEmpty else { throw ToolFailure.incompatible }
    let document = scratch.appendingPathComponent("AppIcon.icon")
    if case .iOS(_, _, let asset?) = rendition {
      try LayeredExport.writeCatalogPreview(asset, to: document)
    } else {
      try LayeredExport.writeDirectory(project, materials: false, to: document)
    }
    // Reserve time for each fallback. Unused probe time stays available to the next installation.
    let deadline = ContinuousClock.now + timeout
    var failure = ToolFailure.incompatible
    for (index, tool) in available.enumerated() {
      let now = ContinuousClock.now
      let attemptDeadline = now + now.duration(to: deadline) / (available.count - index)
      do {
        // A failed export may leave a partial or even valid PNG. Never reuse it for a later tool.
        let preview = try await render(document: document, generation: generation, rendition: rendition,
          tool: tool, metadata: scratch.appendingPathComponent("version-\(index).json"),
          output: scratch.appendingPathComponent("preview-\(index).png"), deadline: attemptDeadline)
        try Task.checkCancellation()
        return (preview, tool)
      } catch let error as ToolFailure {
        if error != .incompatible { failure = error }
      }
    }
    try Task.checkCancellation()
    throw failure
  }

  private static func render(document: URL, generation: Int, rendition: Rendition, tool: URL,
                             metadata: URL, output: URL, deadline: ContinuousClock.Instant) async throws -> Self {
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
    else { throw ToolFailure.incompatible }
    let edge = IconProject.canvasEdge
    try await run(
      tool,
      arguments: [document.path, "--export-image", "--output-file", output.path] + rendition.arguments() + [
        "--width", String(edge), "--height", String(edge),
        "--scale", "1", "--design-generation", String(generation),
      ], deadline: deadline)
    guard let png = try? boundedRead(output, limit: PNGIcon.maxBytes),
      png.starts(with: [0x89, 0x50, 0x4e, 0x47]),
      let preview = try? Self(png: png, version: "\(version.release) (\(version.build))", isIOS: rendition.isIOS)
    else { throw ToolFailure.render }
    return preview
  }

  private static func run(_ executable: URL, arguments: [String], deadline: ContinuousClock.Instant,
                          stdout: URL? = nil) async throws {
    try Task.checkCancellation()
    guard ContinuousClock.now < deadline else { throw ToolFailure.timeout }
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
    do { try task.run() } catch { throw ToolFailure.incompatible }
    defer { if task.isRunning { task.terminate() } }
    var pause = Duration.milliseconds(5)
    while task.isRunning {
      guard ContinuousClock.now < deadline else { throw ToolFailure.timeout }
      try await Task.sleep(until: min(.now + pause, deadline), clock: .continuous)
      pause = .milliseconds(40)
    }
    try Task.checkCancellation()
    guard task.terminationStatus == 0 else {
      throw stdout == nil ? ToolFailure.render : ToolFailure.incompatible
    }
  }
}
