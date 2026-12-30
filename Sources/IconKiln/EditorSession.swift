import AppKit
import IconKilnCore
import SwiftUI
import UniformTypeIdentifiers

extension IconProject {
  var visibleLayerIDs: Set<UUID> { Set(layers.filter(\.isVisible).map(\.id)) }
}

private actor PreviewRenderer {
  func render(_ project: IconProject, edge: Int) throws -> (png: Data, crop: [UUID: Bool], center: CGPoint) {
    try Task.checkCancellation()
    var crop: [UUID: Bool] = [:]
    var center = CGPoint(x: 0.5, y: 0.5)
    let png = try project.render(edge: edge, layeredPreview: project.template == .application,
      cropAvailability: { crop[$0] = $1 },
      layerFrame: { frame in
        // Convert the renderer’s bottom-left origin to a normalized screen position.
        center = CGPoint(x: frame.midX / 1024, y: 1 - frame.midY / 1024)
      })
    return (png, crop, center)
  }
}

@MainActor
final class EditorSession: ObservableObject {
  @Published private(set) var project = IconProject()
  @Published private(set) var projectURL: URL?
  var ios: IOSOptions {
    get { project.ios }
    set { edit { $0.ios = newValue } }
  }
  var targetsIOS: Bool { project.template == .application && ios.enabled }
  var exportNames: ExportNames { ExportNames(project: project, projectURL: projectURL) }
  @Published var recentProjects: RecentProjects
  private var savedProject = IconProject()
  var hasUnsavedChanges: Bool { project != savedProject }
  var hasProjectContent: Bool { !project.layers.isEmpty || !project.appIconBackups.isEmpty }
  // Choosing a template on a new canvas does not create a document. Deleting
  // the last layer of a real document still leaves work the user can recover.
  var needsSaveConfirmation: Bool {
    hasUnsavedChanges && (hasProjectContent || !savedProject.layers.isEmpty || !savedProject.appIconBackups.isEmpty
      || previous.contains { !$0.project.layers.isEmpty })
  }
  private(set) var restarting = false
  struct ProjectRequest {
    let url: URL
    let revision: Int
  }
  @Published var pendingProject: ProjectRequest?
  enum Departure { case close, quit }
  enum Decision { case save, discard, cancel }

  private let decision: (Departure) -> Decision

  private static func askBeforeLeaving(_ reason: Departure) -> Decision {
    let alert = NSAlert()
    switch reason {
    case .close: alert.messageText = localized("Save your changes before closing the window?")
    case .quit: alert.messageText = localized("Save your changes before quitting Icon Kiln?")
    }
    alert.informativeText = localized("Save a project to keep your layers and settings. Unsaved changes will be lost.")
    alert.addButton(withTitle: localized("Save Project…"))
    alert.addButton(withTitle: localized("Discard Changes")).hasDestructiveAction = true
    alert.addButton(withTitle: localized("Cancel")).keyEquivalent = "\u{1b}"
    switch alert.runModal() {
    case .alertFirstButtonReturn: return .save
    case .alertSecondButtonReturn: return .discard
    default: return .cancel
    }
  }

  // AppKit must cancel the original close/quit while the asynchronous write
  // runs. Retry only after a successful save of this exact document snapshot.
  func canLeave(_ reason: Departure, afterSave: @escaping () -> Void) -> Bool {
    guard !busy else { return false }
    guard needsSaveConfirmation else { return true }
    switch decision(reason) {
    case .cancel: return false
    case .discard: return true
    case .save:
      saveProjectThen { _ in afterSave() }
      return false
    }
  }
  private(set) var documentID = UUID()
  @Published var selected: UUID?
  private(set) var layerCenter = CGPoint(x: 0.5, y: 0.5)
  @Published private(set) var preview: Data?
  @Published private(set) var cropAvailability: [UUID: Bool] = [:]
  @Published private(set) var ready = false
  @Published private(set) var busy = false
  @Published var status = "" {
    didSet { exportedURL = nil }
  }
  private(set) var exportedURL: URL?
  private var selectedStyles: [TemplateFamily: IconTemplate] = [:]
  private var classicFormat = ExportFormat.png
  var format: ExportFormat {
    get { project.exportFormat ?? .png }
    set { edit { $0.exportFormat = newValue } }
  }

  // SwiftUI lays out in points. At 1× each PNG pixel occupies one display pixel.
  func fixedPNGPreviewEdge(displayScale: CGFloat, enabled: Bool) -> CGFloat? {
    guard enabled, displayScale > 0, displayScale.isFinite else { return nil }
    if targetsIOS {
      // The iOS PNG is always 1024 px, independent of the last Mac format and size.
      return ios.format == .png ? CGFloat(IconProject.canvasEdge) / displayScale : nil
    }
    return format == .png ? CGFloat(project.size) / displayScale : nil
  }

  // Mac application icons alone have a Finder margin. Compute its rounding in
  // output pixels before converting the editable face to screen points.
  func layerDragEdge(canvasEdge: CGFloat) -> CGFloat {
    guard project.template == .application, !targetsIOS else { return canvasEdge }
    let pixels = format.previewEdge(pngSize: project.size)
    return canvasEdge * CGFloat(AppleIconPreview.faceEdge(at: pixels)) / CGFloat(pixels)
  }

  func template(for family: TemplateFamily) -> IconTemplate {
    selectedStyles[family] ?? family.styles[0]
  }

  func selectTemplate(_ template: IconTemplate) {
    edit { state in
      state.template = template
      if template == .adaptiveDocument && state.exportFormat == nil {
        state.exportFormat = .icns
      } else if template == .application && state.exportFormat == nil {
        state.exportFormat = .composer
      } else if !state.availableFormats.contains(format) {
        state.exportFormat = classicFormat
      }
    }
  }
  func setDocumentExtension(_ value: String) {
    edit { $0.documentExtension = value }
  }

  @Published private(set) var revision = 0
  private typealias HistoryEntry = (project: IconProject, selected: UUID?)
  private var previous: [HistoryEntry] = []
  private var next: [HistoryEntry] = []
  private var gestureStart: IconProject?
  private let renderer = PreviewRenderer()
  private var rendering: Task<Void, Never>?
  var canUndo: Bool { !previous.isEmpty && !busy }
  var canRedo: Bool { !next.isEmpty && !busy }
  var layer: IconLayer? { project.layers.first { $0.id == selected } }
  var canEditLayer: Bool { !busy && layer?.isLocked == false }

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

  private func editableIndex(of id: UUID?) -> Int? {
    project.layers.firstIndex { $0.id == id && !$0.isLocked }
  }

  func editLayer(_ change: (inout IconLayer) -> Void) {
    guard let index = editableIndex(of: selected) else { return }
    edit { change(&$0.layers[index]) }
  }

  func toggleLock(of id: UUID) {
    guard !busy, let index = project.layers.firstIndex(where: { $0.id == id }) else { return }
    edit { $0.layers[index].isLocked.toggle() }
  }

  func toggleVisibility(of id: UUID) {
    guard !busy, let index = editableIndex(of: id) else { return }
    edit { $0.layers[index].isVisible.toggle() }
  }

  var canDuplicate: Bool { !busy && layer != nil && project.layers.count < IconProject.layerLimit }

  func duplicateSelectedLayer() {
    guard canDuplicate, let index = project.layers.firstIndex(where: { $0.id == selected }) else { return }
    var copy = project.layers[index].duplicated()
    let name = localized("\(copy.name) copy")
    if name.utf8.count <= 1024 { copy.name = name }
    edit { $0.layers.insert(copy, at: index + 1) }
    if project.layers.contains(where: { $0.id == copy.id }) { selected = copy.id }
  }

  static func layerName(_ draft: String) -> String? {
    let name = draft.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !name.isEmpty, name.utf8.count <= 1024, !name.contains(where: \.isNewline) else { return nil }
    return name
  }

  func rename(_ id: UUID, to draft: String) {
    guard !busy, let name = Self.layerName(draft), let index = editableIndex(of: id) else { return }
    edit { $0.layers[index].name = name }
  }

  var canResetTransform: Bool {
    guard !busy, let layer, !layer.isLocked else { return false }
    return layer.scale != 1 || layer.x != 0 || layer.y != 0
  }

  func resetTransform() {
    guard canResetTransform else { return }
    editLayer {
      $0.scale = 1
      $0.x = 0
      $0.y = 0
    }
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
    previous.append((state, selected))
    if previous.count > 12 { previous.removeFirst() }
  }

  func clear() {
    guard !busy else { return }
    replaceDocument(with: IconProject())
    status = localized("Cleared the canvas and undo history.")
  }

  private func replaceDocument(with document: IconProject, at url: URL? = nil) {
    previous.removeAll()
    next.removeAll()
    gestureStart = nil
    documentID = UUID()
    savedProject = document
    projectURL = url
    if let url { recentProjects.record(url) }
    selectedStyles = [:]
    classicFormat = .png
    preview = nil
    cropAvailability = [:]
    selected = document.layers.last?.id
    apply(document)
  }

  func undo() {
    guard canUndo, let state = previous.popLast() else { return }
    next.append((project, selected))
    selected = state.selected
    apply(state.project)
  }

  func redo() {
    guard canRedo, let state = next.popLast() else { return }
    remember(project)
    selected = state.selected
    apply(state.project)
  }

  private func apply(_ state: IconProject) {
    // The platform-specific renderers track their own requests. Reuse the
    // base artwork while changing only iOS options, including during undo.
    if ready, preview != nil, state.ios != project.ios {
      var optionsOnly = project
      optionsOnly.ios = state.ios
      if optionsOnly == state {
        pendingProject = nil
        project = state
        revision += 1
        status = ""
        return
      }
    }
    if state.template != project.template || state.visibleLayerIDs != project.visibleLayerIDs { preview = nil }
    if state.template != project.template
      || state.layers.map(\.content) != project.layers.map(\.content)
      || state.layers.map(\.trimmedBounds) != project.layers.map(\.trimmedBounds)
    {
      cropAvailability = [:]
    }
    if let family = state.template.family { selectedStyles[family] = state.template }
    pendingProject = nil
    project = state
    if !format.layered { classicFormat = format }
    if !state.layers.contains(where: { $0.id == selected }) { selected = state.layers.last?.id }
    revision += 1
    let request = revision
    rendering?.cancel()
    ready = false
    status = ""
    guard state.hasVisibleLayers else {
      preview = nil
      cropAvailability = [:]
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
        layerCenter = result.center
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

  var selectedImageIndex: Int? {
    guard let index = editableIndex(of: selected),
      case .image = project.layers[index].content
    else { return nil }
    return index
  }

  func toggleTransparencyTrim() {
    guard !busy, let layer, !layer.isLocked, layer.canTrimTransparency else { return }
    if layer.trimmedBounds != nil {
      editLayer { $0.restoreBounds() }
      return
    }
    let expected = revision
    busy = true
    Task {
      defer { busy = false }
      do {
        let result = try await Task.detached {
          var updated = layer
          try updated.trimTransparency()
          return updated
        }.value
        guard revision == expected, selected == layer.id else { return }
        if result.trimmedBounds == nil {
          status = localized("No transparent margins to trim. The original bounds are unchanged.")
        } else {
          editLayer { $0 = result }
        }
      } catch {
        if revision == expected { status = error.localizedDescription }
      }
    }
  }

  func chooseReplacement() {
    guard !busy, let index = selectedImageIndex else { return }
    let expected = revision
    let panel = NSOpenPanel()
    panel.allowedContentTypes = IconLayer.importTypes
    panel.prompt = localized("Replace")
    panel.message = localized("Replace the artwork and keep this layer’s settings.")
    guard panel.runModal() == .OK, let url = panel.url, expected == revision,
      selectedImageIndex == index else { return }
    replaceSelectedImage(with: url)
  }

  // The project supplies an image, never a destination. Restoring is a Finder
  // operation and must not add a canvas edit or mark the document as saved.
  func restoreAppIcon(backup: AppIconBackup?) {
    guard !busy, pendingProject == nil else { return }
    if let backup, !project.appIconBackups.contains(backup) { return }
    let expected = revision
    busy = true
    defer { busy = false }
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.applicationBundle]
    panel.resolvesAliases = false
    panel.prompt = localized("Choose")
    panel.message = backup.map { localized("Choose the app for the icon saved from \($0.name).") }
      ?? localized("Choose an app to remove its custom Finder icon.")
    guard panel.runModal() == .OK, let url = panel.url, expected == revision else { return }
    do {
      let restoration = try AppIconRestoration(target: url, backup: backup)
      guard confirmRestoration(target: restoration.target, backup: backup), expected == revision else { return }
      try restoration.apply()
      status = localized("Restored the icon for \(url.lastPathComponent).")
    } catch {
      let alert = NSAlert()
      alert.messageText = localized("Could not restore the app icon.")
      alert.informativeText = error.localizedDescription
      alert.runModal()
    }
  }

  private func confirmRestoration(target: URL, backup: AppIconBackup?) -> Bool {
    let alert = NSAlert()
    alert.alertStyle = .warning
    var details = [target.path]
    if let backup {
      alert.messageText = localized("Restore the imported icon for \(target.lastPathComponent)?")
      alert.icon = NSImage(data: backup.png)
      details.append([backup.name, backup.version, backup.bundleIdentifier].compactMap { $0 }.joined(separator: " · "))
      if backup.wasCustom == true { details.append(localized("This app had a custom icon when imported.")) }
      if backup.bundleIdentifier == nil { details.append(localized("No bundle ID is available. Verify the app name and path.")) }
      details.append(localized("restore.confirmImported"))
    } else {
      alert.messageText = localized("Restore the default icon for \(target.lastPathComponent)?")
      details.append(localized("restore.confirmDefault"))
    }
    alert.informativeText = details.joined(separator: "\n\n")
    let cancel = alert.addButton(withTitle: localized("Cancel"))
    let restore = alert.addButton(withTitle: localized("Restore"))
    restore.hasDestructiveAction = true
    // Installing a default button assigns Return to it, replacing Escape.
    // Leave Restore without a shortcut and bind Escape after window setup.
    alert.window.defaultButtonCell = nil
    restore.keyEquivalent = ""
    cancel.keyEquivalent = "\u{1b}"
    return alert.runModal() == .alertSecondButtonReturn
  }

  func replaceSelectedImage(with url: URL) {
    guard !busy, let index = selectedImageIndex else { return }
    importFiles(.replace(index, url))
  }

  static let projectType = UTType(
    exportedAs: "io.github.blankc6874.iconkiln.project", conformingTo: .data)

  func openFromFinder(_ urls: [URL], blockedByPanel: Bool = false) {
    guard !busy, pendingProject == nil, !blockedByPanel else {
      status = localized("Finish the current action, then open the project again.")
      return
    }
    guard urls.count == 1, urls[0].isFileURL, urls[0].pathExtension.lowercased() == "iconkiln" else {
      status = localized("Open one project at a time.")
      return
    }
    load(urls)
  }

  func openRecentProject(_ url: URL) {
    guard pendingProject == nil, recentProjects.urls.contains(url) else { return }
    load([url])
  }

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
    // Return control to Finder before presenting the project replacement sheet.
    if openingProject && needsSaveConfirmation {
      pendingProject = ProjectRequest(url: urls[0], revision: revision)
      return
    }
    importFiles(openingProject ? .project(urls[0]) : .add(urls))
  }

  func confirmOpen(_ request: ProjectRequest, decision: Decision) {
    guard !busy, request.revision == revision else { return }
    pendingProject = nil
    let url = request.url
    switch decision {
    case .cancel: return
    case .discard: importFiles(.project(url))
    case .save: saveProjectThen { _ in self.load([url]) }
    }
  }

  func pasteImage(from board: NSPasteboard = .general) {
    guard !busy, pendingProject == nil else { return }
    guard project.layers.count < IconProject.layerLimit else {
      status = localized("A project can contain up to 16 layers.")
      return
    }
    let types: [NSPasteboard.PasteboardType] = [
      .png, .init(UTType.jpeg.identifier), .init(UTType.svg.identifier), .tiff,
    ]
    guard let type = board.availableType(from: types), let data = board.data(forType: type) else {
      status = localized("Copy a PNG, JPEG, static SVG or TIFF image, then paste again.")
      return
    }
    importFiles(.paste(data, isTIFF: type == .tiff))
  }

  private enum ImportAction: Sendable {
    case paste(Data, isTIFF: Bool)
    case project(URL)
    case add([URL])
    case replace(Int, URL)
  }

  private func importFiles(_ action: ImportAction) {
    let original = project
    let sourceID = documentID
    let sourceRevision = revision
    let fitAppIcons = AppIconImport.fitEnabled
    busy = true
    Task {
      defer { busy = false }
      do {
        let result = try await Task.detached {
          var result = original
          switch action {
          case .project(let url):
            return try IconProject.open(url)
          case .paste(let data, let isTIFF):
            result.layers.append(try IconLayer.pasted(data, isTIFF: isTIFF))
            try result.validated()
          case .add(let urls):
            for url in urls {
              try result.importArtwork(from: url, fitAppIcons: fitAppIcons)
            }
          case .replace(let index, let url):
            try result.importArtwork(from: url, replacing: index, fitAppIcons: fitAppIcons)
          }
          return result
        }.value
        guard documentID == sourceID, revision == sourceRevision else { return }
        if case .project(let url) = action {
          replaceDocument(with: result, at: url)
        } else {
          edit { $0 = result }
          if case .replace = action { return }
          selected = result.layers.last?.id
        }
      } catch {
        guard documentID == sourceID, revision == sourceRevision else { return }
        if case .project(let url) = action, recentProjects.urls.contains(url.standardized),
          let failure = error as? CocoaError, [.fileNoSuchFile, .fileReadNoSuchFile].contains(failure.code)
        {
          recentProjects.remove(url)
          status = localized("Could not find \(url.lastPathComponent). Open the project from its new location.")
          return
        }
        status = error.localizedDescription
      }
    }
  }

  func selectRelative(_ direction: Int) {
    guard !busy, !project.layers.isEmpty else { return }
    let current = project.layers.firstIndex { $0.id == selected } ?? 0
    selected = project.layers[min(project.layers.count - 1, max(0, current + direction))].id
  }

  func deleteSelectedLayer() {
    guard !busy, let index = editableIndex(of: selected) else { return }
    edit { $0.layers.remove(at: index) }
  }

  // Reordering must not push a locked row out of its position, even when
  // dragging an unlocked row across several others.
  private func canMove(from source: Int, to destination: Int) -> Bool {
    guard !busy, pendingProject == nil, source != destination,
      project.layers.indices.contains(destination) else { return false }
    let range = min(source, destination)...max(source, destination)
    return !project.layers[range].contains(where: \.isLocked)
  }

  func canMove(_ delta: Int) -> Bool {
    guard let index = editableIndex(of: selected) else { return false }
    return canMove(from: index, to: index + delta)
  }

  func move(_ delta: Int) {
    guard let index = editableIndex(of: selected), canMove(from: index, to: index + delta) else { return }
    edit { $0.layers.swapAt(index, index + delta) }
  }

  func move(_ drag: LayerDrag, onto target: UUID) {
    guard drag.document == documentID, drag.revision == revision,
      let source = project.layers.firstIndex(where: { $0.id == drag.layer }),
      let destination = project.layers.firstIndex(where: { $0.id == target }),
      canMove(from: source, to: destination)
    else { return }
    // The inspector shows the stack in reverse. The target's original index puts
    // the dragged layer in that same visible row, in either direction.
    edit { project in
      let layer = project.layers.remove(at: source)
      project.layers.insert(layer, at: destination)
    }
    selected = drag.layer
  }

  private static let resumeArgument = "--resume-saved-project"

  init(recentDefaults: UserDefaults? = nil, decision: ((Departure) -> Decision)? = nil) {
    self.decision = decision ?? Self.askBeforeLeaving
    recentProjects = RecentProjects(defaults: recentDefaults)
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
        restarting = true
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
    panel.nameFieldStringValue = exportNames.project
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
      self.projectURL = savedURL
      self.recentProjects.record(savedURL)
      if self.project == snapshot { onSaved(savedURL) }
    }) { try snapshot.save(to: url) }
  }

  // A focused menu command can outlive the SwiftUI view that created it.
  func canExport(revision expected: Int, appleReady: Bool) -> Bool {
    !targetsIOS && !busy && ready && revision == expected && preview != nil
      && (project.template != .application || format.layered || appleReady)
  }

  func canCopyIcon(revision expected: Int, appleReady: Bool) -> Bool {
    // Even when exporting a layered archive, Finder needs a finished static image.
    canExport(revision: expected, appleReady: appleReady)
      && (project.template != .application || appleReady)
  }

  func copyIcon(revision expected: Int, applePreview: AppleIconPreview?, to board: NSPasteboard = .general) {
    guard canCopyIcon(revision: expected, appleReady: applePreview?.isIOS == false) else { return }
    let snapshot = project
    let changeCount = board.changeCount
    let fullSize = format.previewEdge(pngSize: snapshot.size) == IconProject.canvasEdge
    let cached = snapshot.template == .application ? applePreview?.png : (fullSize ? preview : nil)
    busy = true
    Task {
      defer { busy = false }
      do {
        let (png, tiff) = try await Task.detached {
          let image = try cached ?? snapshot.render(edge: IconProject.canvasEdge)
          guard let tiff = NSBitmapImageRep(data: image)?.tiffRepresentation else { throw PNGError.renderFailed }
          return (image, tiff)
        }.value
        guard revision == expected else { return }
        let item = NSPasteboardItem()
        guard item.setData(png, forType: .png), item.setData(tiff, forType: .tiff),
          board.changeCount == changeCount
        else { throw EditorError.message(localized("Could not copy the icon. Try again.")) }
        board.clearContents()
        guard board.writeObjects([item]) else {
          throw EditorError.message(localized("Could not copy the icon. Try again."))
        }
        status = snapshot.template == .adaptiveDocument
          ? localized("adaptive.copied")
          : localized("Copied. In Finder, press ⌘I, click the icon, then ⌘V.")
      } catch {
        if revision == expected { status = error.localizedDescription }
      }
    }
  }

  func export(revision expected: Int, applePreview: AppleIconPreview?) {
    guard canExport(revision: expected, appleReady: applePreview?.isIOS == false) else { return }
    let panel = NSSavePanel()
    panel.allowedContentTypes = [UTType(filenameExtension: format.suffix) ?? .data]
    panel.nameFieldStringValue = exportNames.export(format)
    if project.template == .adaptiveDocument {
      panel.message = HelpTopic.documentExportNote(format)
    }
    guard panel.runModal() == .OK, let url = panel.url else { return }
    export(to: url, revision: expected, applePreview: applePreview)
  }

  func export(to url: URL, revision expected: Int, applePreview: AppleIconPreview?) {
    guard canExport(revision: expected, appleReady: applePreview?.isIOS == false), let preview else { return }
    let snapshot = project
    let format = format
    write(to: url, onSaved: { savedURL in
      if self.revision == expected { self.exportedURL = savedURL }
    }) {
      try format.write(project: snapshot, preview: preview, applePreview: applePreview, to: url)
    }
  }

  func canExportIOS(_ request: IOSExportRequest, apple: AppleIconPreview?, asset: Data?) -> Bool {
    guard targetsIOS, ready, !busy, pendingProject == nil, project.hasVisibleLayers,
      request.revision == revision, request.options == ios else { return false }
    return ios.format == .composer || (apple?.isIOS == true && asset != nil)
  }

  func exportIOS(_ request: IOSExportRequest, apple: AppleIconPreview?, asset: Data?) {
    guard canExportIOS(request, apple: apple, asset: asset) else { return }
    let panel = NSSavePanel()
    panel.allowedContentTypes = [ios.format == .png ? .png : .zip]
    panel.nameFieldStringValue = exportNames.ios(ios.format)
    panel.message = ios.format.note
    guard panel.runModal() == .OK, let url = panel.url else { return }
    exportIOS(request, apple: apple, asset: asset, to: url)
  }

  func exportIOS(_ request: IOSExportRequest, apple: AppleIconPreview?, asset: Data?, to url: URL) {
    guard canExportIOS(request, apple: apple, asset: asset) else { return }
    let snapshot = project
    write(to: url, onSaved: { savedURL in
      if self.revision == request.revision, self.ios == request.options { self.exportedURL = savedURL }
    }) {
      switch request.options.format {
      case .composer: try ExportFormat.composer.write(project: snapshot, to: url)
      case .catalog: try IOSAppIcon.write(snapshot, to: url, adjustments: request.options.adjustments)
      case .png:
        guard let asset else { throw PNGError.renderFailed }
        try asset.write(to: url, options: .atomic)
      }
    }
  }

  private func write(to url: URL, onSaved: ((URL) -> Void)? = nil, operation: @escaping @Sendable () throws -> Void) {
    let expected = revision
    busy = true
    Task {
      do {
        try await Task.detached(operation: operation).value
        busy = false
        if expected == revision { status = localized("Saved \(url.lastPathComponent)") }
        onSaved?(url)
      } catch {
        busy = false
        if expected == revision { status = error.localizedDescription }
      }
    }
  }
}
