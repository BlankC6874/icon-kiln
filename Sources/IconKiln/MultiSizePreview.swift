import IconKilnCore
import SwiftUI

struct MultiSizePreview: View {
  let project: IconProject
  let revision: Int
  let apple: AppleIconPreview?
  let appleFailed: Bool

  @Environment(\.displayScale) private var displayScale
  @State private var background = Backdrop.checkerboard
  @State private var zoom = 1
  @State private var rendered: (revision: Int, tiles: [Tile])?
  @State private var failure: (revision: Int, reason: String)?

  private enum Backdrop { case checkerboard, light, dark }

  private var canChooseBackground: Bool { project.template != .application }

  struct Tile: Sendable {
    let edge: Int
    let png: Data
  }

  // Like ClassicExport, render each size directly. A reduced screenshot of
  // the canvas loses fine details and rounds the Apple icon margins twice.
  nonisolated static func render(_ project: IconProject, apple: AppleIconPreview?) async throws -> [Tile] {
    try [16, 32, 64, 128, 256].map { edge in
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
      HStack {
        if canChooseBackground {
          Picker(localized("Preview Background"), selection: $background) {
            Text(localized("Checkerboard")).tag(Backdrop.checkerboard)
            Text(localized("Light")).tag(Backdrop.light)
            Text(localized("Dark")).tag(Backdrop.dark)
          }
          .pickerStyle(.menu)
          .help(localized("Preview Background"))
        }
        Picker(localized("Preview Zoom"), selection: $zoom) {
          ForEach([1, 2, 4], id: \.self) { Text("\($0)×").tag($0) }
        }
        .pickerStyle(.segmented)
        .help(localized("At 1×, one image pixel equals one display pixel."))
      }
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
      Text(localized("Preview only. Export settings stay the same."))
        .font(.caption).foregroundStyle(.secondary)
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
              ForEach(rows[index], id: \.edge) { tile in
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
      let cell = max(side(tile) + 16, 60)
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
          .background {
            switch canChooseBackground ? background : .checkerboard {
            case .checkerboard: Checkerboard()
            case .light: Color.white
            case .dark: Color.black
            }
          }
          .overlay(Rectangle().strokeBorder(.separator))
      }
      Text("\(tile.edge) px").font(.caption.monospacedDigit())
    }
    .accessibilityElement(children: .ignore)
    .accessibilityAddTraits(.isImage)
    .accessibilityLabel(localized("Icon Preview"))
    .accessibilityValue((description + ["\(tile.edge) px"]).joined(separator: " · "))
  }
}
