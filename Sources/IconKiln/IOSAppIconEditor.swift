import IconKilnCore
import SwiftUI

/// A window-only choice. Exported PNGs never include the preview effects.
enum IOSPreviewSource: Hashable {
  case system, artwork

  var title: String {
    self == .system ? localized("ios.systemAppearance") : localized("ios.exportArtwork")
  }

  func image(apple: Data?, current: Bool, artwork: Data?, fallback: Data?, multiple: Bool) -> Data? {
    // Keep single-size dragging alive during edits, but never populate a gallery with stale artwork.
    switch self {
    case .system: return current || !multiple ? apple : nil
    case .artwork: return artwork ?? (multiple ? nil : fallback)
    }
  }
}

extension IOSOptions.Format {
  func previewSource(_ selection: IOSPreviewSource) -> IOSPreviewSource {
    switch self {
    case .composer: return .system
    case .catalog, .png: return selection
    }
  }

  var title: String {
    switch self {
    case .composer: return "AppIcon.icon ZIP"
    case .catalog: return "AppIcon.appiconset ZIP"
    case .png: return "PNG · 1024 px"
    }
  }

  var note: String {
    switch self {
    case .composer: return localized("ios.composerNote")
    case .catalog: return localized("ios.catalogNote")
    case .png: return localized("ios.pngNote")
    }
  }
}

extension IOSOptions {
  func previewTitle(source: IOSPreviewSource) -> String {
    switch format {
    case .composer: return appearance.title
    case .catalog:
      let style = source == .system ? "\(source.title) · iOS \(generation)" : source.title
      return "\(variant.title) · \(style)"
    case .png: return source == .system ? "\(source.title) · iOS \(generation)" : source.title
    }
  }
}

private extension IOSAppIcon.Variant {
  var title: String {
    switch self {
    case .standard: return localized("Default")
    case .dark: return localized("Dark")
    case .tinted: return localized("ios.tinted")
    }
  }
}

/// The catalog's selected PNG is the input to Composer, never its output.
/// A pending asset must not accidentally request the original layered design.
struct IOSRenderRequest: Equatable {
  let appearance: IOSAppearance
  let tint: Double
  let usesCatalog: Bool
  let catalogAsset: Data?

  var isReady: Bool { !usesCatalog || catalogAsset != nil }

  init(_ options: IOSOptions, asset: Data?) {
    usesCatalog = options.format == .catalog
    catalogAsset = usesCatalog ? asset : nil
    switch options.format {
    case .composer: appearance = options.appearance
    case .png: appearance = .standard
    case .catalog:
      switch options.variant {
      case .standard: appearance = .standard
      case .dark: appearance = .dark
      case .tinted: appearance = .tinted
      }
    }
    tint = appearance == .tinted ? options.tint : 0
  }

  func canRetain(_ previous: IOSRenderRequest?) -> Bool {
    previous?.usesCatalog == usesCatalog && previous?.appearance == appearance
  }
}

struct IOSExportRequest: Equatable, Sendable {
  let revision: Int
  let options: IOSOptions

  // Only for editing an invalid composition. Never pass this to the exporter.
  nonisolated func editingPreview(_ project: IconProject) async throws -> Data {
    try Task.checkCancellation()
    return try project.render(edge: IconProject.canvasEdge, layeredPreview: true)
  }

  nonisolated func render(_ project: IconProject) async throws -> Data {
    try Task.checkCancellation()
    // Validate the required default asset even when inspecting another slot.
    let base = try IOSAppIcon.png(project)
    guard options.format == .catalog, options.variant != .standard else { return base }
    try Task.checkCancellation()
    return try IOSAppIcon.png(project, variant: options.variant, adjustments: options.adjustments)
  }
}

struct IOSAppIconEditor: View {
  @Binding var options: IOSOptions
  @Binding var preview: IOSPreviewSource
  let groupEdits: (Bool) -> Void
  @Environment(\.windowPalette) private var palette

  private func segmented<Selection: Hashable>(
    _ label: String, selection: Binding<Selection>, @ViewBuilder options: () -> some View
  ) -> some View {
    let picker = Picker(label, selection: selection, content: options)
      .pickerStyle(.segmented).tint(palette.controlTint)
    return ViewThatFits(in: .horizontal) {
      picker.fixedSize()
      VStack(alignment: .leading, spacing: 4) {
        Text(label).accessibilityHidden(true)
        picker.labelsHidden()
      }
    }
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 9) {
      segmented(localized("Design Generation"), selection: $options.generation) {
        Text("iOS 26").tag(26)
        Text("iOS 27").tag(27)
      }
      if options.format != .composer {
        segmented(localized("ios.previewContent"), selection: $preview) {
          Text(IOSPreviewSource.system.title).tag(IOSPreviewSource.system)
          Text(IOSPreviewSource.artwork.title).tag(IOSPreviewSource.artwork)
        }
      }
      if options.format == .composer {
        Picker(localized("Icon Appearance"), selection: $options.appearance) {
          ForEach(IOSAppearance.allCases, id: \.self) { Text($0.title).tag($0) }
        }
        if options.appearance == .tinted { hue }
      } else if options.format == .catalog {
        Picker(localized("Preview Asset"), selection: $options.variant) {
          ForEach(IOSAppIcon.Variant.allCases, id: \.self) { Text($0.title).tag($0) }
        }
        if options.variant == .dark {
          brightness(localized("Dark Brightness"), value: $options.adjustments.darkBrightness)
        } else if options.variant == .tinted {
          if preview == .system { hue }
          brightness(localized("Tinted Brightness"), value: $options.adjustments.tintedBrightness)
        }
      }
      Text(options.format.note)
        .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
  }

  private var hue: some View {
    // ictool's normalized tint scale does not follow the HSV color wheel.
    let amount = options.tint.formatted(.percent.precision(.fractionLength(0)))
    return VStack(alignment: .leading, spacing: 4) {
      HStack {
        Text(localized("Preview Hue"))
        Spacer()
        Text(amount).monospacedDigit()
      }
      Slider(value: $options.tint, in: 0...1, step: 0.01, onEditingChanged: groupEdits)
        .accessibilityLabel(localized("Preview Hue"))
        .accessibilityValue(amount)
    }
  }

  private func brightness(_ label: String, value: Binding<Double>) -> some View {
    let amount = value.wrappedValue.formatted(.percent.precision(.fractionLength(0)))
    return VStack(alignment: .leading, spacing: 3) {
      HStack {
        Text(label)
        Spacer()
        Text(amount).monospacedDigit()
        Button { value.wrappedValue = 0 } label: { Image(systemName: "arrow.counterclockwise") }
          .accessibilityLabel(localized("Reset Brightness")).disabled(value.wrappedValue == 0)
      }
      Slider(value: value, in: -0.5...0.5, step: 0.01, onEditingChanged: groupEdits)
        .accessibilityLabel(label).accessibilityValue(amount)
    }
  }
}
