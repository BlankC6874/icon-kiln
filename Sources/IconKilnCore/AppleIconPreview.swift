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

  public let png: Data
  public let version: String

  public func png(at edge: Int) throws -> Data {
    guard (1...IconProject.canvasEdge).contains(edge) else { throw PNGError.invalidSize }
    if edge == IconProject.canvasEdge { return png }
    return try Artwork.png(Artwork.image(png, maximum: edge))
  }

  public static func render(_ project: IconProject, generation: Int, appearance: Appearance)
    async throws -> Self
  {
    let manager = FileManager.default
    let tool = URL(fileURLWithPath: "/Applications/Icon Composer.app/Contents/Executables/ictool")
    guard manager.isExecutableFile(atPath: tool.path) else {
      throw EditorError.message(localized("Install a compatible version of Icon Composer in Applications."))
    }
    let scratch = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try manager.createDirectory(at: scratch, withIntermediateDirectories: true)
    defer { try? manager.removeItem(at: scratch) }
    let document = scratch.appendingPathComponent("AppIcon.icon")
    try LayeredExport.writeDirectory(project, materials: false, to: document)
    let metadata = scratch.appendingPathComponent("version.json")
    let output = scratch.appendingPathComponent("preview.png")
    try await run(tool, arguments: ["--version"], stdout: metadata)
    struct Version: Decodable {
      let release: String
      let build: String
      enum CodingKeys: String, CodingKey {
        case release = "short-bundle-version"
        case build = "bundle-version"
      }
    }
    let version = try JSONDecoder().decode(Version.self, from: Data(contentsOf: metadata))
    let edge = IconProject.canvasEdge
    try await run(
      tool,
      arguments: [
        document.path, "--export-image", "--output-file", output.path,
        "--platform", "macOS", "--rendition", appearance.rawValue, "--width", String(edge), "--height",
        String(edge),
        "--scale", "1", "--design-generation", String(generation),
      ])
    let data = try Data(contentsOf: output)
    let source = try Artwork.rasterSource(data)
    guard let image = CGImageSourceCreateImageAtIndex(source, 0, nil), image.width == edge,
      image.height == edge
    else { throw PNGError.renderFailed }
    return Self(png: data, version: "\(version.release) (\(version.build))")
  }

  private static func run(_ executable: URL, arguments: [String], stdout: URL? = nil) async throws {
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
    try task.run()
    defer { if task.isRunning { task.terminate() } }
    let deadline = ContinuousClock.now + .seconds(20)
    while task.isRunning {
      guard ContinuousClock.now < deadline else { throw EditorError.message(localized("Apple rendering timed out.")) }
      try await Task.sleep(for: .milliseconds(40))
    }
    guard task.terminationStatus == 0 else {
      throw EditorError.message(localized("Icon Composer could not render the selected style or appearance."))
    }
  }
}
