import IconKilnCore
import SwiftUI

@main
struct IconKilnApp: App {
  @StateObject private var session = EditorSession()
  @FocusedValue(\.editorActions) private var editorActions

  var body: some Scene {
    Window("Icon Kiln", id: "editor") { EditorView(session: session) }
      .windowToolbarStyle(.unified)
      .defaultSize(width: 920, height: 650)
      .commands {
        CommandGroup(replacing: .newItem) {
          Group {
            Button("添加图层…", action: session.choose).keyboardShortcut("o")
            Button("添加文字图层…") { editorActions?.addText() }
              .keyboardShortcut("n", modifiers: [.command, .option])
              .disabled(session.project.layers.count >= IconProject.layerLimit)
            Button("删除所选图层", action: session.deleteSelectedLayer)
              .keyboardShortcut(.delete, modifiers: .command)
              .disabled(session.layer == nil)
          }.disabled(editorActions == nil || session.busy)
        }
        CommandGroup(replacing: .saveItem) {
          Group {
            Button("保存项目…", action: session.saveProject)
              .keyboardShortcut("s", modifiers: [.command, .shift])
              .disabled(session.project.layers.isEmpty)
            Divider()
            Button("导出…", action: session.export).keyboardShortcut("s")
              .disabled(!session.ready)
            Button("批量导出…") { editorActions?.openBatch() }
              .keyboardShortcut("b", modifiers: [.command, .shift])
          }.disabled(editorActions == nil || session.busy)
        }
        CommandGroup(after: .pasteboard) {
          Group {
            Divider()
            Button("选择上一图层") { session.selectRelative(1) }
              .keyboardShortcut(.upArrow, modifiers: [.option, .command]).disabled(
                session.busy || session.project.layers.isEmpty)
            Button("选择下一图层") { session.selectRelative(-1) }
              .keyboardShortcut(.downArrow, modifiers: [.option, .command]).disabled(
                session.busy || session.project.layers.isEmpty)
            Button("向右微调") { session.editLayer { $0.x = min(1, $0.x + 1.0 / 1024) } }
              .keyboardShortcut(.rightArrow, modifiers: [.option, .command]).disabled(
                session.busy || session.layer == nil)
            Button("向左微调") { session.editLayer { $0.x = max(-1, $0.x - 1.0 / 1024) } }
              .keyboardShortcut(.leftArrow, modifiers: [.option, .command]).disabled(
                session.busy || session.layer == nil)
          }.disabled(editorActions == nil)
        }
        CommandGroup(replacing: .undoRedo) {
          Button("撤销") { session.undo() }.keyboardShortcut("z").disabled(!session.canUndo)
          Button("重做") { session.redo() }.keyboardShortcut("z", modifiers: [.command, .shift])
            .disabled(!session.canRedo)
        }
      }
  }
}

private struct EditorActions: FocusedValueKey {
  typealias Value = EditorActions
  let addText: () -> Void
  let openBatch: () -> Void
}

private extension FocusedValues {
  var editorActions: EditorActions? {
    get { self[EditorActions.self] }
    set { self[EditorActions.self] = newValue }
  }
}

private struct CropHelp: PreferenceKey {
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
      Toggle("填满并裁切", isOn: .constant(false))
        .disabled(true)
        .accessibilityHint(reason)
      Spacer(minLength: 0)
    }
    .contentShape(Rectangle())
    .onHover { hovering = $0 }
    .anchorPreference(key: CropHelp.self, value: .bounds) {
      hovering ? CropHelp.Tip(anchor: $0, reason: reason) : nil
    }
  }
}

private struct EditorView: View {
  @ObservedObject var session: EditorSession
  @State private var isTargeted = false
  @State private var textDraft = ""
  @State private var textSheet = false
  @State private var batchSheet = false
  @State private var editingText: UUID?
  @State private var dragOrigin: CGPoint?

  @State private var generation = 27
  @State private var appearance = AppleIconPreview.Appearance.standard
  @State private var renderAttempt = 0
  @State private var hoveringAppearance = false
  @State private var renderedRequest: AppleRequest?
  @State private var applePreview: AppleIconPreview?
  @State private var failedRequest: AppleRequest?
  @State private var appleFailure = ""

  private let appearanceHelp = "在 Icon Kiln 里选「默认」，只决定你现在看到哪种预览。选「默认」和选「深色」导出的 .icon 相同，不需要分别导出两次。"

  private struct AppleRequest: Equatable {
    let project: IconProject
    let generation: Int
    let appearance: AppleIconPreview.Appearance
    let documentID: UUID
    let attempt: Int
  }

  var body: some View {
    let request = AppleRequest(
      project: TemplateBrowser.composition(session.project), generation: generation,
      appearance: appearance, documentID: session.documentID, attempt: renderAttempt)
    let hasArtwork = !request.project.layers.isEmpty
    let apple = hasArtwork && renderedRequest?.documentID == request.documentID ? applePreview : nil
    let current = renderedRequest == request
    let failure = failedRequest == request ? appleFailure : nil
    let caption = hasArtwork && !current ? (failure == nil ? "正在更新…" : "预览未更新") : nil
    return VStack(spacing: 0) {
      HSplitView {
        VStack(spacing: 16) {
          ZStack {
            if let data = session.format.layered ? apple?.png : session.preview,
              let image = NSImage(data: data)
            {
              GeometryReader { geometry in
                let edge = min(geometry.size.width, geometry.size.height)
                ZStack {
                  Checkerboard()
                  Image(nsImage: image).resizable().interpolation(.high)
                }
                .frame(width: edge, height: edge)
                .overlay(Rectangle().stroke(.separator, lineWidth: 1))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("图标预览")
                .gesture(
                  DragGesture().onChanged { drag in
                    guard let layer = session.layer, edge > 0, !session.busy else { return }
                    if dragOrigin == nil {
                      dragOrigin = CGPoint(x: layer.x, y: layer.y)
                      session.groupEdits(true)
                    }
                    guard let start = dragOrigin else { return }
                    session.editLayer {
                      $0.x = max(-1, min(1, start.x + drag.translation.width / edge))
                      $0.y = max(-1, min(1, start.y + drag.translation.height / edge))
                    }
                  }.onEnded { _ in
                    dragOrigin = nil
                    session.groupEdits(false)
                  }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
              }
            } else if !session.project.layers.isEmpty {
              if session.format.layered, failure != nil {
                Label("Apple 预览暂不可用", systemImage: "photo")
              } else {
                ProgressView(session.format.layered ? "正在生成 Apple 预览…" : "正在生成预览…")
              }
            } else {
              VStack(spacing: 10) {
                if let icon = session.format.layered ? SystemIcon.application : session.project.template.systemIcon,
                  let image = icon.image
                {
                  Image(decorative: image, scale: 1).resizable().scaledToFit()
                    // Compensate for the transparent inset in Finder's application artwork.
                    .scaleEffect(icon == .application ? 1.1 : 1)
                    .frame(width: 140, height: 140)
                }
                Button("导入素材…", action: session.choose)
                Text("拖入 PNG、JPEG、静态 SVG、Mac 应用（.app）或已有项目。").font(.callout).foregroundStyle(.secondary)
              }
            }
          }
          .padding(24)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .overlay(Rectangle().stroke(isTargeted ? Color.accentColor : .clear, lineWidth: 2))
          .dropDestination(for: URL.self) { urls, _ in
            guard !session.busy, !urls.isEmpty else { return false }
            session.load(urls)
            return true
          } isTargeted: {
            isTargeted = $0
          }
          if session.format.layered && hasArtwork {
            VStack(spacing: 6) {
              HStack {
                if let failure {
                  Text((apple == nil ? "" : "仍显示上次预览。") + failure)
                  Button("重试") { renderAttempt += 1 }
                } else if current, let apple {
                  Text("Apple 渲染 · ictool \(apple.version) · macOS \(String(generation))")
                } else if apple != nil {
                  Text("正在更新，当前显示上次的 Apple 预览…")
                }
              }.font(.caption)
              Picker("预览外观", selection: $appearance) {
                ForEach(AppleIconPreview.Appearance.allCases, id: \.self) { Text($0.title).tag($0) }
              }
              .pickerStyle(.segmented)
              .accessibilityHint(appearanceHelp)
              .contentShape(Rectangle())
              .onHover { hoveringAppearance = $0 }
              .overlay(alignment: .top) {
                if hoveringAppearance {
                  Text(appearanceHelp).font(.callout)
                    .padding(8)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 6))
                    .shadow(radius: 2)
                    .fixedSize(horizontal: false, vertical: true)
                    .visualEffect { content, geometry in
                      content.offset(y: -geometry.size.height - 4)
                    }
                    .allowsHitTesting(false).accessibilityHidden(true)
                }
              }
              .onDisappear { hoveringAppearance = false }
            }.padding(.horizontal, 12).padding(.bottom, 6)
          } else if hasArtwork && session.project.template.systemIcon == .folder {
            Text("Finder 样式 · 本机文件夹底图 · 静态合成").font(.caption).padding(.bottom, 6)
          }
        }.frame(minWidth: 290)
        VStack(spacing: 0) {
          TemplateBrowser(session: session, appImage: apple?.png, appCaption: caption)
            .padding(10)
          Divider()
          ScrollView { inspector.padding(16) }
            .overlayPreferenceValue(CropHelp.self) { tip in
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
        }.frame(minWidth: 248, idealWidth: 294, maxWidth: 340)
      }
      Divider()
      HStack {
        FinderIconHelp()
        Text(session.busy ? "正在处理…" : session.status)
          .font(.callout).foregroundStyle(.secondary).lineLimit(2)
        Spacer()
        Picker("格式", selection: $session.format) {
          ForEach(ExportFormat.allCases, id: \.self) { Text($0.rawValue).tag($0) }
        }.fixedSize()
        if session.format == .png {
          Picker("尺寸", selection: setting(\.size)) {
            ForEach(PNGIcon.sizes, id: \.self) { Text("\($0) px").tag($0) }
          }.fixedSize()
        }
        Button("导出…") { session.export() }.buttonStyle(.borderedProminent)
          .disabled(!session.ready)
      }.padding(12)
    }
    .frame(minWidth: 650, minHeight: 470)
    .focusedSceneValue(\.editorActions, textSheet || batchSheet ? nil : EditorActions(
      addText: { editText(nil) }, openBatch: { batchSheet = true }))
    .background(EditorToolbarConfiguration())
    .task(id: request) {
      failedRequest = nil
      if !hasArtwork || renderedRequest?.documentID != request.documentID {
        applePreview = nil
        renderedRequest = nil
      }
      guard hasArtwork, renderedRequest != request else { return }
      do {
        try await Task.sleep(for: .milliseconds(250))
        let result = try await AppleIconPreview.render(
          request.project, generation: request.generation,
          appearance: request.appearance)
        try Task.checkCancellation()
        applePreview = result
        renderedRequest = request
      } catch {
        guard !Task.isCancelled else { return }
        appleFailure = error.localizedDescription
        failedRequest = request
      }
    }
    .toolbar {
      ToolbarItem(id: EditorToolbarConfiguration.historyID, placement: .navigation) {
        ControlGroup {
          HStack(spacing: 0) {
            historyButton("撤销", symbol: "arrow.uturn.backward", enabled: session.canUndo, action: session.undo)
            Divider().frame(height: 16)
            historyButton("重做", symbol: "arrow.uturn.forward", enabled: session.canRedo, action: session.redo)
          }
        } label: {
          Text("撤销/重做")
        }
      }
      ToolbarItem(placement: .primaryAction) {
        Button(session.project.layers.isEmpty ? "打开…" : "添加图层…", systemImage: "plus", action: session.choose)
          .help("添加图层或打开项目")
      }
      toolbarGap
      ToolbarItem(placement: .primaryAction) {
        Button("批量导出…", systemImage: "square.stack.3d.down.right") { batchSheet = true }
          .help("将当前模板应用到一批素材")
      }
      toolbarGap
      ToolbarItem(placement: .primaryAction) {
        Button("保存项目…", systemImage: "square.and.arrow.down", action: session.saveProject)
          .disabled(session.project.layers.isEmpty)
      }
    }
    .disabled(session.busy)
    .sheet(isPresented: $batchSheet) {
      BatchView(batch: BatchSession(template: session.project, format: session.format))
    }
    .sheet(isPresented: $textSheet) {
      VStack(alignment: .leading, spacing: 16) {
        Text("文字与 Emoji").font(.headline)
        TextField("图层文字", text: $textDraft)
        HStack {
          Spacer()
          Button("取消") { textSheet = false }.keyboardShortcut(.cancelAction)
          Button("应用") {
            if let id = editingText {
              session.selected = id
              session.editLayer {
                $0.name = textDraft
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
      }.padding(20).frame(width: 320)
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
    VStack(alignment: .leading, spacing: 12) {
      Text("画布").font(.headline)
      if session.format.layered {
        Picker("样式", selection: $generation) {
          Text("macOS 26").tag(26)
          Text("macOS 27").tag(27)
        }.pickerStyle(.segmented)
        ColorPicker("背景", selection: color(setting(\.background)), supportsOpacity: false)
      } else {
        if session.project.template.systemIcon == .folder {
          Picker("文件夹构图", selection: setting(\.template)) {
            Text("徽标").tag(IconTemplate.finderBadge)
            Text("着色").tag(IconTemplate.finderTinted)
            Text("封面").tag(IconTemplate.finderCover)
          }.pickerStyle(.segmented)
        }
        if session.project.template == .original {
          Toggle("透明背景", isOn: setting(\.transparent))
        }
        if [.tile, .folder, .document, .documentCover, .finderTinted, .usb, .sdCard].contains(
          session.project.template)
          || (session.project.template == .original && !session.project.transparent)
        {
          ColorPicker("背景色", selection: color(setting(\.background)), supportsOpacity: false)
        }
      }
      adjustment("边缘留白（适用所有图层）", setting(\.padding), 0...0.4)
      Divider()
      HStack {
        Text("图层").font(.headline)
        Spacer()
        Button("添加文字…") { editText(nil) }
          .disabled(session.project.layers.count >= IconProject.layerLimit)
      }
      ForEach(session.project.layers.reversed()) { layer in
        Button {
          session.selected = layer.id
        } label: {
          HStack {
            Label(layer.name, systemImage: symbol(layer)).lineLimit(1).truncationMode(.middle)
            if session.selected == layer.id {
              Image(systemName: "checkmark").accessibilityHidden(true)
            }
          }
          .frame(maxWidth: .infinity, alignment: .leading).padding(6)
          .background(
            session.selected == layer.id ? Color.accentColor.opacity(0.18) : .clear,
            in: RoundedRectangle(cornerRadius: 5))
        }.buttonStyle(.plain).accessibilityAddTraits(
          session.selected == layer.id ? .isSelected : [])
      }
      if let layer = session.layer,
        let index = session.project.layers.firstIndex(where: { $0.id == layer.id })
      {
        HStack {
          Button("上移") { session.move(1) }.disabled(index == session.project.layers.count - 1)
          Button("下移") { session.move(-1) }.disabled(index == 0)
          Spacer()
          Button("删除图层", action: session.deleteSelectedLayer)
        }
        Divider()
        if case .text(let text) = layer.content {
          Button("编辑文字…") { editText(text) }
          ColorPicker("文字颜色", selection: color(layerSetting(\.ink, layer)), supportsOpacity: false)
        } else {
          if session.format.layered
            || ![.finderCover, .documentCover].contains(session.project.template)
          {
            let available = session.cropAvailability[layer.id]
            if available == true {
              Toggle("填满并裁切", isOn: layerSetting(\.fillFrame, layer))
                .accessibilityHint("等比放大素材，裁掉超出画框的部分。")
            } else {
              DisabledCropToggle(reason: available == nil
                ? "正在检查素材与画框的宽高比。" : "素材与画框的宽高比相同，填满后无需裁切。")
            }
          }
          Toggle("移除左上角纯色", isOn: layerSetting(\.removeBackground, layer))
        }
        if session.format.layered {
          Toggle(
            "图标图层着色",
            isOn: Binding(
              get: { layer.composerTint != nil },
              set: { enabled in
                session.editLayer { $0.composerTint = enabled ? Ink(0, 136, 255) : nil }
              }))
          if let tint = layer.composerTint {
            ColorPicker(
              "图层填色",
              selection: color(
                Binding(
                  get: { layer.composerTint ?? tint },
                  set: { ink in session.editLayer { $0.composerTint = ink } })),
              supportsOpacity: false)
          }
        }
        adjustment("缩放（仅适用当前选中图层）", layerSetting(\.scale, layer), 0.1...4)
        adjustment("水平位置", layerSetting(\.x, layer), -1...1)
        adjustment("垂直位置", layerSetting(\.y, layer), -1...1)
        adjustment("不透明度", layerSetting(\.opacity, layer), 0...1)
      }
      if !session.project.layers.isEmpty {
        Divider()
        Button("清除画布", action: session.clear)
      }
    }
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
    Binding(
      get: { (session.layer ?? layer)[keyPath: key] },
      set: { value in session.editLayer { $0[keyPath: key] = value } })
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

  private func adjustment(_ name: String, _ value: Binding<Double>, _ range: ClosedRange<Double>)
    -> some View
  {
    VStack(spacing: 2) {
      HStack {
        Text(name)
        Spacer()
        Text(value.wrappedValue, format: .percent.precision(.fractionLength(0))).monospacedDigit()
      }
      Slider(value: value, in: range, onEditingChanged: session.groupEdits).accessibilityLabel(name)
    }
  }
}

private struct EditorToolbarConfiguration: NSViewRepresentable {
  static let historyID = "edit-history"

  func makeNSView(context: Context) -> ToolbarView { ToolbarView() }
  func updateNSView(_ view: ToolbarView, context: Context) {}

  final class ToolbarView: NSView {
    private var observation: NSKeyValueObservation?

    override func viewDidMoveToWindow() {
      super.viewDidMoveToWindow()
      guard let window else {
        observation = nil
        configure(nil)
        return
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

struct FinderIconHelp: View {
  @State private var showingHelp = false

  var body: some View {
    Button("如何使用导出的图标", systemImage: "questionmark.circle") { showingHelp.toggle() }
      .labelStyle(.iconOnly)
      .buttonStyle(.borderless)
      .help("如何使用导出的图标")
      .popover(isPresented: $showingHelp, arrowEdge: .top) {
        VStack(alignment: .leading, spacing: 10) {
          Text("在 Finder 中更换图标").font(.headline)
          Text("1. 用「预览」打开导出的 PNG，按 ⌘A 全选图像，再按 ⌘C 拷贝。")
          Text("2. 在 Finder 中选中要更换图标的应用、文件或文件夹，按 ⌘I 打开「显示简介」。")
          Text("3. 点选简介窗口左上角、名称旁的小图标，按 ⌘V 粘贴。")
          Text("如果导出的是「应用图标 ZIP」，先解压，用 Icon Composer 打开 .icon 并导出所需外观的 PNG，再按以上步骤操作。")
            .font(.callout).foregroundStyle(.secondary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding().frame(width: 310)
      }
  }
}

private struct Checkerboard: View {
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
