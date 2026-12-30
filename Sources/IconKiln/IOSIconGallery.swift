import IconKilnCore
import ImageIO
import SwiftUI

/// Representative scene sizes. This never supplies images to the export pipeline.
struct IOSIconGallery: View {
  let png: Data
  let appearance: String
  @Environment(\.windowPalette) private var palette
  @Environment(\.displayScale) private var displayScale
  @Binding var zoom: Int
  @State private var rendered: (source: Data, samples: [Sample])?

  private struct Sample: Sendable {
    let title: String
    let image: CGImage
    var pixels: String { "\(image.width) px" }
  }

  // Resample each size once, then zoom the actual pixels without interpolation.
  private nonisolated static func samples(_ png: Data) async throws -> [Sample] {
    guard let source = CGImageSourceCreateWithData(png as CFData, nil) else { throw PNGError.invalidFile }
    let scenes = [
      (localized("Home Screen"), 180), (localized("App Library"), 60),
      ("Spotlight", 120), (localized("Settings"), 87), ("App Store", 256),
    ]
    return try scenes.map { title, edge in
      try Task.checkCancellation()
      let options: [CFString: Any] = [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceThumbnailMaxPixelSize: edge,
        kCGImageSourceShouldCacheImmediately: true,
      ]
      guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
        image.width == edge, image.height == edge
      else { throw PNGError.renderFailed }
      return Sample(title: title, image: image)
    }
  }

  var body: some View {
    VStack(spacing: 10) {
      Picker(localized("Preview Zoom"), selection: $zoom) {
        ForEach([1, 2, 4], id: \.self) { Text("\($0)×").tag($0) }
      }
      .pickerStyle(.segmented).tint(palette.controlTint)
      .labelsHidden().controlSize(.small).fixedSize()
      .padding(.top, 6)
      .help(localized("At 1×, one image pixel equals one display pixel."))
      Group {
        if let rendered, rendered.source == png {
          if rendered.samples.isEmpty {
            Label(localized("Could not render the icon. Try selecting the image again."), systemImage: "photo")
          } else {
            gallery(rendered.samples)
          }
        } else {
          ProgressView(localized("Generating preview…"))
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      Text(localized("ios.scenes")).font(.caption).foregroundStyle(.secondary)
        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
    }
    .task(id: png) {
      let samples = (try? await Self.samples(png)) ?? []
      guard !Task.isCancelled else { return }
      rendered = (png, samples)
    }
  }

  private func gallery(_ samples: [Sample]) -> some View {
    GeometryReader { geometry in
      let largest = CGFloat(samples.map(\.image.width).max() ?? 0) * CGFloat(zoom) / displayScale
      let compact = geometry.size.width < largest * 2 + 146
      ScrollView([.horizontal, .vertical]) {
        VStack(spacing: 12) {
          ForEach(samples, id: \.title) { sample in
            let layout = compact
              ? AnyLayout(VStackLayout(spacing: 4))
              : AnyLayout(HStackLayout(spacing: 10))
            layout {
              VStack(alignment: compact ? .center : .trailing, spacing: 2) {
                Text(sample.title)
                Text(sample.pixels).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
              }
              .accessibilityHidden(true)
              .frame(width: compact ? nil : 96, alignment: .trailing)
              HStack(spacing: 6) {
                icon(sample, onDark: false)
                icon(sample, onDark: true)
              }
            }
          }
        }
        .frame(minWidth: geometry.size.width, minHeight: geometry.size.height)
      }
    }
  }

  private func icon(_ sample: Sample, onDark: Bool) -> some View {
    let edge = CGFloat(sample.image.width * zoom) / displayScale
    let caption = ["iOS", localized("App Icon"), appearance, sample.title, sample.pixels,
      localized("Background"), onDark ? localized("Dark") : localized("Light")]
    return Image(sample.image, scale: displayScale, label: Text(iconPreviewLabel(caption.joined(separator: " · "))))
      .resizable().interpolation(.none)
      .frame(width: edge, height: edge)
      .padding(7)
      .frame(minWidth: 68, minHeight: 52)
      .background(Color(white: onDark ? 0.11 : 0.95))
      .overlay(Rectangle().strokeBorder(.separator))
  }
}
