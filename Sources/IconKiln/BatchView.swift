import IconKilnCore
import SwiftUI

private struct BatchCloseAction: FocusedValueKey {
  typealias Value = () -> Void
}

extension FocusedValues {
  var closeBatch: (() -> Void)? {
    get { self[BatchCloseAction.self] }
    set { self[BatchCloseAction.self] = newValue }
  }
}

struct BatchView: View {
  @StateObject var batch: BatchSession
  @Environment(\.dismiss) private var dismiss
  @State private var pendingAction: LeaveAction?
  @State private var inspecting: BatchSession.Row?

  private enum LeaveAction {
    case close, choose
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text(localized("Batch Export")).font(.title2)
        Spacer()
        Button(batch.rows.isEmpty ? localized("Choose Inputs…") : localized("Choose New Batch…")) { request(.choose) }
          .keyboardShortcut("o").disabled(batch.running || batch.saving || batch.template.batchRequiresUnlock)
      }
      Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 4) {
        summaryRow(localized("Template"), batch.templateDescription)
        summaryRow(localized("Format"), batch.formatDescription)
        if !batch.rows.isEmpty || batch.targets.count < 2 {
          summaryRow(localized("Layer to Replace"), batch.replacementDescription)
        }
        if batch.targets.count > 1 {
          GridRow {
            let label = batch.rows.isEmpty ? localized("Layer to Replace") : localized("Next Batch")
            Text(label).foregroundStyle(.secondary)
            Picker(label, selection: $batch.replacementID) {
              ForEach(batch.targets) { target in
                Text(target.title).lineLimit(1).truncationMode(.middle).tag(Optional(target.id))
              }
            }
            .labelsHidden().pickerStyle(.menu)
            .frame(maxWidth: 300, alignment: .leading)
            .help(localized("Numbers match the layer list from top to bottom. Retries keep the original choice."))
            .disabled(batch.running || batch.saving)
          }
        }
      }
      Text(localized("Each file creates one icon. The other layers stay in place. Choose up to 32 files per batch, with a total output limit of 256 MiB."))
        .font(.callout).foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
      if batch.template.template == .adaptiveDocument {
        Text(HelpTopic.documentExportNote(batch.format))
          .font(.callout).fixedSize(horizontal: false, vertical: true)
      }
      List(batch.rows) { row in
        HStack(spacing: 10) {
          if row.state == .success {
            thumbnail(row)
          } else {
            Image(systemName: row.state.canRetry ? "exclamationmark.circle" : "photo")
              .foregroundStyle(.secondary).frame(width: 48, height: 48).accessibilityHidden(true)
          }
          VStack(alignment: .leading) {
            Text(row.input.source.lastPathComponent).lineLimit(1).truncationMode(.middle)
            Text(row.input.filename + " · " + row.state.label).font(.callout)
            if row.state == .success && batch.format.layered {
              Text(localized("Approximate Preview")).font(.caption).foregroundStyle(.secondary)
            }
          }.accessibilityElement(children: .combine)
          Spacer()
          if row.state.canRetry {
            Button(localized("Retry")) { batch.retry(row.id) }.disabled(batch.running || batch.saving)
              .accessibilityLabel(localized("Retry ") + row.input.source.lastPathComponent)
          }
        }
      }
      HStack {
        FinderIconHelp(adaptive: batch.template.template == .adaptiveDocument)
        Text(batch.message).font(.callout).lineLimit(3).truncationMode(.middle).help(batch.message)
        if let url = batch.exportedURL, !batch.saving {
          RevealExportButton(url: url, unavailable: batch.exportUnavailable)
        }
        Spacer()
        if batch.running {
          Button(localized("Cancel Remaining")) { batch.cancel() }.keyboardShortcut(.cancelAction)
        } else {
          if batch.rows.contains(where: { $0.state.canRetry }) {
            Button(localized("Retry Unfinished Items")) { batch.retry() }.disabled(batch.saving)
          }
          Button(localized("Save ZIP…")) { batch.save() }.keyboardShortcut("s")
            .disabled(batch.successes == 0 || batch.saving)
          Button(localized("Close")) { request(.close) }.keyboardShortcut(.cancelAction).disabled(batch.saving)
        }
      }
    }.padding(18).frame(minWidth: 540, idealWidth: 600, minHeight: 400, idealHeight: 460)
      .interactiveDismissDisabled(batch.running || batch.saving || batch.hasUnsavedResults)
      .focusedSceneValue(\.closeBatch) {
        if inspecting != nil { inspecting = nil } else { request(.close) }
      }
      .onChange(of: batch.rows.first?.id) { inspecting = nil }
      .sheet(item: $inspecting) { row in
        BatchPreview(batch: batch, row: row).modifier(WindowAppearance())
      }
      .alert(localized("Save completed icons before continuing?"), isPresented: Binding(
        get: { pendingAction != nil }, set: { if !$0 { pendingAction = nil } }
      ), presenting: pendingAction) { action in
        Button(action == .close ? localized("Save ZIP and Close…") : localized("Save ZIP and Choose Inputs…")) {
          batch.save { proceed(action) }
        }
        Button(action == .close ? localized("Close Without Saving") : localized("Choose Inputs Without Saving…"), role: .destructive) {
          proceed(action)
        }
        Button(localized("Cancel"), role: .cancel) {}
      } message: { _ in
        Text(localized("This batch has completed icons that have not been saved to a ZIP."))
      }
  }

  private func thumbnail(_ row: BatchSession.Row) -> some View {
    Button {
      inspecting = row
    } label: {
      Group {
        if let data = row.thumbnail, let image = NSImage(data: data) {
          Image(nsImage: image).resizable().scaledToFit().background(Checkerboard())
        } else {
          Image(systemName: "magnifyingglass")
        }
      }
      .frame(width: 48, height: 48)
      .overlay(Rectangle().stroke(.separator))
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .help(localized("Click to enlarge the preview."))
    .accessibilityLabel(localized("Preview \(row.input.filename)"))
  }

  private func summaryRow(_ label: String, _ value: String) -> some View {
    GridRow {
      Text(label).foregroundStyle(.secondary)
      Text(value).lineLimit(2).truncationMode(.middle).help(value)
    }.accessibilityElement(children: .combine)
  }

  private func request(_ action: LeaveAction) {
    guard !batch.running, !batch.saving, pendingAction == nil else { return }
    if batch.hasUnsavedResults { pendingAction = action } else { proceed(action) }
  }

  private func proceed(_ action: LeaveAction) {
    switch action {
    case .close: dismiss()
    case .choose: batch.choose()
    }
  }
}

private struct BatchPreview: View {
  @ObservedObject var batch: BatchSession
  @State var row: BatchSession.Row
  @Environment(\.dismiss) private var dismiss
  @State private var loaded: (id: UUID, image: NSImage?)?

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text(row.input.filename).font(.headline).lineLimit(1).truncationMode(.middle)
          .help(row.input.filename)
        Spacer()
        navigate(-1)
        navigate(1)
      }
      .frame(width: 384)
      ZStack {
        if let loaded, loaded.id == row.id {
          if let image = loaded.image {
            Checkerboard()
            Image(nsImage: image).resizable().scaledToFit()
              .accessibilityLabel(localized("Preview \(row.input.filename)"))
          } else {
            Text(localized("Preview unavailable. You can still save this result."))
          }
        } else {
          ProgressView(localized("Loading preview…"))
        }
      }
      .frame(width: 384, height: 384)
      .overlay(Rectangle().stroke(.separator))
      HStack {
        Text(caption).font(.callout).foregroundStyle(.secondary)
        Spacer()
        Button(localized("Close Preview")) { dismiss() }.keyboardShortcut(.cancelAction)
      }
    }
    .padding(18)
    .focusedSceneValue(\.closeBatch) { dismiss() }
    .task(id: row.id) {
      let id = row.id
      loaded = nil
      let data = await batch.preview(for: id)
      guard !Task.isCancelled, id == row.id else { return }
      loaded = (id, data.flatMap { NSImage(data: $0) })
    }
  }

  private func navigate(_ step: Int) -> some View {
    let label = step < 0 ? localized("Previous Completed Icon") : localized("Next Completed Icon")
    let target = batch.adjacentSuccess(to: row.id, step: step)
    return Button(label, systemImage: step < 0 ? "chevron.left" : "chevron.right") {
      if let target { row = target }
    }
    .keyboardShortcut(step < 0 ? .leftArrow : .rightArrow, modifiers: [])
    .labelStyle(.iconOnly)
    .help(label)
    .disabled(target == nil)
  }

  private var caption: String {
    if batch.format.layered { return localized("Approximate Preview") + " · 1024 px" }
    return batch.format == .png ? batch.formatDescription : batch.format.title + " · 1024 px"
  }
}
