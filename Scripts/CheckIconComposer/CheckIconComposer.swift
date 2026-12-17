import Foundation
import IconKilnCore

@main
struct CheckIconComposer {
  static func main() async {
    // An explicit test override must fail visibly instead of testing a different installation.
    let path = ProcessInfo.processInfo.environment["ICTOOL"] ?? ""
    do {
      var project = IconProject()
      project.template = .application
      project.layers = [IconLayer(name: "K", content: .text("K"))]
      let result = try await AppleIconPreview.renderWithTool(
        project, generation: 27, appearance: .standard,
        tools: path.isEmpty ? nil : [URL(fileURLWithPath: path)])
      FileHandle.standardError.write(Data("Icon Composer \(result.preview.version) · \(result.tool.path)\n".utf8))
      print(result.tool.path)
    } catch {
      if !path.isEmpty { FileHandle.standardError.write(Data("ICTOOL=\(path)\n".utf8)) }
      FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
      exit(1)
    }
  }
}
