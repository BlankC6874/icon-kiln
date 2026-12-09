import IconKilnCore
import SwiftUI

struct TemplateBrowser: View {
  @ObservedObject var session: EditorSession
  let appImage: Data?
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
          ForEach(SystemIcon.allCases, id: \.self) { icon in
            if let original = icon.image {
              let template = icon.template(folderMode: session.folderMode)
              let data = template.flatMap { current ? thumbnails[$0] : nil }
              let app = snapshot.layers.isEmpty ? nil : appImage
              let layered = app ?? (current ? approximate : nil)
              let caption = app != nil ? "Apple 渲染" : layered != nil ? "近似预览" : nil
              card(
                icon, template: template, original: original,
                data: icon == .application ? layered : data,
                caption: icon == .application ? caption : nil)
            }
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
    for template in [
      IconTemplate.finderBadge, .finderTinted, .finderCover, .systemDocument, .systemDisk,
      .systemRemovable,
    ] {
      try Task.checkCancellation()
      project.template = template
      tiles[template] = try? project.render(edge: 128)
    }
    return (tiles, layered)
  }

  private func card(
    _ icon: SystemIcon, template: IconTemplate?, original: CGImage, data: Data?,
    caption: String? = nil
  ) -> some View {
    let selected =
      session.format.layered ? icon == .application : icon == session.project.template.systemIcon
    return Button {
      session.selectTemplate(template)
    } label: {
      VStack(spacing: 2) {
        Group {
          if let data, let image = NSImage(data: data) {
            Image(nsImage: image).resizable().interpolation(.high).scaledToFit()
          } else {
            Image(decorative: original, scale: 1).resizable().interpolation(.high).scaledToFit()
          }
        }.frame(width: 44, height: 44)
        Text(icon.title).font(.caption)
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
    .accessibilityLabel(icon.title)
    .accessibilityValue(caption ?? "")
    .accessibilityAddTraits(selected ? .isSelected : [])
  }
}
