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

  private enum LeaveAction {
    case close, choose
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text(localized("Batch Export")).font(.title2)
        Spacer()
        Button(batch.rows.isEmpty ? localized("Choose Inputs…") : localized("Choose New Batch…")) { request(.choose) }
          .keyboardShortcut("o").disabled(batch.running || batch.saving)
      }
      Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 4) {
        summaryRow(localized("Template"), batch.templateDescription)
        summaryRow(localized("Format"), batch.formatDescription)
        summaryRow(localized("Layer to Replace"), batch.replacementDescription)
      }
      Text(localized("Each file creates one icon. The other layers stay in place. Choose up to 32 files per batch, with a total output limit of 256 MiB."))
        .font(.callout).foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
      List(batch.rows) { row in
        HStack {
          VStack(alignment: .leading) {
            Text(row.input.source.lastPathComponent).lineLimit(1).truncationMode(.middle)
            Text(row.input.filename + " · " + row.state.label).font(.callout)
          }.accessibilityElement(children: .combine)
          Spacer()
          if row.state.canRetry {
            Button(localized("Retry")) { batch.retry(row.id) }.disabled(batch.running || batch.saving)
              .accessibilityLabel(localized("Retry ") + row.input.source.lastPathComponent)
          }
        }
      }
      HStack {
        FinderIconHelp()
        Text(batch.message).font(.callout)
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
    }.padding(18).frame(minWidth: 540, idealWidth: 580, minHeight: 340)
      .interactiveDismissDisabled(batch.running || batch.saving || batch.hasUnsavedResults)
      .focusedSceneValue(\.closeBatch) { request(.close) }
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
