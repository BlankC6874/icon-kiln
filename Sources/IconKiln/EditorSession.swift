import AppKit
import IconKilnCore
import SwiftUI
import UniformTypeIdentifiers

private actor PreviewRenderer {
  func render(_ project: IconProject, edge: Int) throws -> (png: Data, crop: [UUID: Bool]) {
    try Task.checkCancellation()
    var crop: [UUID: Bool] = [:]
    let png = try project.render(edge: edge, layeredPreview: project.template == .application) { crop[$0] = $1 }
    return (png, crop)
  }
}

@MainActor
final class EditorSession: ObservableObject {
  @Published private(set) var project = IconProject()
  private var savedProject = IconProject()
  var hasUnsavedChanges: Bool { project != savedProject }
  private(set) var documentID = UUID()
  @Published var selected: UUID?
  @Published private(set) var preview: Data?
  @Published private(set) var cropAvailability: [UUID: Bool] = [:]
  @Published private(set) var ready = false
  @Published private(set) var busy = false
  @Published var status = ""
  private var selectedStyles: [TemplateFamily: IconTemplate] = [:]
  private var classicFormat = ExportFormat.png
  var format: ExportFormat {
    get { project.exportFormat ?? .png }
    set { edit { $0.exportFormat = newValue } }
  }

  func template(for family: TemplateFamily) -> IconTemplate {
    selectedStyles[family] ?? family.styles[0]
  }

  func selectTemplate(_ template: IconTemplate) {
    edit { state in
      state.template = template
      if template == .application && state.exportFormat == nil {
        state.exportFormat = .composer
      } else if !state.availableFormats.contains(format) {
        state.exportFormat = classicFormat
      }
    }
  }
  @Published private(set) var revision = 0
  private var previous: [IconProject] = []
  private var next: [IconProject] = []
  private var gestureStart: IconProject?
  private let renderer = PreviewRenderer()
  private var rendering: Task<Void, Never>?
  var canUndo: Bool { !previous.isEmpty && !busy }
  var canRedo: Bool { !next.isEmpty && !busy }
  var layer: IconLayer? { project.layers.first { $0.id == selected } }

  func edit(_ change: (inout IconProject) -> Void) {
    var result = project
    change(&result)
    guard result != project else { return }
    do { try result.validated() } catch {
      status = error.localizedDescription
      return
    }
    if gestureStart == nil { remember(project) }
    next.removeAll()
    apply(result)
  }

  func editLayer(_ change: (inout IconLayer) -> Void) {
    guard let index = project.layers.firstIndex(where: { $0.id == selected }) else { return }
    edit { change(&$0.layers[index]) }
  }

  func groupEdits(_ active: Bool) {
    if active {
      gestureStart = project
    } else if let start = gestureStart {
      if start != project { remember(start) }
      gestureStart = nil
      objectWillChange.send()
    }
  }

  private func remember(_ state: IconProject) {
    previous.append(state)
    if previous.count > 12 { previous.removeFirst() }
  }

  func clear() {
    guard !busy else { return }
    previous.removeAll()
    next.removeAll()
    gestureStart = nil
    documentID = UUID()
    savedProject = IconProject()
    selectedStyles.removeAll()
    apply(savedProject)
    status = localized("Cleared the canvas and undo history.")
  }

  func undo() {
    guard canUndo, let state = previous.popLast() else { return }
    next.append(project)
    apply(state)
  }

  func redo() {
    guard canRedo, let state = next.popLast() else { return }
    remember(project)
    apply(state)
  }

  private func apply(_ state: IconProject) {
    if state.template != project.template { preview = nil }
    if state.template != project.template
      || state.layers.map(\.content) != project.layers.map(\.content)
    {
      cropAvailability = [:]
    }
    if let family = state.template.family { selectedStyles[family] = state.template }
    project = state
    if !format.layered { classicFormat = format }
    if !state.layers.contains(where: { $0.id == selected }) { selected = state.layers.last?.id }
    revision += 1
    let request = revision
    rendering?.cancel()
    ready = false
    status = ""
    guard !state.layers.isEmpty else {
      preview = nil
      return
    }
    let previewStatus = localized("Generating preview…")
    status = previewStatus
    let edge = format.previewEdge(pngSize: state.size)
    rendering = Task {
      do {
        let result = try await renderer.render(state, edge: edge)
        guard revision == request else { return }
        cropAvailability = result.crop
        preview = result.png
        ready = true
        if status == previewStatus { status = "" }
      } catch {
        if revision == request { status = error.localizedDescription }
      }
    }
  }

  func choose() {
    guard !busy else { return }
    let panel = NSOpenPanel()
    panel.allowedContentTypes = IconLayer.importTypes + [Self.projectType]
    panel.allowsMultipleSelection = true
    if panel.runModal() == .OK { load(panel.urls) }
  }

  static let projectType = UTType(
    exportedAs: "io.github.blankc6874.iconkiln.project", conformingTo: .data)

  func load(_ urls: [URL]) {
    guard !busy, !urls.isEmpty else { return }
    let openingProject = urls.contains { $0.pathExtension.lowercased() == "iconkiln" }
    guard !openingProject || urls.count == 1 else {
      status = localized("Open one project at a time.")
      return
    }
    guard openingProject || project.layers.count + urls.count <= IconProject.layerLimit else {
      status = localized("A project can contain up to 16 layers.")
      return
    }
    let original = project
    let fitAppIcons = AppIconImport.fitEnabled
    busy = true
    Task {
      defer { busy = false }
      do {
        let result = try await Task.detached {
          if openingProject { return try IconProject.open(urls[0]) }
          var result = original
          for url in urls {
            result.layers.append(try IconLayer.importing(url, fitAppIcons: fitAppIcons))
            try result.validated()
          }
          return result
        }.value
        if openingProject {
          documentID = UUID()
          savedProject = result
          // Reopening the same file can leave edit() with no change to apply.
          selectedStyles = result.template.family.map { [$0: result.template] } ?? [:]
        }
        edit { $0 = result }
        selected = result.layers.last?.id
      } catch { status = error.localizedDescription }
    }
  }

  func selectRelative(_ direction: Int) {
    guard !busy, !project.layers.isEmpty else { return }
    let current = project.layers.firstIndex { $0.id == selected } ?? 0
    selected = project.layers[min(project.layers.count - 1, max(0, current + direction))].id
  }

  func deleteSelectedLayer() {
    guard !busy, let selected else { return }
    edit { $0.layers.removeAll { $0.id == selected } }
  }

  func move(_ delta: Int) {
    guard let i = project.layers.firstIndex(where: { $0.id == selected }),
      project.layers.indices.contains(i + delta)
    else { return }
    edit { $0.layers.swapAt(i, i + delta) }
  }

  private static let resumeArgument = "--resume-saved-project"

  init() {
    let arguments = CommandLine.arguments.dropFirst()
    if arguments.count == 2, arguments.first == Self.resumeArgument, let path = arguments.last,
      URL(fileURLWithPath: path).pathExtension.lowercased() == "iconkiln" {
      load([URL(fileURLWithPath: path)])
    }
  }

  func relaunch(opening project: URL?, onFailure: @escaping (Error) -> Void) {
    guard !busy else { return }
    busy = true
    let configuration = NSWorkspace.OpenConfiguration()
    configuration.createsNewApplicationInstance = true
    if let project { configuration.arguments = [Self.resumeArgument, project.path] }
    Task {
      do {
        _ = try await NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: configuration)
        NSApp.terminate(nil)
      } catch {
        busy = false
        onFailure(error)
      }
    }
  }

  func saveProject() {
    saveProjectThen { _ in }
  }

  func saveProjectThen(_ onSaved: @escaping (URL) -> Void) {
    guard !busy else { return }
    let panel = NSSavePanel()
    panel.allowedContentTypes = [Self.projectType]
    panel.nameFieldStringValue = "Icon.iconkiln"
    guard panel.runModal() == .OK, let url = panel.url else { return }
    saveProject(to: url, onSaved: onSaved)
  }

  func saveProject(to url: URL, onSaved: @escaping (URL) -> Void) {
    guard !busy else { return }
    let document = documentID
    let snapshot = project
    write(to: url, onSaved: { savedURL in
      guard self.documentID == document else { return }
      self.savedProject = snapshot
      if self.project == snapshot { onSaved(savedURL) }
    }) { try snapshot.save(to: url) }
  }

  func export(applePreview: AppleIconPreview?) {
    guard !busy, ready, let preview else { return }
    guard project.template != .application || format.layered || applePreview != nil else { return }
    let snapshot = project
    let format = format
    let panel = NSSavePanel()
    panel.allowedContentTypes = [UTType(filenameExtension: format.suffix) ?? .data]
    switch format {
    case .png: panel.nameFieldStringValue = "icon-\(snapshot.size).png"
    case .icns: panel.nameFieldStringValue = "icon.icns"
    case .iconset: panel.nameFieldStringValue = "iconset.zip"
    case .composer: panel.nameFieldStringValue = "app-icon.zip"
    case .materials: panel.nameFieldStringValue = "icon-layers.zip"
    }
    guard panel.runModal() == .OK, let url = panel.url else { return }
    write(to: url) { try format.write(project: snapshot, preview: preview, applePreview: applePreview, to: url) }
  }

  private func write(to url: URL, onSaved: ((URL) -> Void)? = nil, operation: @escaping @Sendable () throws -> Void) {
    busy = true
    Task {
      do {
        try await Task.detached(operation: operation).value
        busy = false
        status = localized("Saved \(url.lastPathComponent)")
        onSaved?(url)
      } catch {
        busy = false
        status = error.localizedDescription
      }
    }
  }
}
