import IconKilnCore
import SwiftUI

struct TemplateBrowser: View {
  @ObservedObject var session: EditorSession
  let appImage: Data?
  let appleRendered: Bool
  @State private var thumbnails: [IconTemplate: Data] = [:]
  @State private var approximate: Data?
  @State private var renderedProject: IconProject?
  private let columns = [GridItem(.adaptive(minimum: 72), spacing: 6)]

  // Only composition edits invalidate the gallery. Selection and export size
  // do not change what the same source looks like at thumbnail size.
  static func composition(_ project: IconProject) -> IconProject {
    var snapshot = project
    snapshot.template = .original
    snapshot.size = 128
    snapshot.exportFormat = nil
    return snapshot
  }

  var body: some View {
    let snapshot = Self.composition(session.project)
    let current = renderedProject == snapshot
    VStack(alignment: .leading, spacing: 6) {
      Text("模板浏览器").font(.headline)
      ScrollView {
        LazyVGrid(columns: columns, spacing: 7) {
          card(
            nil, "应用图标", appImage ?? (current ? approximate : nil), symbol: "app.dashed",
            caption: appleRendered ? "Apple 渲染" : "近似预览")
          ForEach(
            [
              IconTemplate.finderBadge, .finderTinted, .finderCover, .documentCover, .document,
              .drive, .usb, .sdCard, .photoStack, .original, .tile, .folder,
            ], id: \.self
          ) { template in
            card(template, template.title, current ? thumbnails[template] : nil, symbol: "photo")
          }
        }.padding(3)
      }.frame(height: 175)
    }
    .task(id: snapshot) {
      guard !snapshot.layers.isEmpty else {
        renderedProject = nil
        thumbnails = [:]
        approximate = nil
        return
      }
      do {
        try await Task.sleep(for: .milliseconds(100))
        let (tiles, layered) = try await Self.renderThumbnails(snapshot)
        try Task.checkCancellation()
        thumbnails = tiles
        approximate = layered
        renderedProject = snapshot
      } catch { /* A newer composition supersedes this pass. */  }
    }
  }

  private static nonisolated func renderThumbnails(_ snapshot: IconProject) async throws -> (
    [IconTemplate: Data], Data
  ) {
    var project = snapshot
    let layered = try project.render(edge: 128, layeredPreview: true)
    var tiles: [IconTemplate: Data] = [:]
    for template in IconTemplate.allCases {
      try Task.checkCancellation()
      project.template = template
      tiles[template] = try? project.render(edge: 128)
    }
    return (tiles, layered)
  }

  private func card(
    _ template: IconTemplate?, _ name: String, _ data: Data?, symbol: String,
    caption: String? = nil
  ) -> some View {
    let selected = session.format.layered ? template == nil : template == session.project.template
    return Button {
      session.selectTemplate(template)
    } label: {
      VStack(spacing: 2) {
        Group {
          if let data, let image = NSImage(data: data) {
            Image(nsImage: image).resizable().interpolation(.high).scaledToFit()
          } else {
            Image(systemName: symbol).foregroundStyle(.secondary)
          }
        }.frame(width: 44, height: 44)
        Text(name).font(.caption)
        if let caption { Text(caption).font(.caption2).foregroundStyle(.secondary) }
      }
      .frame(maxWidth: .infinity, minHeight: 78)
      .background(
        selected ? Color.accentColor.opacity(0.14) : Color.secondary.opacity(0.07),
        in: RoundedRectangle(cornerRadius: 8)
      )
      .overlay(alignment: .topTrailing) {
        if selected {
          Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.accentColor).padding(3)
        }
      }
    }
    .buttonStyle(.plain)
    .accessibilityLabel(name)
    .accessibilityValue(caption ?? "")
    .accessibilityAddTraits(selected ? .isSelected : [])
  }
}
