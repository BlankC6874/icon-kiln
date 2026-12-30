import IconKilnCore
import SwiftUI

extension IOSOptions.Format {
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
  var previewTitle: String {
    switch format {
    case .composer: return appearance.title
    case .catalog: return variant.title
    case .png: return localized("Default")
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

/// An unmasked catalog image is never a substitute for a system rendition.
struct IOSExportRequest: Equatable, Sendable {
  let revision: Int
  let options: IOSOptions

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
  let groupEdits: (Bool) -> Void
  @Environment(\.windowPalette) private var palette

  var body: some View {
    VStack(alignment: .leading, spacing: 9) {
      let label = localized("Design Generation")
      let generation = Picker(label, selection: $options.generation) {
        Text("iOS 26").tag(26)
        Text("iOS 27").tag(27)
      }.pickerStyle(.segmented).tint(palette.controlTint)
      ViewThatFits(in: .horizontal) {
        generation.fixedSize()
        VStack(alignment: .leading, spacing: 4) {
          Text(label).accessibilityHidden(true)
          generation.labelsHidden()
        }
      }
      if options.format == .composer {
        Picker(localized("Icon Appearance"), selection: $options.appearance) {
          ForEach(IOSAppearance.allCases, id: \.self) { Text($0.title).tag($0) }
        }
        if options.appearance == .tinted {
          // ictool's normalized tint scale does not follow the HSV color wheel.
          let amount = options.tint.formatted(.percent.precision(.fractionLength(0)))
          VStack(alignment: .leading, spacing: 4) {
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
      } else if options.format == .catalog {
        Picker(localized("Preview Asset"), selection: $options.variant) {
          ForEach(IOSAppIcon.Variant.allCases, id: \.self) { Text($0.title).tag($0) }
        }
        if options.variant == .dark {
          brightness(localized("Dark Brightness"), value: $options.adjustments.darkBrightness)
        } else if options.variant == .tinted {
          brightness(localized("Tinted Brightness"), value: $options.adjustments.tintedBrightness)
        }
      }
      Text(options.format.note)
        .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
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
