import IconKilnCore
import SwiftUI

struct FolderLayoutExamples: View {
  enum Comparison: Sendable {
    case layouts, logo
  }

  let comparison: Comparison

  private struct Example: Sendable {
    let label: String
    let description: String
    let png: Data

    nonisolated init(_ label: String, _ description: String, template: IconTemplate, svg: String) throws {
      try Task.checkCancellation()
      var project = IconProject()
      project.template = template
      project.layers = [IconLayer(name: "Example", content: .image(Data(svg.utf8)))]
      project.background = Ink(156, 77, 186)
      self.label = label
      self.description = description
      png = try project.render(edge: 216)
    }
  }

  @State private var examples: [Example] = []

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      if !examples.isEmpty {
        Text(comparison == .layouts
          ? localized("Layout examples using the same landscape")
          : localized("One camera logo, three source images"))
          .font(.callout)
        HStack(alignment: .top, spacing: 8) {
          ForEach(examples, id: \.label) { example in
            if let image = NSImage(data: example.png) {
              VStack(spacing: 2) {
                Image(nsImage: image)
                  .resizable().interpolation(.high).scaledToFit().frame(maxWidth: 108)
                Text(example.label).font(.caption).multilineTextAlignment(.center)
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
      guard examples.isEmpty, let rendered = try? await Self.render(comparison), !Task.isCancelled else { return }
      examples = rendered
    }
  }

  private static nonisolated func render(_ comparison: Comparison) async throws -> [Example] {
    if comparison == .logo {
      return try [
        Example(localized("White background"), localized("A white square surrounds the camera on the folder."),
                template: .finderBadge, svg: camera(whiteBackground: true)),
        Example(localized("Wide margins"), localized("Wide transparent margins shrink the camera to a tiny badge."),
                template: .finderBadge, svg: camera(margin: 108)),
        Example(localized("Trimmed and transparent"), localized("The camera fills the badge and the folder shows around its outline."),
                template: .finderBadge, svg: camera()),
      ]
    }

    let landscape = """
      <svg xmlns="http://www.w3.org/2000/svg" width="240" height="100" viewBox="0 0 240 100">
        <rect width="240" height="100" fill="#ffebc7"/>
        <circle cx="192" cy="28" r="19" fill="#e57d24"/>
        <path d="M0 85 L50 23 L77 55 L116 10 L184 83 L215 52 L240 78 V100 H0 Z" fill="#487b76"/>
        <path d="M0 74 L39 55 L95 88 L144 45 L185 70 L218 57 L240 65 V100 H0 Z" fill="#164652"/>
      </svg>
      """
    return try [
      Example(localized("Badge"), localized("The whole landscape sits in a small badge on the folder."),
              template: .finderBadge, svg: landscape),
      Example(localized("Tinted"), localized("The same badge sits on a purple folder."),
              template: .finderTinted, svg: landscape),
      Example(localized("Cover"), localized("The landscape is cropped to fill the wide cover."),
              template: .finderCover, svg: landscape),
    ]
  }

  // Vary the source canvas while keeping the mark and editor settings identical.
  private static nonisolated func camera(whiteBackground: Bool = false, margin: Int = 0) -> String {
    let edge = 160 + 2 * margin
    let background = whiteBackground ? "<rect width='160' height='160' fill='white'/>" : ""
    return """
      <svg xmlns="http://www.w3.org/2000/svg" width="\(edge)" height="\(edge)" viewBox="0 0 \(edge) \(edge)">
        \(background)
        <g transform="translate(\(margin) \(margin))">
          <path d="M40 47 L54 24 H105 L119 47 Z" fill="#172743"/>
          <rect x="6" y="40" width="148" height="98" rx="18" fill="#172743"/>
          <circle cx="80" cy="88" r="39" fill="#ffffff"/>
          <circle cx="80" cy="88" r="27" fill="#2454a6"/>
          <circle cx="72" cy="80" r="9" fill="#abebff"/>
          <circle cx="133" cy="57" r="7" fill="#ffc455"/>
        </g>
      </svg>
      """
  }
}
