import IconKilnCore
import SwiftUI

struct MultiSizePreview: View {
  @Environment(\.windowPalette) private var palette
  let project: IconProject
  let revision: Int
  let apple: AppleIconPreview?
  let appleFailed: Bool

  @Environment(\.displayScale) private var displayScale
  @State private var zoom = 1
  @State private var rendered: (revision: Int, tiles: [Tile])?
  @State private var failure: (revision: Int, reason: String)?

  struct Tile: Sendable {
    let edge: Int
    let png: Data
    var points: Int?

    var caption: String {
      if let points { return "\(points) pt @\(edge / points)×" }
      return "\(edge) px"
    }
  }

  private nonisolated static func showsRepresentations(_ project: IconProject) -> Bool {
    project.template == .adaptiveDocument && (project.exportFormat == .icns || project.exportFormat == .iconset)
  }

  // Like ClassicExport, render each size directly. A reduced screenshot of
  // the canvas loses fine details and rounds the Apple icon margins twice.
  nonisolated static func render(_ project: IconProject, apple: AppleIconPreview?) async throws -> [Tile] {
    if showsRepresentations(project) {
      return try ClassicExport.renderRepresentations(project: project).map { item in
        Tile(edge: item.points * item.scale, png: item.png, points: item.points)
      }
    }
    let edges = project.template == .adaptiveDocument ? PNGIcon.sizes : [16, 32, 64, 128, 256]
    return try edges.map { edge in
      try Task.checkCancellation()
      if project.template == .application {
        guard let apple else { throw PNGError.renderFailed }
        return Tile(edge: edge, png: try apple.png(at: edge))
      }
      return Tile(edge: edge, png: try project.render(edge: edge))
    }
  }

  var body: some View {
    let waiting = project.template == .application && apple == nil
    VStack(spacing: 10) {
      Picker(localized("Preview Zoom"), selection: $zoom) {
        ForEach([1, 2, 4], id: \.self) { Text("\($0)×").tag($0) }
      }
      .pickerStyle(.segmented).tint(palette.controlTint)
      .help(localized("At 1×, one image pixel equals one display pixel."))
      .labelsHidden()
      .controlSize(.small)
      .fixedSize()
      .padding(.top, 6)
      Group {
        if waiting {
          if appleFailed {
            Label(localized("Apple preview unavailable"), systemImage: "photo")
          } else {
            ProgressView(localized("Generating Apple preview…"))
          }
        } else if let rendered, rendered.revision == revision {
          gallery(rendered.tiles)
        } else if let failure, failure.revision == revision {
          Text(failure.reason).multilineTextAlignment(.center)
        } else {
          ProgressView(localized("Generating preview…"))
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      Text(Self.showsRepresentations(project)
        ? localized("adaptive.preview")
        : localized("Preview only. Export settings stay the same."))
        .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
    }
    .task(id: waiting ? nil : revision) {
      guard !waiting else { return }
      do {
        try await Task.sleep(for: .milliseconds(100))
        let tiles = try await Self.render(project, apple: apple)
        try Task.checkCancellation()
        rendered = (revision, tiles)
      } catch {
        if !Task.isCancelled { failure = (revision, error.localizedDescription) }
      }
    }
  }

  private func gallery(_ tiles: [Tile]) -> some View {
    GeometryReader { geometry in
      // Wrap when needed, then let an enlarged tile scroll at full size.
      let rows = rows(of: tiles, width: geometry.size.width)
      ScrollView([.horizontal, .vertical]) {
        VStack(spacing: 16) {
          ForEach(rows.indices, id: \.self) { index in
            HStack(alignment: .bottom, spacing: 12) {
              ForEach(rows[index], id: \.caption) { tile in
                sample(tile)
              }
            }
          }
        }
        .frame(minWidth: geometry.size.width, minHeight: geometry.size.height)
      }
    }
  }

  private func side(_ tile: Tile) -> CGFloat {
    CGFloat(tile.edge * zoom) / displayScale
  }

  private func rows(of tiles: [Tile], width: CGFloat) -> [[Tile]] {
    var rows: [[Tile]] = []
    var used: CGFloat = 0
    for tile in tiles {
      let cell = max(side(tile) + 16, tile.points == nil ? 60 : 82)
      if rows.isEmpty || used + cell > width {
        rows.append([])
        used = 0
      }
      rows[rows.count - 1].append(tile)
      used += cell + 12
    }
    return rows
  }

  private func sample(_ tile: Tile) -> some View {
    let edge = side(tile)
    let description = project.template == .application
      ? [project.template.title, project.appearance.title] : [project.template.title]
    return VStack(spacing: 5) {
      if let image = NSImage(data: tile.png) {
        Image(nsImage: image).resizable().interpolation(.none)
          .frame(width: edge, height: edge)
          .padding(8)
          .frame(minWidth: 60, minHeight: 60)
          .background { Checkerboard() }
          .overlay(Rectangle().strokeBorder(.separator))
      }
      Text(tile.caption).font(.caption.monospacedDigit())
    }
    .accessibilityElement(children: .ignore)
    .accessibilityAddTraits(.isImage)
    .accessibilityLabel(iconPreviewLabel((description + [tile.caption]).joined(separator: " · ")))
  }
}

// VoiceOver reads an image's label but can skip its separate accessibility value.
func iconPreviewLabel(_ details: String) -> String {
  localized("Icon Preview") + " · " + details
}
