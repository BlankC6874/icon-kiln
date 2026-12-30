import IconKilnCore
import SwiftUI

struct TemplateBrowser: View {
  @Environment(\.windowPalette) private var palette
  @Environment(\.colorSchemeContrast) private var contrast
  @ObservedObject var session: EditorSession
  let appImage: Data?
  let appCaption: String?
  @State private var thumbnails: [IconTemplate: Data] = [:]
  @State private var renderedProject: IconProject?

  // Only composition edits invalidate the gallery. Selection and export size
  // do not change what the same source looks like at thumbnail size.
  static func composition(_ project: IconProject) -> IconProject {
    var snapshot = project
    // Locks only affect editing. Avoid invalidating Apple renders and gallery thumbnails.
    for i in snapshot.layers.indices where snapshot.layers[i].isLocked {
      snapshot.layers[i].isLocked = false
    }
    snapshot.template = .original
    snapshot.size = 128
    snapshot.exportFormat = nil
    snapshot.generation = 27
    snapshot.appearance = .standard
    snapshot.ios = IOSOptions()
    return snapshot
  }

  var body: some View {
    let snapshot = Self.composition(session.project)
    let current = renderedProject == snapshot
    VStack(alignment: .leading, spacing: 6) {
      Text(localized("Templates")).font(.headline)
      ScrollViewReader { proxy in
        ScrollView(.horizontal) {
          HStack(spacing: 6) {
            ForEach(TemplateFamily.allCases, id: \.self) { family in
              let template = session.template(for: family)
              if let original = template.systemIcon?.image {
                let data = current ? thumbnails[template] : nil
                card(
                  family, template: template, original: original,
                  data: family == .application ? appImage : data,
                  caption: family == .application ? appCaption : nil)
                  .frame(width: 80)
                  .id(family)
              }
            }
          }
          .padding(3)
        }
        .scrollIndicators(.visible, axes: .horizontal)
        .fixedSize(horizontal: false, vertical: true)
        .onChange(of: session.project.template.family, initial: true) { _, family in
          if let family { proxy.scrollTo(family) }
        }
      }
    }
    .task(id: snapshot) {
      guard snapshot.hasVisibleLayers else {
        renderedProject = nil
        thumbnails = [:]
        return
      }
      do {
        try await Task.sleep(for: .milliseconds(100))
        let tiles = try await Self.renderThumbnails(snapshot)
        try Task.checkCancellation()
        thumbnails = tiles
        renderedProject = snapshot
      } catch { /* A newer composition supersedes this pass. */  }
    }
  }

  private static nonisolated func renderThumbnails(_ snapshot: IconProject) async throws -> [IconTemplate: Data] {
    var project = snapshot
    var tiles: [IconTemplate: Data] = [:]
    for template in TemplateFamily.allCases.flatMap(\.styles) where template != .application {
      try Task.checkCancellation()
      project.template = template
      tiles[template] = try? project.render(edge: 128)
    }
    return tiles
  }

  private func card(
    _ family: TemplateFamily, template: IconTemplate, original: CGImage, data: Data?,
    caption: String? = nil
  ) -> some View {
    let selected = session.project.template == template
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
        Text(family.title).font(.caption)
        if let caption { Text(caption).font(.caption2).foregroundStyle(.secondary) }
      }
      .frame(maxWidth: .infinity, minHeight: 78)
      .background(
        selected ? palette.accent.opacity(0.14) : Color.secondary.opacity(0.07),
        in: RoundedRectangle(cornerRadius: 8)
      )
      .overlay {
        if selected && contrast == .increased {
          RoundedRectangle(cornerRadius: 8).strokeBorder(.primary, lineWidth: 2)
        }
      }
      .overlay(alignment: .topTrailing) {
        if selected {
          Image(systemName: "checkmark.circle.fill")
            .foregroundStyle(contrast == .increased ? Color.primary : palette.accent)
            .background(.background, in: Circle()).padding(3)
        }
      }
    }
    .buttonStyle(.plain)
    .accessibilityLabel(family.title)
    .accessibilityValue(caption ?? "")
    .accessibilityAddTraits(selected ? .isSelected : [])
  }
}
