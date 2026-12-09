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
      case .waiting: return "等待"
      case .working: return "正在处理"
      case .success: return "已完成"
      case .failed(let reason): return "失败 · " + reason
      case .cancelled: return "已取消"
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
    var id: UUID { input.id }
  }

  let template: IconProject
  let format: ExportFormat
  @Published private(set) var rows: [Row] = []
  @Published private(set) var running = false
  @Published private(set) var message = ""
  @Published private(set) var saving = false
  private var task: Task<Void, Never>?
  private var files: BatchFiles?
  private var bytes = 0
  var successes: Int { rows.filter { $0.state == .success }.count }

  init(template: IconProject, format: ExportFormat) {
    self.template = template
    self.format = format
  }

  func choose() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = IconLayer.importTypes
    panel.allowsMultipleSelection = true
    guard panel.runModal() == .OK else { return }
    do {
      let entries = try BatchInput.plan(panel.urls, format: format)
      files = try BatchFiles()
      rows = entries.map { Row(input: $0) }
      bytes = 0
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
        let worker = Task.detached { [template, format] in
          try input.write(template: template, format: format, to: files.directory)
        }
        let output = files.directory.appendingPathComponent(input.filename)
        do {
          let size = try await withTaskCancellationHandler(
            operation: { try await worker.value },
            onCancel: { worker.cancel() })
          try Task.checkCancellation()
          guard size <= BatchFiles.byteLimit - bytes else {
            throw EditorError.message("本批成品总计限 256 MiB，请分批处理。")
          }
          bytes += size
          rows[i].state = .success
        } catch {
          try? FileManager.default.removeItem(at: output)
          rows[i].state = Task.isCancelled ? .cancelled : .failed(error.localizedDescription)
        }
      }
      running = false
      message = "完成 \(successes) / \(rows.count)"
      if rows.contains(where: {
        if case .failed = $0.state { return true }
        return false
      }) {
        message += " · 可修正原文件后重试"
      } else if rows.contains(where: { $0.state == .cancelled }) {
        message += " · 可重试已取消项"
      }
      task = nil
      if NSWorkspace.shared.isVoiceOverEnabled, let window = NSApp.keyWindow {
        NSAccessibility.post(
          element: window, notification: .announcementRequested,
          userInfo: [
            .announcement: message, .priority: NSAccessibilityPriorityLevel.medium.rawValue,
          ])
      }
    }
  }

  func save() {
    guard !running, !saving, successes > 0, let files else { return }
    let panel = NSSavePanel()
    panel.allowedContentTypes = [.zip]
    panel.nameFieldStringValue = "icons.zip"
    guard panel.runModal() == .OK, let url = panel.url else { return }
    saving = true
    Task {
      defer { saving = false }
      do {
        try await Task.detached { try files.save(to: url) }.value
        message = "已保存 \(url.lastPathComponent) · \(successes) 项"
      } catch { message = error.localizedDescription }
    }
  }
}
