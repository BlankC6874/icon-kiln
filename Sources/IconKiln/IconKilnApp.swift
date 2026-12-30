import IconKilnCore
import SwiftUI

@main
struct IconKilnApp: App {
  @NSApplicationDelegateAdaptor(EditorLifecycle.self) private var lifecycle
  @StateObject private var session = EditorSession(recentDefaults: .standard)
  @StateObject private var updates = ReleaseUpdates()
  @AppStorage("previewPNGAtActualSize") private var previewPNGAtActualSize = true
  @State private var helpLocation = HelpLocation()
  @State private var helpMenuSearch: HelpMenuSearch?
  @Environment(\.openWindow) private var openWindow
  private let launchLanguage = InterfaceLanguage.selection
  var body: some Scene {
    Window("Icon Kiln", id: "editor") {
      EditorView(session: session, updates: updates, previewPNGAtActualSize: previewPNGAtActualSize) {
        helpLocation = HelpLocation(topic: .adaptiveDocument)
        openWindow(id: HelpGuide.windowID)
      }
        .onAppear {
          lifecycle.connect(session, openWindow: openWindow)
          registerHelpSearch()
        }
        .task { await updates.checkAtLaunch() }
        .modifier(WindowAppearance())
    }
      .windowToolbarStyle(.unified)
      .defaultSize(width: 920, height: 650)
      .commands {
        HelpCommands(location: $helpLocation)
        EditorCommands(session: session)
      }
    Settings {
      AppSettings(updates: updates, session: session, launchLanguage: launchLanguage,
                  previewPNGAtActualSize: $previewPNGAtActualSize)
        .modifier(WindowAppearance())
    }
    Window(localized("Icon Kiln Help"), id: HelpGuide.windowID) {
      HelpGuide(location: $helpLocation).modifier(WindowAppearance())
    }
    .defaultSize(width: 820, height: 540)
  }

  private func registerHelpSearch() {
    guard helpMenuSearch == nil else { return }
    let handler = HelpMenuSearch { topic, query in
      helpLocation = HelpLocation(topic: topic, query: query)
      openWindow(id: HelpGuide.windowID)
    }
    NSApplication.shared.registerUserInterfaceItemSearchHandler(handler)
    helpMenuSearch = handler
  }
}

// Observe focused callbacks only in the menu. Reading them in the window's
// parent would rebuild the editor each time it publishes a fresh export action.
private struct EditorCommands: Commands {
  @ObservedObject var session: EditorSession
  @FocusedValue(\.editorActions) private var editorActions
  @FocusedValue(\.closeBatch) private var closeBatch

  var body: some Commands {
    CommandGroup(replacing: .newItem) {
      Group {
        Button(localized("Add Layers…"), action: session.choose).keyboardShortcut("o")
        Menu(localized("Open Recent")) {
          ForEach(session.recentProjects.urls, id: \.self) { url in
            Button(session.recentProjects.title(for: url)) {
              finishEntry { session.openRecentProject(url) }
            }
          }
          Divider()
          Button(localized("Clear Menu")) { session.recentProjects.clear() }
        }.disabled(session.pendingProject != nil || session.recentProjects.urls.isEmpty)
        Button(localized("Add Text Layer…")) { editorActions?.addText() }
          .keyboardShortcut("n", modifiers: [.command, .option])
          .disabled(session.project.layers.count >= IconProject.layerLimit)
        Button(localized("Replace Artwork…"), action: session.chooseReplacement)
          .disabled(session.selectedImageIndex == nil)
        Button(localized("Delete Selected Layer"), action: session.deleteSelectedLayer)
          .keyboardShortcut(.delete, modifiers: .command)
          .disabled(!session.canEditLayer)
      }.disabled(editorActions == nil || session.busy)
    }
    CommandGroup(replacing: .saveItem) {
      Button(localized("Close Window")) {
        if let closeBatch { closeBatch() } else { NSApp.keyWindow?.performClose(nil) }
      }
        .keyboardShortcut("w")
      Divider()
      Group {
        Button(localized("Save Project…"), action: session.saveProject)
          .keyboardShortcut("s", modifiers: [.command, .shift])
          .disabled(!session.hasProjectContent)
        RestoreAppIconMenu(session: session)
        Divider()
        Button(localized("Export…"), action: { editorActions?.export?() }).keyboardShortcut("s")
          .disabled(editorActions?.export == nil)
        Button(localized("Batch Export…")) { editorActions?.openBatch() }
          .disabled(session.targetsIOS)
          .keyboardShortcut("b", modifiers: [.command, .shift])
      }.disabled(editorActions == nil || session.busy)
    }
    CommandGroup(after: .pasteboard) {
      Group {
        Button(localized("Copy Icon")) { editorActions?.copyIcon?() }
          .keyboardShortcut("c", modifiers: [.command, .shift])
          .disabled(editorActions?.copyIcon == nil || session.busy)
        Divider()
        Button(session.layer?.isVisible == false ? localized("Show Layer") : localized("Hide Layer")) {
          if let id = session.selected { session.toggleVisibility(of: id) }
        }.disabled(!session.canEditLayer)
        Button(session.layer?.isLocked == true ? localized("Unlock Layer") : localized("Lock Layer")) {
          if let id = session.selected { finishEntry { session.toggleLock(of: id) } }
        }.keyboardShortcut("l").disabled(session.busy || session.layer == nil)
        Button(localized("Duplicate Layer"), action: session.duplicateSelectedLayer)
          .keyboardShortcut("d").disabled(!session.canDuplicate)
        Button(localized("Rename Layer…")) { editorActions?.renameLayer() }
          .keyboardShortcut("r", modifiers: [.command, .shift]).disabled(!session.canEditLayer)
        Divider()
        Button(localized("Select Previous Layer")) { finishEntry { session.selectRelative(1) } }
          .keyboardShortcut(.upArrow, modifiers: [.option, .command]).disabled(
            session.busy || session.project.layers.isEmpty)
        Button(localized("Select Next Layer")) { finishEntry { session.selectRelative(-1) } }
          .keyboardShortcut(.downArrow, modifiers: [.option, .command]).disabled(
            session.busy || session.project.layers.isEmpty)
        Button(localized("Nudge Right")) { session.editLayer { $0.x = min(1, $0.x + 1.0 / 1024) } }
          .keyboardShortcut(.rightArrow, modifiers: [.option, .command]).disabled(!session.canEditLayer)
        Button(localized("Nudge Left")) { session.editLayer { $0.x = max(-1, $0.x - 1.0 / 1024) } }
          .keyboardShortcut(.leftArrow, modifiers: [.option, .command]).disabled(!session.canEditLayer)
        ForEach(Centering.allCases, id: \.self) { action in
          Button(action.title) { finishEntry { session.editLayer(action.apply) } }
            .disabled(!session.canEditLayer)
        }
        Button(localized("Reset Position and Scale")) { finishEntry(session.resetTransform) }
          .disabled(!session.canResetTransform)
      }.disabled(editorActions == nil)
    }
    CommandGroup(replacing: .undoRedo) {
      Button(localized("Undo")) { session.undo() }.keyboardShortcut("z").disabled(editorActions == nil || !session.canUndo)
      Button(localized("Redo")) { session.redo() }.keyboardShortcut("z", modifiers: [.command, .shift])
        .disabled(editorActions == nil || !session.canRedo)
    }
  }

  // Mouse-selected menu items bypass the field's key and click handling.
  private func finishEntry(_ action: () -> Void) {
    if NSApp.keyWindow?.firstResponder is NSTextView {
      NSApp.keyWindow?.makeFirstResponder(nil)
    }
    action()
  }
}

private struct RestoreAppIconMenu: View {
  @ObservedObject var session: EditorSession

  var body: some View {
    let backups = session.project.appIconBackups
    Menu(localized("Restore App Icon")) {
      Button(localized("Restore Default App Icon…")) { session.restoreAppIcon(backup: nil) }
      if backups.count > 1 {
        Menu(localized("Restore Imported Icon…")) {
          ForEach(backups.indices, id: \.self) { index in
            let backup = backups[index]
            Button([backup.name, backup.bundleIdentifier].compactMap { $0 }.joined(separator: " · ")) {
              session.restoreAppIcon(backup: backup)
            }
          }
        }
      } else {
        Button(localized("Restore Imported Icon…")) {
          if let backup = backups.first { session.restoreAppIcon(backup: backup) }
        }.disabled(backups.isEmpty)
      }
    }
    .disabled(session.busy || session.pendingProject != nil)
  }
}

@MainActor
private final class EditorLifecycle: NSObject, NSApplicationDelegate {
  private weak var session: EditorSession?
  private var openWindow: OpenWindowAction?
  private var launchURLs: [URL] = []

  func connect(_ session: EditorSession, openWindow: OpenWindowAction) {
    self.session = session
    self.openWindow = openWindow
    openPendingProjects()
  }

  func application(_ application: NSApplication, open urls: [URL]) {
    launchURLs.append(contentsOf: urls)
    openPendingProjects()
  }

  private func openPendingProjects() {
    guard let session, !launchURLs.isEmpty else { return }
    let urls = launchURLs
    launchURLs = []
    // AppKit can hide the single SwiftUI window during event delivery.
    // Bring it forward on the next turn, even if the scene is inactive.
    DispatchQueue.main.async {
      let panel = NSApp.modalWindow ?? NSApp.windows.compactMap(\.attachedSheet).first
      if let panel {
        // Ordering only the sheet leaves it hidden with its parent. Ordering
        // only the parent takes Return and Escape away from the sheet.
        panel.sheetParent?.makeKeyAndOrderFront(nil)
        panel.makeKeyAndOrderFront(nil)
      } else if let window = NSApp.windows.first(where: { $0.delegate is EditorCloseGuard }) {
        if window.isMiniaturized { window.deminiaturize(nil) }
        window.makeKeyAndOrderFront(nil)
        // Commit a percentage left in the field editor before checking for changes.
        if window.firstResponder is NSTextView { window.makeFirstResponder(nil) }
      } else {
        self.openWindow?(id: "editor")
      }
      session.openFromFinder(urls, blockedByPanel: panel != nil)
    }
  }

  func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
    guard let session, !session.restarting else { return .terminateNow }
    if sender.modalWindow != nil { return .terminateCancel }
    // A batch or text sheet owns its own pending edits and save workflow.
    if let sheet = sender.windows.compactMap(\.attachedSheet).first {
      sheet.makeKeyAndOrderFront(nil)
      let alert = NSAlert()
      alert.messageText = localized("Finish or close the open sheet before quitting.")
      alert.informativeText = localized("Return to the sheet to finish editing or save completed icons.")
      alert.runModal()
      return .terminateCancel
    }
    return session.canLeave(.quit, afterSave: { sender.terminate(nil) }) ? .terminateNow : .terminateCancel
  }
}

private struct EditorActions: FocusedValueKey {
  typealias Value = EditorActions
  let addText: () -> Void
  let renameLayer: () -> Void
  let openBatch: () -> Void
  let copyIcon: (() -> Void)?
  let export: (() -> Void)?
}

private extension FocusedValues {
  var editorActions: EditorActions? {
    get { self[EditorActions.self] }
    set { self[EditorActions.self] = newValue }
  }
}

private struct InspectorHelp: PreferenceKey {
  struct Tip {
    let anchor: Anchor<CGRect>
    let reason: String
  }
  static var defaultValue: Tip? { nil }
  static func reduce(value: inout Tip?, nextValue: () -> Tip?) {
    if let tip = nextValue() { value = tip }
  }
}

private struct DisabledCropToggle: View {
  let reason: String
  @State private var hovering = false

  var body: some View {
    HStack {
      Toggle(localized("Fill and Crop"), isOn: .constant(false))
        .disabled(true)
        .accessibilityHint(reason)
      Spacer(minLength: 0)
    }
    .contentShape(Rectangle())
    .onHover { hovering = $0 }
    .anchorPreference(key: InspectorHelp.self, value: .bounds) {
      hovering ? InspectorHelp.Tip(anchor: $0, reason: reason) : nil
    }
  }
}

func adjustmentPercentage(_ value: Double, locale: Locale) -> String {
  value.formatted(.percent.precision(.fractionLength(0)).locale(locale))
}

private struct EditorView: View {
  @Environment(\.windowPalette) private var palette
  @Environment(\.colorSchemeContrast) private var contrast
  @Environment(\.displayScale) private var displayScale
  @Environment(\.locale) private var locale
  @ObservedObject var session: EditorSession
  @ObservedObject var updates: ReleaseUpdates
  let previewPNGAtActualSize: Bool
  let showDocumentHelp: () -> Void
  @State private var isTargeted = false
  @State private var showingSizes = false
  @State private var iosZoom = 1
  @State private var iosPreview = IOSPreviewSource.system
  @State private var textDraft = ""
  @State private var renaming: IconLayer?
  @State private var nameDraft = ""
  @State private var savingPreset = false
  @State private var textSheet = false
  @State private var batchSheet = false
  @State private var confirmClear = false
  @State private var editingText: UUID?
  @State private var dragOrigin: CGPoint?
  @State private var canvasDrag: CanvasDrag?

  @State private var staticAsset: (request: IOSExportRequest, data: Data)?
  @State private var assetFailure: (request: IOSExportRequest, message: String, preview: Data?)?
  @State private var renderAttempt = 0
  @State private var hoveringAppearance = false
  @State private var renderedRequest: AppleRequest?
  @State private var applePreview: AppleIconPreview?
  @State private var failedRequest: AppleRequest?
  @State private var appleFailure = ""
  @State private var resizedPNG: (request: PNGRequest, data: Data)?
  @State private var resizeFailure: (request: PNGRequest, message: String)?

  private let appearanceHelp = localized("Copy Icon, PNG, ICNS and iconset use this appearance. App Icon ZIP keeps one design for all appearances.")

  private struct AppleRequest: Equatable {
    let project: IconProject
    let generation: Int
    let appearance: AppleIconPreview.Appearance
    let ios: IOSRenderRequest?
    let documentID: UUID
    let attempt: Int
  }

  private struct PNGRequest: Equatable {
    let master: AppleRequest
    let edge: Int
  }

  private static nonisolated func resize(_ master: AppleIconPreview, to edge: Int) async throws -> Data {
    try Task.checkCancellation()
    return try master.png(at: edge)
  }

  private var iosSource: IOSPreviewSource {
    session.ios.format.previewSource(iosPreview)
  }

  private var showsStaticArtwork: Bool {
    session.targetsIOS && iosSource == .artwork
  }

  var body: some View {
    let mobile = session.targetsIOS
    let options = session.ios
    let iosRequest = IOSExportRequest(revision: session.revision, options: options)
    let staticRequest = mobile && options.format != .composer && session.project.hasVisibleLayers ? iosRequest : nil
    let asset = staticAsset?.request == staticRequest ? staticAsset?.data : nil
    let failedAsset = assetFailure?.request == staticRequest ? assetFailure : nil
    let assetError = failedAsset?.message
    let rendition = mobile ? IOSRenderRequest(options, asset: asset) : nil
    let needsAsset = mobile && options.format == .catalog
    let canvasError = showsStaticArtwork || needsAsset ? assetError : nil
    let request = AppleRequest(
      project: TemplateBrowser.composition(session.project),
      generation: mobile ? options.generation : session.project.generation,
      appearance: session.project.appearance, ios: rendition,
      documentID: session.documentID, attempt: renderAttempt)
    let hasArtwork = request.project.hasVisibleLayers
    let mayRetain = hasArtwork && renderedRequest?.documentID == request.documentID
      && renderedRequest?.project.visibleLayerIDs == request.project.visibleLayerIDs
      && applePreview?.isIOS == mobile
      && (!mobile || (renderedRequest?.generation == request.generation
        && rendition?.canRetain(renderedRequest?.ios) == true))
    let apple = mayRetain ? applePreview : nil
    let current = renderedRequest == request
    let requiresAppleImage = !mobile && session.project.template == .application && !session.format.layered
    let edge = session.format.previewEdge(pngSize: session.project.size)
    let pngRequest = requiresAppleImage && edge < IconProject.canvasEdge && apple != nil
      ? renderedRequest.map { PNGRequest(master: $0, edge: edge) } : nil
    let sizeReady = pngRequest == nil || resizedPNG?.request == pngRequest
    // Never stretch a cached smaller PNG into the new canvas when changing sizes.
    let appleCanvas = pngRequest != nil && sizeReady ? resizedPNG?.data : apple?.png
    let revision = session.revision
    let exportImage = current && sizeReady ? apple : nil
    // The export request stays active even while the canvas shows Apple's rendition.
    // Keep the editable composition visible when an invalid default icon blocks
    // catalog generation. Do not label it as an Apple render or use it for export.
    let displaySource: IOSPreviewSource = canvasError == nil ? iosSource : .artwork
    let fallback = failedAsset?.preview ?? session.preview
    let iosCanvas = mobile ? displaySource.image(apple: apple?.png, current: current, artwork: asset,
                                                fallback: fallback, multiple: showingSizes) : nil
    let imageData = mobile ? iosCanvas : (session.project.template == .application ? appleCanvas : session.preview)
    let canvasCurrent = showsStaticArtwork ? asset != nil : current && sizeReady
    let canExport = mobile
      ? session.canExportIOS(iosRequest, apple: exportImage, asset: asset)
      : session.canExport(revision: revision, appleReady: exportImage != nil)
    let export = {
      if mobile { session.exportIOS(iosRequest, apple: exportImage, asset: asset) }
      else { session.export(revision: revision, applePreview: exportImage) }
    }
    let canCopy = session.canCopyIcon(revision: revision, appleReady: current && apple != nil)
    let copyIcon = { session.copyIcon(revision: revision, applePreview: current ? apple : nil) }
    let failure = failedRequest == request ? appleFailure : nil
    let canvasFailure = failure ?? (current && resizeFailure?.request == pngRequest ? resizeFailure?.message : nil)
    let caption = hasArtwork && !canvasCurrent
      ? (canvasFailure != nil ? localized("Preview Out of Date") : localized("Updating…")) : nil
    let cardImage = showsStaticArtwork ? asset : apple?.png
    // Keep layout, rendering tasks and presentation separate for Swift 6.1's type checker.
    let panes = GeometryReader { geometry in
      let halfWidth = geometry.size.width / 2
      HSplitView {
        previewPane(
          canvasWidth: halfWidth,
          imageData: imageData, apple: apple, isCurrent: canvasCurrent,
          failure: canvasFailure, assetError: canvasError
        )
        .frame(minWidth: halfWidth)
        inspectorPane(appImage: canvasError == nil ? cardImage : fallback,
                      appCaption: canvasError == nil ? caption : localized("Approximate Preview"))
          .frame(minWidth: 248, idealWidth: 294, maxWidth: halfWidth)
          .background(palette.panel)
      }
    }

    let footer = HStack {
      if !mobile { FinderIconHelp(inEditor: true, adaptive: session.project.template == .adaptiveDocument) }
      VStack(alignment: .leading, spacing: 2) {
        if case .available(let update) = updates.result {
          Link(update.message, destination: update.url).tint(palette.accent)
        }
        if let assetError, canvasError == nil {
          Label(assetError, systemImage: "exclamationmark.triangle")
            .lineLimit(3).help(assetError)
        } else if session.busy || !session.status.isEmpty {
          Text(session.busy ? localized("Processing…") : session.status)
            .foregroundStyle(.secondary).lineLimit(3).truncationMode(.middle).help(session.status)
        }
      }
      .font(.callout)
      if let url = session.exportedURL, !session.busy {
        RevealExportButton(url: url) {
          session.status = localized("The exported file is no longer at the saved location.")
        }
      }
      Spacer()
      if mobile {
        Picker(localized("Format"), selection: $session.ios.format) {
          ForEach(IOSOptions.Format.allCases, id: \.self) { Text($0.title).tag($0) }
        }.fixedSize()
      } else {
        Picker(localized("Format"), selection: $session.format) {
          ForEach(session.project.availableFormats, id: \.self) { Text($0.title).tag($0) }
        }.fixedSize()
        if session.format == .png {
          Picker(localized("Size"), selection: setting(\.size)) {
            ForEach(PNGIcon.sizes, id: \.self) { Text("\($0) px").tag($0) }
          }.fixedSize()
        }
        Button(localized("Copy Icon"), action: copyIcon)
          .fixedSize()
          .help(localized("Copy the current appearance at 1024 px for Finder (⇧⌘C)."))
          .disabled(!canCopy)
      }
      Button(localized("Export…"), action: export).buttonStyle(.borderedProminent)
        .tint(palette.controlTint)
        .help(localized("Save the finished icon in the selected format."))
        .disabled(!canExport)
    }.padding(12).background(palette.panel)

    let workspace = VStack(spacing: 0) {
      panes
      Divider()
      footer
    }
    .frame(minWidth: 650, minHeight: 470)
    .focusedSceneValue(\.editorActions, textSheet || batchSheet || renaming != nil || savingPreset ? nil : EditorActions(
      addText: { editText(nil) },
      renameLayer: { if let layer = session.layer { beginRename(layer) } },
      openBatch: { batchSheet = true },
      copyIcon: canCopy ? copyIcon : nil, export: canExport ? export : nil))
    .background(EditorToolbarConfiguration(session: session))
    .onChange(of: session.status) { _, message in
      guard message != localized("Generating preview…") else { return }
      announce(message)
    }
    .onChange(of: assetError ?? canvasFailure) { _, failure in
      if let failure, session.project.template == .application { announce(failure) }
    }
    .onChange(of: mobile) { iosPreview = .system }
    .onChange(of: options.format) { iosPreview = .system }
    .onChange(of: options.generation) { iosPreview = .system }

    let rendering = workspace.task(id: staticRequest) {
      assetFailure = nil
      guard let staticRequest else { staticAsset = nil; return }
      let snapshot = session.project
      do {
        try await Task.sleep(for: .milliseconds(100))
        let data = try await staticRequest.render(snapshot)
        try Task.checkCancellation()
        staticAsset = (staticRequest, data)
      } catch {
        guard !Task.isCancelled else { return }
        let preview = try? await staticRequest.editingPreview(snapshot)
        if !Task.isCancelled { assetFailure = (staticRequest, error.localizedDescription, preview) }
      }
    }
    .task(id: pngRequest) {
      resizeFailure = nil
      guard let pngRequest, let apple else {
        resizedPNG = nil
        return
      }
      guard resizedPNG?.request != pngRequest else { return }
      do {
        let data = try await Self.resize(apple, to: pngRequest.edge)
        try Task.checkCancellation()
        resizedPNG = (pngRequest, data)
      } catch {
        if !Task.isCancelled { resizeFailure = (pngRequest, error.localizedDescription) }
      }
    }
    .task(id: request) {
      failedRequest = nil
      if !mayRetain {
        applePreview = nil
        renderedRequest = nil
      }
      guard hasArtwork, request.ios?.isReady != false, renderedRequest != request else { return }
      do {
        try await Task.sleep(for: .milliseconds(250))
        let result: AppleIconPreview
        if let ios = request.ios {
          result = try await AppleIconPreview.renderIOS(
            request.project, generation: request.generation, appearance: ios.appearance,
            tint: ios.tint, catalogAsset: ios.catalogAsset)
        } else {
          result = try await AppleIconPreview.render(
            request.project, generation: request.generation, appearance: request.appearance)
        }
        try Task.checkCancellation()
        applePreview = result
        renderedRequest = request
      } catch {
        guard !Task.isCancelled else { return }
        appleFailure = error.localizedDescription
        failedRequest = request
      }
    }

    let editor = rendering.toolbar {
      ToolbarItem(id: EditorToolbarConfiguration.historyID, placement: .navigation) {
        ControlGroup {
          HStack(spacing: 0) {
            historyButton(localized("Undo"), symbol: "arrow.uturn.backward", enabled: session.canUndo, action: session.undo)
            Divider().frame(height: 16)
            historyButton(localized("Redo"), symbol: "arrow.uturn.forward", enabled: session.canRedo, action: session.redo)
          }
        } label: {
          Text(localized("Undo/Redo"))
        }
      }
      ToolbarItem(placement: .primaryAction) {
        Button(session.project.layers.isEmpty ? localized("Open…") : localized("Add Layers…"), systemImage: "plus", action: session.choose)
          .help(localized("Add layers or open a project"))
      }
      toolbarGap
      ToolbarItem(placement: .primaryAction) {
        Button(localized("Batch Export…"), systemImage: "square.stack.3d.down.right") { batchSheet = true }
          .disabled(session.targetsIOS)
          .help(session.targetsIOS ? localized("ios.batchNote") : localized("Apply the current template to a batch of inputs"))
      }
      toolbarGap
      ToolbarItem(placement: .primaryAction) {
        Button(localized("Save Project…"), systemImage: "square.and.arrow.down", action: session.saveProject)
          .help(localized("Save the layers and settings so you can keep editing later."))
          .disabled(!session.hasProjectContent)
      }
    }
    .disabled(session.busy)

    return editor.alert(localized("Save your changes before opening another project?"), isPresented: Binding(
      get: { session.pendingProject != nil }, set: { if !$0 { session.pendingProject = nil } }
    ), presenting: session.pendingProject) { request in
      Button(localized("Save Project…")) { session.confirmOpen(request, decision: .save) }
        .keyboardShortcut(.defaultAction)
      Button(localized("Discard Changes"), role: .destructive) { session.confirmOpen(request, decision: .discard) }
      Button(localized("Cancel"), role: .cancel) { session.confirmOpen(request, decision: .cancel) }
    } message: { _ in
      Text(localized("Save a project to keep your layers and settings. Unsaved changes will be lost."))
    }
    .sheet(isPresented: $batchSheet) {
      BatchView(batch: BatchSession(template: session.project, format: session.format, projectURL: session.projectURL))
        .modifier(WindowAppearance())
    }
    .sheet(item: $renaming) { layer in
      VStack(alignment: .leading, spacing: 14) {
        Text(localized("Rename Layer")).font(.headline)
        TextField(localized("Layer Name"), text: $nameDraft)
        HStack {
          Spacer()
          Button(localized("Cancel")) { renaming = nil }.keyboardShortcut(.cancelAction)
          Button(localized("Rename")) {
            session.rename(layer.id, to: nameDraft)
            renaming = nil
          }.keyboardShortcut(.defaultAction).disabled(EditorSession.layerName(nameDraft) == nil)
        }
      }.padding(20).frame(width: 340).modifier(WindowAppearance())
    }
    .sheet(isPresented: $textSheet) {
      VStack(alignment: .leading, spacing: 16) {
        Text(localized("Text and Emoji")).font(.headline)
        TextField(localized("Layer text"), text: $textDraft)
        HStack {
          Spacer()
          Button(localized("Cancel")) { textSheet = false }.keyboardShortcut(.cancelAction)
          Button(localized("Apply")) {
            if let id = editingText {
              session.selected = id
              session.editLayer {
                if $0.content == .text($0.name) { $0.name = textDraft }
                $0.content = .text(textDraft)
              }
            } else {
              let layer = IconLayer(name: textDraft, content: .text(textDraft))
              session.edit { $0.layers.append(layer) }
              session.selected = layer.id
            }
            textSheet = false
          }.keyboardShortcut(.defaultAction).disabled(
            textDraft.isEmpty || textDraft.utf8.count > 512)
        }
      }.padding(20).frame(width: 320).modifier(WindowAppearance())
    }
  }

  private func announce(_ message: String) {
    guard !message.isEmpty, NSWorkspace.shared.isVoiceOverEnabled, let window = NSApp.keyWindow else { return }
    NSAccessibility.post(element: window, notification: .announcementRequested, userInfo: [
      .announcement: message, .priority: NSAccessibilityPriorityLevel.medium.rawValue,
    ])
  }

  private var previewDescription: String {
    if session.targetsIOS { return "iOS · " + session.ios.format.title + " · " + session.ios.previewTitle(source: iosSource) }
    var parts = [session.project.template.title, session.format.title]
    if session.format == .png { parts.append("\(session.project.size) px") }
    if session.project.template == .application { parts.append(session.project.appearance.title) }
    return parts.joined(separator: " · ")
  }

  // Reserve equal space above and below the canvas for controls and status.
  private static let previewMargin: CGFloat = 26

  private func previewPane(
    canvasWidth: CGFloat, imageData: Data?, apple: AppleIconPreview?, isCurrent: Bool, failure: String?, assetError: String?
  ) -> some View {
    let hasArtwork = session.project.hasVisibleLayers
    let showsAppleStatus = hasArtwork && session.project.template == .application
    let fixedEdge = hasArtwork && !showingSizes
      ? session.fixedPNGPreviewEdge(displayScale: displayScale, enabled: previewPNGAtActualSize) : nil
    return ZStack {
      if showingSizes, let assetError {
        Label(assetError, systemImage: "exclamationmark.triangle")
          .multilineTextAlignment(.center).padding()
      } else if hasArtwork && showingSizes && session.targetsIOS {
        if let imageData {
          IOSIconGallery(png: imageData, appearance: session.ios.previewTitle(source: iosSource), zoom: $iosZoom)
        } else if failure != nil {
          Label(localized("Apple preview unavailable"), systemImage: "photo")
        } else {
          ProgressView(localized("Generating preview…"))
        }
      } else if hasArtwork && showingSizes {
        MultiSizePreview(project: session.project, revision: session.revision,
                         apple: isCurrent ? apple : nil, appleFailed: failure != nil)
      } else if let imageData, let image = NSImage(data: imageData) {
        GeometryReader { geometry in
          let edge = fixedEdge ?? min(geometry.size.width, geometry.size.height)
          let canvas = ZStack {
            Checkerboard()
            Image(nsImage: image).resizable().interpolation(fixedEdge == nil ? .high : .none)
          }
          .frame(width: edge, height: edge)
          .overlay(Rectangle().stroke(.separator, lineWidth: 1))
          .accessibilityElement(children: .ignore)
          .accessibilityAddTraits(.isImage)
          .accessibilityLabel(
            iconPreviewLabel(showsAppleStatus && !isCurrent ? localized("Preview Out of Date") : previewDescription)
          )
          .overlay {
            if let canvasDrag { CenterGuides(drag: canvasDrag, center: session.layerCenter) }
          }
          .gesture(
            DragGesture(minimumDistance: fixedEdge == nil ? 10 : 1)
              .onChanged { updateDrag($0, edge: edge) }
              .onEnded { drag in
                // Option can change after the last mouse movement.
                updateDrag(drag, edge: edge)
                finishDrag()
              }
          )
          .onDisappear { finishDrag() }
          .help(localized("Drag near the center to snap. Hold Option to move freely."))
          if fixedEdge != nil && (edge > geometry.size.width || edge > geometry.size.height) {
            ScrollViewReader { proxy in
              ScrollView([.horizontal, .vertical]) {
                canvas.frame(minWidth: geometry.size.width, minHeight: geometry.size.height).id(edge)
              }
              .defaultScrollAnchor(.center)
              // An axis that begins to overflow during live resize can otherwise
              // keep its former zero offset. Editing the image preserves scrolling.
              .onChange(of: geometry.size) { proxy.scrollTo(edge, anchor: .center) }
            }
            .id(edge)
          } else {
            canvas.frame(maxWidth: .infinity, maxHeight: .infinity)
          }
        }
      } else if hasArtwork {
        if showsAppleStatus, failure != nil {
          Label(localized("Apple preview unavailable"), systemImage: "photo")
        } else {
          ProgressView(session.project.template == .application ? localized("Generating Apple preview…") : localized("Generating preview…"))
        }
      } else if !session.project.layers.isEmpty {
        Label(localized("All layers are hidden. Show a layer to preview and export."), systemImage: "eye.slash")
          .multilineTextAlignment(.center)
      } else {
        VStack(spacing: 10) {
          if let icon = session.project.template.systemIcon,
            let image = icon.image
          {
            Image(decorative: image, scale: 1).resizable().scaledToFit()
              // Compensate for the transparent inset in Finder's application artwork.
              .scaleEffect(icon == .application ? 1.1 : 1)
              .frame(width: 140, height: 140)
          }
          Button(localized("Import Artwork…"), action: session.choose)
          Text(localized("Drop a PNG, JPEG, static SVG, Mac app (.app), or saved project here.")).font(.callout).foregroundStyle(.secondary)
        }
      }
    }
    .padding(.horizontal, 24)
    .padding(.vertical, Self.previewMargin)
    .frame(maxWidth: fixedEdge == nil ? canvasWidth : .infinity)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .overlay(Rectangle().stroke(isTargeted ? palette.accent : .clear, lineWidth: 2))
    .dropDestination(for: URL.self) { urls, _ in
      guard !session.busy, !urls.isEmpty else { return false }
      session.load(urls)
      return true
    } isTargeted: {
      isTargeted = $0
    }
    .onChange(of: session.documentID) { showingSizes = false; iosZoom = 1; iosPreview = .system }
    .overlay(alignment: .top) {
      if hasArtwork {
        Picker(localized("Preview Mode"), selection: $showingSizes) {
          Text(localized("Single Size")).tag(false)
          Text(localized("Multiple Sizes")).tag(true)
        }
        .pickerStyle(.segmented).tint(palette.controlTint)
        .controlSize(.small)
        .fixedSize()
        .frame(height: Self.previewMargin)
      }
    }
    .overlay(alignment: .bottom) {
      if !showingSizes, let assetError {
        Label(localized("Approximate Preview") + " · " + assetError, systemImage: "exclamationmark.triangle")
          .font(.callout).padding(8).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
          .padding(8).allowsHitTesting(false)
      }
      Group {
        if showsAppleStatus && assetError == nil {
          appleRenderStatus(apple: showingSizes && !isCurrent ? nil : apple, isCurrent: isCurrent, failure: failure)
        } else if hasArtwork && session.project.template.systemIcon == .folder {
          Text(localized("Uses this Mac’s Finder folder icon"))
            .font(.caption)
            .allowsHitTesting(false)
        }
      }
      .padding(.horizontal, 12)
      .frame(height: Self.previewMargin)
    }
  }

  private func updateDrag(_ drag: DragGesture.Value, edge: CGFloat) {
    guard let layer = session.layer, !layer.isLocked, layer.isVisible, edge > 0, !session.busy else { return }
    if dragOrigin == nil {
      dragOrigin = CGPoint(x: layer.x, y: layer.y)
      session.groupEdits(true)
    }
    guard let start = dragOrigin else { return }
    let layerEdge = session.layerDragEdge(canvasEdge: edge)
    let movement = CanvasDrag(origin: start, translation: drag.translation, faceEdge: layerEdge,
      option: (NSApp.currentEvent?.modifierFlags ?? NSEvent.modifierFlags).contains(.option))
    canvasDrag = movement
    session.editLayer {
      $0.x = movement.position.x
      $0.y = movement.position.y
    }
  }

  private func finishDrag() {
    guard dragOrigin != nil else { return }
    dragOrigin = nil
    canvasDrag = nil
    session.groupEdits(false)
  }

  @ViewBuilder private func appleRenderStatus(apple: AppleIconPreview?, isCurrent: Bool, failure: String?) -> some View {
    if let failure {
      let retained = apple != nil && !showsStaticArtwork
      let message = (retained ? localized("Showing the previous preview. ") : "") + failure
      HStack {
        Text(message).lineLimit(2).help(message)
        Button(localized("Retry")) { renderAttempt += 1 }
      }.font(.caption)
    } else if showsStaticArtwork {
      Text(isCurrent ? localized("ios.staticPreview") : localized("Generating preview…")).font(.caption)
    } else if isCurrent, let apple, apple.isIOS {
      Text(localized("Apple render · ictool \(apple.version) · iOS \(String(session.ios.generation))")).font(.caption)
    } else if isCurrent, let apple {
      Text(localized("Apple render · ictool \(apple.version) · macOS \(String(session.project.generation))"))
        .font(.caption)
    } else if apple != nil {
      Text(localized("Updating. Showing the previous Apple preview…")).font(.caption)
    }
  }

  private func adaptivePicker(_ title: String, picker: some View) -> some View {
    ViewThatFits(in: .horizontal) {
      picker.fixedSize()
      VStack(alignment: .leading, spacing: 4) {
        Text(title).accessibilityHidden(true)
        picker.labelsHidden()
      }
    }
  }

  private var appearancePicker: some View {
    let title = localized("Icon Appearance")
    let picker = Picker(title, selection: setting(\.appearance)) {
      ForEach(AppleIconPreview.Appearance.allCases, id: \.self) { Text($0.title).tag($0) }
    }
    .pickerStyle(.segmented).tint(palette.controlTint)
    .accessibilityHint(appearanceHelp)
    // Apply hover feedback to the picker itself. A hit region around the stacked
    // label and control can make AppKit draw the segments over the label.
    .contentShape(Rectangle())
    .onHover { hoveringAppearance = $0 }
    .anchorPreference(key: InspectorHelp.self, value: .bounds) {
      hoveringAppearance ? InspectorHelp.Tip(anchor: $0, reason: appearanceHelp) : nil
    }
    .onDisappear { hoveringAppearance = false }
    return adaptivePicker(title, picker: picker)
  }

  private var appBackgroundPicker: some View {
    let label = localized("Background")
    let hint = session.targetsIOS ? localized("ios.backgroundNote")
      : localized("None lets macOS choose the background. The icon may still have a visible background.")
    let picker = Picker(label, selection: setting(\.hasAppBackground)) {
      Text(localized("None")).tag(false)
      Text(localized("Color")).tag(true)
    }
    .pickerStyle(.segmented).tint(palette.controlTint)
    .accessibilityHint(hint)
    .help(hint)
    let controls = HStack {
      picker
      if session.project.hasAppBackground {
        ColorPicker(localized("Background Color"), selection: color(setting(\.appBackgroundColor)),
                    supportsOpacity: false)
          .labelsHidden()
      }
    }
    return adaptivePicker(label, picker: controls)
  }

  private func inspectorPane(appImage: Data?, appCaption: String?) -> some View {
    VStack(spacing: 0) {
      TemplateBrowser(session: session, appImage: appImage, appCaption: appCaption)
        .padding(10)
      Divider()
      ScrollView { inspector.padding(16) }
        .overlayPreferenceValue(InspectorHelp.self) { tip in
          if let tip {
            GeometryReader { geometry in
              let row = geometry[tip.anchor]
              let above = row.midY > geometry.size.height / 2
              if row.maxY > 0 && row.minY < geometry.size.height {
                Text(tip.reason)
                  .font(.callout)
                  .padding(.horizontal, 10).padding(.vertical, 6)
                  .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 6))
                  .shadow(color: .black.opacity(0.16), radius: 3, y: 1)
                  .padding(.horizontal, 12)
                  .padding(above ? .bottom : .top,
                           above ? geometry.size.height - row.minY + 4 : row.maxY + 4)
                  .frame(maxWidth: .infinity, maxHeight: .infinity,
                         alignment: above ? .bottomLeading : .topLeading)
              }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
          }
        }
    }
  }

  private func historyButton(_ title: String, symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      Image(systemName: symbol)
        .frame(width: 32, height: 28)
        .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(title)
    .help(title)
    .disabled(!enabled)
  }

  @ToolbarContentBuilder private var toolbarGap: some ToolbarContent {
    #if compiler(>=6.2)
      if #available(macOS 26, *) { ToolbarSpacer(.fixed) }
    #else
      ToolbarItemGroup {}
    #endif
  }

  @ViewBuilder private var inspector: some View {
    let styleLabel = localized("Style")
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text(localized("Canvas")).font(.headline)
        Spacer()
        CompositionPresetMenu(session: session, saving: $savingPreset)
      }
      if session.project.template == .application {
        Picker(localized("Platform"), selection: $session.ios.enabled) {
          Text("macOS").tag(false)
          Text("iOS / iPadOS").tag(true)
        }.pickerStyle(.segmented).tint(palette.controlTint)
        if session.targetsIOS {
          IOSAppIconEditor(options: $session.ios, preview: $iosPreview, groupEdits: session.groupEdits)
        } else {
          Picker(styleLabel, selection: setting(\.generation)) {
            Text("macOS 26").tag(26)
            Text("macOS 27").tag(27)
          }.pickerStyle(.segmented).tint(palette.controlTint)
          if !session.project.layers.isEmpty { appearancePicker }
          if session.ios != IOSOptions() {
            let hint = localized("ios.resetNote")
            Button(localized("ios.reset")) { session.ios = IOSOptions() }
              .help(hint).accessibilityHint(hint)
          }
        }
        appBackgroundPicker
      } else {
        if session.project.template.systemIcon == .folder {
          Picker(styleLabel, selection: setting(\.template)) {
            Text(localized("Badge")).tag(IconTemplate.finderBadge)
            Text(localized("Tinted")).tag(IconTemplate.finderTinted)
            Text(localized("Cover")).tag(IconTemplate.finderCover)
          }.pickerStyle(.segmented).tint(palette.controlTint)
        } else if let family = session.project.template.family, family == .document || family == .storage {
          let selection = Binding(get: { session.project.template }, set: session.selectTemplate)
          let picker = Picker(styleLabel, selection: selection) {
            ForEach(family.styles, id: \.self) { style in
              Text(style.title).tag(style)
            }
          }.pickerStyle(.menu)
          adaptivePicker(styleLabel, picker: picker)
        }
        if session.project.template == .adaptiveDocument {
          documentControls
        }
        if session.project.template == .original {
          Toggle(localized("Transparent Background"), isOn: setting(\.transparent))
        }
        if [.tile, .folder, .document, .documentCover, .finderTinted, .usb, .sdCard].contains(
          session.project.template)
          || (session.project.template == .original && !session.project.transparent)
        {
          let label = session.project.template == .finderTinted ? localized("Folder Color") : localized("Background Color")
          ColorPicker(label, selection: color(setting(\.background)), supportsOpacity: false)
        }
      }
      adjustment(localized("Edge Padding (All Layers)"), setting(\.padding), 0...0.4)
      Divider()
      HStack {
        Text(localized("Layers")).font(.headline)
        Spacer()
        Button(localized("Duplicate Layer"), systemImage: "plus.square.on.square", action: session.duplicateSelectedLayer)
          .labelStyle(.iconOnly).disabled(!session.canDuplicate).help(localized("Duplicate Layer"))
        Button(localized("Add Text…")) { editText(nil) }
          .disabled(session.project.layers.count >= IconProject.layerLimit)
      }
      if !session.project.layers.isEmpty {
        VStack(spacing: 0) {
          ForEach(session.project.layers.reversed()) { layer in
            layerRow(layer)
          }
        }
      }
      layerControls
      if !session.project.appIconBackups.isEmpty {
        Divider()
        RestoreAppIconMenu(session: session).fixedSize()
        Text(localized("restore.keepBackup"))
          .font(.callout).foregroundStyle(.secondary)
          .fixedSize(horizontal: false, vertical: true)
      }
      if session.hasProjectContent {
        Divider()
        Button(localized("Clear Canvas")) {
          if session.hasUnsavedChanges { confirmClear = true } else { session.clear() }
        }
        .alert(localized("Save your changes before clearing the canvas?"), isPresented: $confirmClear) {
          Button(localized("Save Project and Clear…")) {
            session.saveProjectThen { _ in session.clear() }
          }
          .keyboardShortcut(.defaultAction)
          Button(localized("Clear Without Saving"), role: .destructive, action: session.clear)
          Button(localized("Cancel"), role: .cancel) {}
        } message: {
          Text(localized("Clearing removes the layers and undo history. Save a project to keep editing this version later."))
        }
      }
    }
  }

  private var documentControls: some View {
    VStack(alignment: .leading, spacing: 6) {
      let label = localized("Extension")
      LabeledContent(label) {
        TextField(label, text: Binding(
          get: { session.project.documentExtension }, set: session.setDocumentExtension
        ), prompt: Text(localized("adaptive.placeholder")))
        .labelsHidden()
        .textFieldStyle(.roundedBorder)
        .help(localized("adaptive.extensionHint"))
        .accessibilityHint(localized("adaptive.extensionHint"))
      }
      Text(localized("adaptive.layout"))
      Text(HelpTopic.documentExportNote(session.format))
      Button(localized("adaptive.learnMore"), action: showDocumentHelp)
        .buttonStyle(.link).tint(palette.accent)
    }
    .font(.callout)
    .fixedSize(horizontal: false, vertical: true)
  }

  @ViewBuilder private var layerControls: some View {
    if let layer = session.layer {
      if layer.isLocked {
        Label(localized("Unlock this layer to edit it."), systemImage: "lock.fill")
          .font(.callout).foregroundStyle(.secondary)
      }
      Group {
        HStack {
          Button(localized("Move Up")) { session.move(1) }.disabled(!session.canMove(1))
          Button(localized("Move Down")) { session.move(-1) }.disabled(!session.canMove(-1))
          Spacer()
          Button(localized("Delete Layer"), action: session.deleteSelectedLayer)
        }
        Divider()
        if case .text(let text) = layer.content {
          Button(localized("Edit Text…")) { editText(text) }
          ColorPicker(localized("Text Color"), selection: color(layerSetting(\.ink, layer)), supportsOpacity: false)
        } else {
          Button(localized("Replace Artwork…"), action: session.chooseReplacement)
            .help(localized("Replace the artwork and keep this layer’s settings."))
          if layer.canTrimTransparency {
            let hint = localized("Fit the layer to its nontransparent pixels. The project keeps the original artwork.")
            Button(layer.trimmedBounds == nil ? localized("Trim Transparent Edges") : localized("Restore Original Bounds"),
                   action: session.toggleTransparencyTrim)
              .help(hint).accessibilityHint(hint)
          }
          if layer.isVisible && ![.finderCover, .documentCover].contains(session.project.template)
          {
            let available = session.cropAvailability[layer.id]
            if available == true {
              Toggle(localized("Fill and Crop"), isOn: layerSetting(\.fillFrame, layer))
                .accessibilityHint(localized("Scale the artwork proportionally and crop it to fill the frame."))
            } else {
              DisabledCropToggle(reason: available == nil
                ? localized("Checking the artwork and frame proportions.") : localized("The artwork and frame have the same proportions. Filling the frame needs no crop."))
            }
          }
        }
        if session.project.template == .application {
          Toggle(
            localized("Tint This Layer"),
            isOn: Binding(
              get: { layer.composerTint != nil },
              set: { enabled in
                session.editLayer { $0.composerTint = enabled ? Ink(0, 136, 255) : nil }
              }))
          if let tint = layer.composerTint {
            ColorPicker(
              localized("Layer Fill"),
              selection: color(
                Binding(
                  get: { layer.composerTint ?? tint },
                  set: { ink in session.editLayer { $0.composerTint = ink } })),
              supportsOpacity: false)
          }
        }
        HStack {
          Text(localized("Center"))
          Spacer()
          ForEach(Centering.allCases, id: \.self) { action in
            Button(action.title, systemImage: action.symbol) { session.editLayer(action.apply) }
              .labelStyle(.iconOnly).help(action.title)
          }
        }
        Button(localized("Reset Position and Scale"), action: session.resetTransform)
          .disabled(!session.canResetTransform)
          .help(localized("Center the selected layer and set its scale to 100%."))
        adjustment(localized("Scale (Selected Layer)"), layerSetting(\.scale, layer), 0.1...4, reset: 1)
        adjustment(localized("Horizontal Position"), layerSetting(\.x, layer), -1...1)
        adjustment(localized("Vertical Position"), layerSetting(\.y, layer), -1...1)
        adjustment(localized("Opacity"), layerSetting(\.opacity, layer), 0...1, reset: 1)
      }.disabled(layer.isLocked)
    }
  }

  private func layerRow(_ layer: IconLayer) -> some View {
    let selected = session.selected == layer.id
    let action = layer.isVisible ? localized("Hide Layer") : localized("Show Layer")
    let lockAction = layer.isLocked ? localized("Unlock Layer") : localized("Lock Layer")
    let visibility = layer.isVisible ? localized("Visible") : localized("Hidden")
    return HStack(spacing: 4) {
      Button {
        session.selected = layer.id
      } label: {
        HStack {
          if session.project.layers.count > 1 && !layer.isLocked {
            Image(systemName: "line.3.horizontal").foregroundStyle(.secondary).accessibilityHidden(true)
          }
          Label(layer.name, systemImage: symbol(layer)).lineLimit(1).truncationMode(.middle)
            .foregroundStyle(.primary)
          if selected { Image(systemName: "checkmark").accessibilityHidden(true) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityAddTraits(selected ? .isSelected : [])
      .accessibilityValue(layer.isLocked ? visibility + " · " + localized("Locked") : visibility)
      .simultaneousGesture(TapGesture(count: 2).onEnded { beginRename(layer) })
      .contextMenu {
        Button(localized("Rename Layer…")) { beginRename(layer) }.disabled(layer.isLocked)
        Button(localized("Duplicate Layer")) {
          session.selected = layer.id
          session.duplicateSelectedLayer()
        }.disabled(session.project.layers.count >= IconProject.layerLimit)
      }
      Button {
        session.toggleLock(of: layer.id)
      } label: {
        Image(systemName: layer.isLocked ? "lock.fill" : "lock.open")
          .frame(width: 26, height: 26).contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .help(lockAction)
      .accessibilityLabel(lockAction + " · " + layer.name)
      Button {
        session.toggleVisibility(of: layer.id)
      } label: {
        Image(systemName: layer.isVisible ? "eye" : "eye.slash")
          .frame(width: 26, height: 26).contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .disabled(layer.isLocked)
      .help(action)
      .accessibilityLabel(action + " · " + layer.name)
    }
    .padding(.horizontal, 6)
    .background(selected ? palette.accent.opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 5))
    .overlay {
      if selected && contrast == .increased {
        RoundedRectangle(cornerRadius: 5).strokeBorder(.primary, lineWidth: 2)
      }
    }
    .padding(.vertical, 4)
    .modifier(LayerReordering(session: session, layer: layer))
  }

  private func beginRename(_ layer: IconLayer) {
    guard !layer.isLocked else { return }
    session.selected = layer.id
    nameDraft = layer.name
    renaming = layer
  }

  private func editText(_ existing: String?) {
    editingText = existing == nil ? nil : session.selected
    textDraft = existing ?? ""
    textSheet = true
  }

  private func symbol(_ layer: IconLayer) -> String {
    switch layer.content {
    case .image: return "photo"
    case .text: return "textformat"
    }
  }

  private func setting<T>(_ key: WritableKeyPath<IconProject, T>) -> Binding<T> {
    Binding(
      get: { session.project[keyPath: key] },
      set: { value in session.edit { $0[keyPath: key] = value } })
  }

  private func layerSetting<T>(_ key: WritableKeyPath<IconLayer, T>, _ layer: IconLayer) -> Binding<
    T
  > {
    let document = session.documentID
    return Binding(
      get: { (session.layer ?? layer)[keyPath: key] },
      set: { value in
        guard session.documentID == document, session.selected == layer.id else { return }
        session.editLayer { $0[keyPath: key] = value }
      })
  }

  private func color(_ ink: Binding<Ink>) -> Binding<Color> {
    Binding {
      let c = ink.wrappedValue
      return Color(
        .sRGB, red: Double(c.red) / 255, green: Double(c.green) / 255, blue: Double(c.blue) / 255)
    } set: { value in
      if let c = NSColor(value).usingColorSpace(.sRGB) {
        func byte(_ v: CGFloat) -> UInt8 { UInt8(clamping: Int((v * 255).rounded())) }
        ink.wrappedValue = Ink(byte(c.redComponent), byte(c.greenComponent), byte(c.blueComponent))
      }
    }
  }

  private func adjustment(_ name: String, _ value: Binding<Double>, _ range: ClosedRange<Double>, reset: Double = 0)
    -> some View
  {
    // VoiceOver otherwise reports the thumb position within the range, e.g. 23% at 100% scale.
    let percentage = Text(verbatim: adjustmentPercentage(value.wrappedValue, locale: locale))
    return VStack(spacing: 2) {
      HStack {
        Text(name)
        Spacer()
        PercentageField(name: name, value: value, range: range, reset: reset)
          .frame(width: 68, height: 22)
          .id(session.selected)
      }
      Slider(value: value, in: range, onEditingChanged: session.groupEdits)
        .tint(palette.accent)
        .accessibilityLabel(name)
        .accessibilityValue(percentage)
    }
  }
}

// Keep SwiftUI's existing window delegate in charge of ordinary window behavior.
// Only the editor handles image paste and the extra save check. Closing Help or Settings never enters the editor guard.
private final class EditorCloseGuard: NSObject, NSWindowDelegate {
  weak var original: NSWindowDelegate?
  weak var session: EditorSession?

  override func responds(to selector: Selector!) -> Bool {
    super.responds(to: selector) || original?.responds(to: selector) == true
  }

  override func forwardingTarget(for selector: Selector!) -> Any? {
    original?.responds(to: selector) == true ? original : super.forwardingTarget(for: selector)
  }

  // NSTextView (including the field editor) gets the system Paste command
  // first. Never query pasteboard contents while validating menus.
  @MainActor @objc func paste(_ sender: Any?) {
    guard let window = NSApp.keyWindow, window.delegate === self,
      window.attachedSheet == nil, NSApp.modalWindow == nil,
      !(window.firstResponder is NSText), let session else { return }
    session.pasteImage()
  }

  func windowShouldClose(_ sender: NSWindow) -> Bool {
    guard sender.attachedSheet == nil, original?.windowShouldClose?(sender) != false else { return false }
    guard let session else { return true }
    guard session.canLeave(.close, afterSave: { [weak sender] in sender?.performClose(nil) }) else { return false }
    if session.needsSaveConfirmation { session.clear() }
    return true
  }
}

private struct EditorToolbarConfiguration: NSViewRepresentable {
  let session: EditorSession
  static let historyID = "edit-history"

  func makeNSView(context: Context) -> ToolbarView {
    let view = ToolbarView()
    view.closeGuard.session = session
    return view
  }
  func updateNSView(_ view: ToolbarView, context: Context) {}

  final class ToolbarView: NSView {
    override var acceptsFirstResponder: Bool { true }
    let closeGuard = EditorCloseGuard()
    private var observation: NSKeyValueObservation?

    override func viewWillMove(toWindow newWindow: NSWindow?) {
      if let window, window.delegate === closeGuard { window.delegate = closeGuard.original }
      super.viewWillMove(toWindow: newWindow)
    }

    override func viewDidMoveToWindow() {
      super.viewDidMoveToWindow()
      guard let window else {
        observation = nil
        configure(nil)
        return
      }
      // Start on the canvas so the first ⌘V cannot edit Edge Padding.
      window.initialFirstResponder = self
      if window.delegate !== closeGuard {
        closeGuard.original = window.delegate
        window.delegate = closeGuard
      }
      observation = window.observe(\.toolbar, options: [.initial, .new]) { [weak self] window, _ in
        self?.configure(window.toolbar)
      }
    }

    private func configure(_ toolbar: NSToolbar?) {
      let center = NotificationCenter.default
      center.removeObserver(self, name: NSToolbar.willAddItemNotification, object: nil)
      guard let toolbar else { return }
      toolbar.displayMode = .iconAndLabel
      toolbar.items.forEach(configureItem)
      center.addObserver(self, selector: #selector(willAddItem), name: NSToolbar.willAddItemNotification, object: toolbar)
    }

    @objc private func willAddItem(_ notification: Notification) {
      if let item = notification.userInfo?[NSToolbarUserInfoKey.itemKey.rawValue] as? NSToolbarItem {
        configureItem(item)
      }
    }

    private func configureItem(_ item: NSToolbarItem) {
      // SwiftUI's labeled ControlGroup needs the AppKit flag to precede the window title.
      if item.itemIdentifier.rawValue == EditorToolbarConfiguration.historyID {
        item.isNavigational = true
      }
    }
  }
}

struct RevealExportButton: View {
  let url: URL
  let unavailable: () -> Void

  var body: some View {
    Button {
      guard (try? url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true else {
        unavailable()
        return
      }
      NSWorkspace.shared.activateFileViewerSelecting([url])
    } label: {
      ViewThatFits(in: .horizontal) {
        Label(localized("Show in Finder"), systemImage: "folder")
        Image(systemName: "folder")
      }
    }
    .controlSize(.small)
    .accessibilityLabel(localized("Show in Finder"))
    .accessibilityValue(url.lastPathComponent)
    .help(localized("Show in Finder") + " · " + url.lastPathComponent)
  }
}

struct FinderIconHelp: View {
  @Environment(\.windowPalette) private var palette
  var inEditor = false
  var adaptive = false
  @State private var showingHelp = false

  var body: some View {
    Button(localized("How to Use an Icon in Finder"), systemImage: "questionmark.circle") { showingHelp.toggle() }
      .labelStyle(.iconOnly)
      .buttonStyle(.borderless)
      .tint(palette.accent)
      .help(localized("How to Use an Icon in Finder"))
      .popover(isPresented: $showingHelp, arrowEdge: .top) {
        VStack(alignment: .leading, spacing: 10) {
          Text(localized("Change an Icon in Finder")).font(.headline)
          ForEach(HelpTopic.finderSteps(inEditor: inEditor), id: \.self) { Text($0) }
          if adaptive {
            Text(localized("help.adaptive.finder"))
              .font(.callout).foregroundStyle(.secondary)
          } else if !inEditor {
            Text(localized("For an App Icon ZIP, unzip it, open the .icon in Icon Composer and export a PNG of the appearance you want. Then follow the steps above."))
              .font(.callout).foregroundStyle(.secondary)
          }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding().frame(width: 310)
      }
  }
}

struct Checkerboard: View {
  var body: some View {
    Canvas { ctx, size in
      ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.white))
      for y in stride(from: 0, to: Int(size.height.rounded(.up)), by: 12) {
        for x in stride(from: (y / 12 % 2) * 12, to: Int(size.width.rounded(.up)), by: 24) {
          ctx.fill(
            Path(CGRect(x: x, y: y, width: 12, height: 12)), with: .color(.gray.opacity(0.22)))
        }
      }
    }.accessibilityHidden(true)
  }
}
