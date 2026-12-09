import IconKilnCore
import SwiftUI

struct FolderLayoutExamples: View {
  private struct Example: Identifiable, Sendable {
    let id: IconTemplate
    let label: String
    let description: String
    let png: Data
  }

  @State private var examples: [Example] = []

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      if !examples.isEmpty {
        Text(localized("Layout examples using the same landscape")).font(.callout)
        HStack(alignment: .top, spacing: 8) {
          ForEach(examples) { example in
            if let image = NSImage(data: example.png) {
              VStack(spacing: 2) {
                Image(nsImage: image)
                  .resizable().interpolation(.high).scaledToFit().frame(maxWidth: 108)
                Text(example.label).font(.caption)
              }
              .frame(maxWidth: .infinity)
              .accessibilityElement(children: .ignore)
              .accessibilityAddTraits(.isImage)
              .accessibilityLabel(example.label)
              .accessibilityValue(example.description)
            }
          }
        }
      }
    }
    .task {
      guard examples.isEmpty, let rendered = try? await Self.render(), !Task.isCancelled else { return }
      examples = rendered
    }
  }

  private static nonisolated func render() async throws -> [Example] {
    let landscape = """
      <svg xmlns="http://www.w3.org/2000/svg" width="240" height="100" viewBox="0 0 240 100">
        <rect width="240" height="100" fill="#ffebc7"/>
        <circle cx="192" cy="28" r="19" fill="#e57d24"/>
        <path d="M0 85 L50 23 L77 55 L116 10 L184 83 L215 52 L240 78 V100 H0 Z" fill="#487b76"/>
        <path d="M0 74 L39 55 L95 88 L144 45 L185 70 L218 57 L240 65 V100 H0 Z" fill="#164652"/>
      </svg>
      """
    var project = IconProject()
    project.layers = [IconLayer(name: "Landscape", content: .image(Data(landscape.utf8)))]
    project.background = Ink(156, 77, 186)
    let layouts: [(IconTemplate, String, String)] = [
      (.finderBadge, localized("Badge"), localized("The whole landscape sits in a small badge on the folder.")),
      (.finderTinted, localized("Tinted"), localized("The same badge sits on a purple folder.")),
      (.finderCover, localized("Cover"), localized("The landscape is cropped to fill the wide cover.")),
    ]
    return try layouts.map { template, label, description in
      try Task.checkCancellation()
      project.template = template
      return Example(id: template, label: label, description: description, png: try project.render(edge: 216))
    }
  }
}
