import AppKit
import QuickLookThumbnailing
import UniformTypeIdentifiers

// Run from the repository root after launching the packaged app. Never change
// the user's file association to make a check pass.
func fail(_ message: String) -> Never {
  FileHandle.standardError.write(Data((message + "\n").utf8))
  exit(1)
}

guard CommandLine.arguments.count == 2 else {
  fail("Usage: swift Scripts/CheckProjectIcon.swift NEW_OUTPUT_DIRECTORY")
}
let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let sample = URL(fileURLWithPath: "Tests/fixtures/alpha-bands-v1.iconkiln")
let app = URL(fileURLWithPath: "dist/macos/Icon Kiln.app").resolvingSymlinksInPath()
let workspace = NSWorkspace.shared
let type = try sample.resourceValues(forKeys: [.contentTypeKey]).contentType
guard type?.identifier == "io.github.blankc6874.iconkiln.project" else {
  fail("Unexpected project type: \(type?.identifier ?? "unknown")")
}
let handler = workspace.urlForApplication(toOpen: sample)?.resolvingSymlinksInPath()
guard handler?.path == app.path else {
  fail("Expected \(app.path) as the project handler, found \(handler?.path ?? "none").")
}
guard !FileManager.default.fileExists(atPath: output.path) else { fail("Use a new output directory.") }
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
print("Handler: \(app.path)")

struct SampleSize: Hashable {
  let points: Int
  let scale: Int
  var name: String { "\(points)@\(scale)x" }
  var size: NSSize { NSSize(width: points, height: points) }

  func render(_ image: NSImage) -> NSBitmapImageRep {
    let pixels = points * scale
    guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
      bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
      bytesPerRow: 0, bitsPerPixel: 0) else { fail("Cannot create bitmap.") }
    bitmap.size = size
    guard let context = NSGraphicsContext(bitmapImageRep: bitmap) else { fail("Cannot draw \(name).") }
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = context
    image.draw(in: NSRect(origin: .zero, size: size), from: .zero, operation: .copy, fraction: 1)
    return bitmap
  }

  func save(_ bitmap: NSBitmapImageRep, _ stage: String) throws {
    guard let png = bitmap.representation(using: .png, properties: [:]) else { fail("Cannot encode \(name).") }
    try png.write(to: output.appendingPathComponent("\(stage)-\(name).png"), options: .withoutOverwriting)
  }
}

// The current full-color kiln badge occupies at least 5% of this central region.
// At the standard icon sizes, also reject stale artwork by comparing against
// Quick Look. Allow small color shifts and up to 1% outliers for antialiasing.
func matches(_ bitmap: NSBitmapImageRep, reference: NSBitmapImageRep?) -> Bool {
  let edge = bitmap.pixelsWide
  let step = max(1, edge / 128)
  var samples = 0, different = 0, colored = 0
  for y in stride(from: edge / 4, to: edge * 9 / 10, by: step) {
    for x in stride(from: edge / 4, to: edge * 3 / 4, by: step) {
      let a = bitmap.bitmapData! + y * bitmap.bytesPerRow + x * 4
      samples += 1
      if abs(Int(a[0]) - Int(a[2])) > 30 { colored += 1 }
      if let reference {
        let b = reference.bitmapData! + y * reference.bytesPerRow + x * 4
        if (0..<4).contains(where: { abs(Int(a[$0]) - Int(b[$0])) > 24 }) { different += 1 }
      }
    }
  }
  return colored * 20 >= samples && different * 100 <= samples
}

let points = [16, 18, 20, 24, 28, 32, 40, 48, 56, 64, 72, 80, 96, 112, 128, 192, 256, 512]
let sizes = points.flatMap { n in [1, 2].map { SampleSize(points: n, scale: $0) } }
var frames: [SampleSize: NSBitmapImageRep] = [:]
var references: [SampleSize: NSBitmapImageRep] = [:]
let icon = workspace.icon(forFile: sample.path)
for size in sizes {
  let first = size.render(icon)
  try size.save(first, "first")
  frames[size] = first
}
// At intermediate sizes AppKit and Quick Look may select different layouts.
for size in sizes where [16, 32, 128, 256, 512].contains(size.points) {
  let request = QLThumbnailGenerator.Request(fileAt: sample, size: size.size,
    scale: CGFloat(size.scale), representationTypes: .icon)
  request.iconMode = true
  let result = try await QLThumbnailGenerator.shared.generateBestRepresentation(for: request)
  let reference = size.render(result.nsImage)
  try size.save(reference, "reference")
  references[size] = reference
}

// A first draw can still show a previous version's icon. Several point
// sizes can share one representation, so refresh the entire set together.
let deadline = ProcessInfo.processInfo.systemUptime + 3
while true {
  let pending = sizes.filter { !matches(frames[$0]!, reference: references[$0]) }
  if pending.isEmpty || ProcessInfo.processInfo.systemUptime >= deadline {
    for size in sizes { try size.save(frames[size]!, "workspace") }
    if !pending.isEmpty {
      fail("Missing or outdated project icon: " + pending.map(\.name).joined(separator: ", "))
    }
    break
  }
  print("Rechecking after mismatches at " + pending.map(\.name).joined(separator: ", "))
  try await Task.sleep(for: .milliseconds(100))
  let current = workspace.icon(forFile: sample.path)
  for size in sizes { frames[size] = size.render(current) }
}
print("Badge present at \(sizes.count) sizes. Matched \(references.count) Quick Look references.")
