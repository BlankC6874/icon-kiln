import Foundation
import IconKilnCore

enum HelpTopic: String, CaseIterable, Identifiable {
  case start, artwork, layers, formats, adaptiveDocument, application, batch, finder

  var id: Self { self }

  typealias Step = (title: String, detail: String)
  typealias Match = (topic: HelpTopic, steps: [Step])

  static func matches(for query: String) -> [Match] {
    let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
    var matches: [Match] = []
    for topic in allCases {
      let wholeTopic = term.isEmpty || topic.title.localizedStandardContains(term)
      let steps = topic.steps.filter { step in
        wholeTopic || step.title.localizedStandardContains(term) || step.detail.localizedStandardContains(term)
      }
      if !steps.isEmpty { matches.append((topic, steps)) }
    }
    return matches
  }

  var title: String {
    switch self {
    case .start: return localized("Make Your First Folder Icon")
    case .artwork: return localized("Choose Artwork to Import")
    case .layers: return localized("Arrange and Crop Layers")
    case .formats: return localized("Choose a Format and Size")
    case .adaptiveDocument: return localized("Adaptive Document")
    case .application: return localized("Make a Layered App Icon")
    case .batch: return localized("Batch Export with One Template")
    case .finder: return localized("Change an Icon in Finder")
    }
  }

  static func documentExportNote(_ format: ExportFormat) -> String {
    switch format {
    case .icns: return localized("adaptive.icns")
    case .iconset: return localized("adaptive.iconset")
    case .png: return localized("adaptive.png")
    case .composer, .materials: return ""
    }
  }

  static func finderSteps(inEditor: Bool) -> [String] {
    [
      inEditor
        ? localized("1. Click Copy Icon (⇧⌘C) to copy the current appearance at 1024 px. The PNG size stays unchanged.")
        : localized("1. Open the exported PNG in Preview. Press ⌘A to select the image, then ⌘C to copy it."),
      localized("2. Select the app, file, or folder in Finder. Press ⌘I to open Get Info."),
      localized("3. Click the small icon beside the name at the top left of the Info window, then press ⌘V to paste."),
    ]
  }

  var steps: [Step] {
    switch self {
    case .start:
      return [
        (localized("Open a photo or logo"), localized("help.start.open")),
        (localized("Try the three folder styles"), localized("help.start.layouts")),
        (localized("Export your first PNG"), localized("help.start.export")),
        (localized("Keep a copy you can edit"), localized("help.start.save")),
      ]
    case .artwork:
      return [
        (localized("Choose a transparent logo and trim the margins"), localized("help.artwork.logo")),
        (localized("Use a landscape photo for a folder cover"), localized("help.artwork.photo")),
        (localized("Pick a bold shape for a small badge"), localized("help.artwork.badge")),
        (localized("Keep app icon details away from the corners"), localized("help.artwork.app")),
        (localized("Check the result at 64 px"), localized("help.artwork.check")),
      ]
    case .layers:
      return [
        (localized("Put a name or emoji over a photo"), localized("help.layers.text")),
        (localized("Hide, duplicate or rename a layer"), localized("help.layers.manage")),
        (localized("Lock Layer"), localized("help.layers.lock")),
        (localized("Move one layer or give all layers more room"), localized("help.layers.position")),
        (localized("Reset Position and Scale"), localized("help.layers.reset")),
        (localized("Trim Transparent Edges"), localized("help.layers.trim")),
        (localized("Fill the frame with a photo"), localized("help.layers.crop")),
        (localized("Replace Artwork…"), localized("help.layers.replace")),
        (localized("Save Preset…"), localized("help.layers.presets")),
        (localized("Remove a solid background from a logo"), localized("help.layers.transparent")),
        (localized("Undo a change or put it back"), localized("help.layers.undo")),
      ]
    case .formats:
      return [
        (localized("One image at a specific size"), localized("help.formats.png")),
        (localized("One Mac icon with several sizes"), localized("help.formats.icns")),
        (localized("A folder of images at standard sizes"), localized("help.formats.iconset")),
        (localized("A design you can edit again"), localized("help.formats.editable")),
      ]
    case .adaptiveDocument:
      return [
        (localized("adaptive.learnMore"), localized("help.adaptive.system")),
        (localized("adaptive.setUp"), localized("help.adaptive.layout")),
        (localized("adaptive.sizes"), localized("help.adaptive.formats")),
        (localized("adaptive.paste"), localized("help.adaptive.finder")),
        (localized("adaptive.update"), localized("help.adaptive.update")),
      ]
    case .application:
      return [
        (localized("Fit an imported Mac app icon"), localized("help.application.import")),
        (localized("Build the icon in layers"), localized("help.application.layers")),
        (localized("Change the background or tint one layer"), localized("help.application.colors")),
        (localized("See how the icon looks in Dark or Mono"), localized("help.application.appearance")),
        (localized("ios.helpTitle"), localized("help.application.ios")),
        (localized("Keep the layers for Icon Composer or Xcode"), localized("help.application.composer")),
        (localized("Share the artwork and original files"), localized("help.application.assets")),
      ]
    case .batch:
      return [
        (localized("Set up one example first"), localized("help.batch.setup")),
        (localized("Choose the batch inputs"), localized("help.batch.inputs")),
        (localized("Preview completed icons"), localized("help.batch.preview")),
        (localized("Save completed icons and retry the rest"), localized("help.batch.retry")),
      ]
    case .finder:
      return [
        (localized("Copy Icon"), Self.finderSteps(inEditor: true).joined(separator: "\n\n")),
        (localized("Restore Default App Icon…"), localized("help.finder.restoreDefault")),
        (localized("Restore Imported Icon…"), localized("help.finder.restoreImported")),
        (localized("Export a PNG for Finder"), localized("help.finder.export")),
        (localized("Copy the image and paste it in Get Info"), Self.finderSteps(inEditor: false).joined(separator: "\n\n")),
        (localized("Start from an App Icon ZIP"), localized("For an App Icon ZIP, unzip it, open the .icon in Icon Composer and export a PNG of the appearance you want. Then follow the steps above.")),
      ]
    }
  }
}
