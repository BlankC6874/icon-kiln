import AppKit
import IconKilnCore
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class BatchSession: ObservableObject {
  enum State: Equatable {
    case waiting, working, success
    case failed(String)
    case cancelled
    var label: String {
      switch self {
      case .waiting: return localized("Waiting")
      case .working: return localized("Processing")
      case .success: return localized("Completed")
      case .failed(let reason): return localized("Failed · ") + reason
      case .cancelled: return localized("Cancelled")
      }
    }
    var canRetry: Bool {
      switch self {
      case .failed, .cancelled: return true
      default: return false
      }
    }
  }
  struct Row: Identifiable {
    let input: BatchInput
    var state = State.waiting
    var thumbnail: Data?
    var id: UUID { input.id }
  }

  let template: IconProject
  let format: ExportFormat
  let suggestedFilename: String
  @Published private(set) var rows: [Row] = []
  @Published private(set) var running = false
  @Published private(set) var message = "" {
    didSet { exportedURL = nil }
  }
  private(set) var exportedURL: URL?
  @Published private(set) var saving = false
  private var task: Task<Void, Never>?
  private var files: BatchFiles?
  private var fitAppIcons = true
  private var bytes = 0
  // A successful row stays in this batch through cancellation and retries.
  private var savedSuccesses = 0
  var successes: Int { rows.filter { $0.state == .success }.count }
  var hasUnsavedResults: Bool { successes > savedSuccesses }

  var templateDescription: String {
    if let family = template.template.family, family == .document || family == .storage {
      return family.title + " · " + template.template.title
    }
    guard template.template.family == .folder else { return template.template.title }
    let layout: String
    switch template.template {
    case .finderBadge: layout = localized("Badge")
    case .finderTinted: layout = localized("Tinted")
    case .finderCover: layout = localized("Cover")
    default: return template.template.title
    }
    return localized("Folder") + " · " + layout
  }

  var formatDescription: String {
    switch format {
    case .png: return localized("PNG · \(template.size) px")
    case .icns, .iconset: return localized("\(format.title) · 10 images (16–1024 px)")
    case .composer, .materials: return localized("\(format.title) · 1024 × 1024 px canvas")
    }
  }

  struct Target: Identifiable {
    let id: UUID
    let title: String
  }

  // This selection belongs to the next input panel. Rows retain their own
  // identity even if the next selection changes or the panel is cancelled.
  @Published var replacementID: UUID?
  let targets: [Target]

  var replacementDescription: String {
    if template.batchRequiresUnlock {
      return localized("Unlock a visible image layer before choosing inputs.")
    }
    let current = rows.first?.input.replacementID ?? replacementID
    return targets.first { $0.id == current }?.title
      ?? localized("None. Each image becomes a new bottom layer.")
  }

  func adjacentSuccess(to id: UUID, step: Int) -> Row? {
    let completed = rows.filter { $0.state == .success }
    guard let index = completed.firstIndex(where: { $0.id == id }),
      completed.indices.contains(index + step) else { return nil }
    return completed[index + step]
  }

  init(template: IconProject, format: ExportFormat, projectURL: URL? = nil) {
    self.template = template
    self.format = format
    suggestedFilename = ExportNames(project: template, projectURL: projectURL).batch
    let candidates = template.layers.reversed().enumerated().compactMap { offset, layer -> Target? in
      guard layer.canReplaceInBatch else { return nil }
      return Target(id: layer.id, title: "\(offset + 1) · \(layer.name)")
    }
    targets = candidates
    replacementID = candidates.last?.id
  }

  func choose() {
    guard !running, !saving, !template.batchRequiresUnlock else { return }
    let panel = NSOpenPanel()
    panel.allowedContentTypes = IconLayer.importTypes
    panel.allowsMultipleSelection = true
    guard panel.runModal() == .OK else { return }
    begin(with: panel.urls)
  }

  func begin(with urls: [URL]) {
    guard !running, !saving, !template.batchRequiresUnlock else { return }
    do {
      let entries = try BatchInput.plan(urls, format: format, replacementID: replacementID)
      files = try BatchFiles()
      fitAppIcons = AppIconImport.fitEnabled
      rows = entries.map { Row(input: $0) }
      bytes = 0
      savedSuccesses = 0
      start()
    } catch { message = error.localizedDescription }
  }

  func retry(_ id: UUID? = nil) {
    guard !running, !saving else { return }
    for i in rows.indices where rows[i].state.canRetry && (id == nil || id == rows[i].id) {
      rows[i].state = .waiting
    }
    start()
  }

  func cancel() { task?.cancel() }

  // A later batch may reuse a filename. Only retrieve results by their unique row ID.
  func preview(for id: UUID) async -> Data? {
    guard let files, let row = rows.first(where: { $0.id == id }), row.state == .success else { return nil }
    let data = await Task.detached(priority: .userInitiated) { [format] in
      try? files.preview(for: row.input, format: format)
    }.value
    guard !Task.isCancelled, self.files === files else { return nil }
    return data
  }


  private func start() {
    guard let files, !running, !saving else { return }
    running = true
    message = ""
    task = Task {
      for i in rows.indices where rows[i].state == .waiting {
        if Task.isCancelled {
          rows[i].state = .cancelled
          continue
        }
        rows[i].state = .working
        let input = rows[i].input
        let remainingBytes = BatchFiles.byteLimit - bytes
        let worker = Task.detached { [template, format, fitAppIcons] in
          try await input.writeWithPreview(
            template: template, format: format, to: files, fitAppIcons: fitAppIcons,
            remainingBytes: remainingBytes)
        }
        do {
          let output = try await withTaskCancellationHandler(
            operation: { try await worker.value },
            onCancel: { worker.cancel() })
          // Cancellation after publication only applies to the remaining rows.
          bytes += output.bytes
          rows[i].thumbnail = output.thumbnail
          rows[i].state = .success
        } catch {
          rows[i].state = Task.isCancelled ? .cancelled : .failed(error.localizedDescription)
        }
      }
      running = false
      message = localized("Completed \(successes) of \(rows.count)")
      if rows.contains(where: {
        if case .failed = $0.state { return true }
        return false
      }) {
        message += localized(" · Fix the source files and retry")
      } else if rows.contains(where: { $0.state == .cancelled }) {
        message += localized(" · Cancelled items can be retried")
      } else if hasUnsavedResults {
        message += localized(" · Click Save ZIP… to save the icons")
      }
      task = nil
      if NSWorkspace.shared.isVoiceOverEnabled, let window = NSApp?.keyWindow {
        NSAccessibility.post(
          element: window, notification: .announcementRequested,
          userInfo: [
            .announcement: message, .priority: NSAccessibilityPriorityLevel.medium.rawValue,
          ])
      }
    }
  }

  func save(then onSaved: (() -> Void)? = nil) {
    guard !running, !saving, successes > 0 else { return }
    let panel = NSSavePanel()
    panel.allowedContentTypes = [.zip]
    panel.nameFieldStringValue = suggestedFilename
    guard panel.runModal() == .OK, let url = panel.url else { return }
    save(to: url, then: onSaved)
  }

  func exportUnavailable() {
    message = localized("The exported file is no longer at the saved location.")
  }

  func save(to url: URL, then onSaved: (() -> Void)? = nil) {
    guard !running, !saving, successes > 0, let files else { return }
    saving = true
    Task {
      do {
        try await Task.detached { try files.save(to: url) }.value
        savedSuccesses = successes
        message = localized("Saved \(url.lastPathComponent) · \(successes) items")
        exportedURL = url
        saving = false
        onSaved?()
      } catch {
        saving = false
        message = error.localizedDescription
      }
    }
  }
}
