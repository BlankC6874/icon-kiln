import IconKilnCore
import SwiftUI

struct BatchView: View {
  @StateObject var batch: BatchSession
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text(localized("Batch Export")).font(.title2)
      Text(localized("Each input replaces the bottom image layer and keeps the other layers and settings. Choose up to 32 items, with a combined output limit of 256 MiB."))
        .fixedSize(horizontal: false, vertical: true)
      HStack {
        Text(localized("Format · ") + batch.format.title)
        Spacer()
        Button(batch.rows.isEmpty ? localized("Choose Inputs…") : localized("Choose New Batch…")) { batch.choose() }
          .keyboardShortcut("o").disabled(batch.running || batch.saving)
      }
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
          Button(localized("Close")) { dismiss() }.keyboardShortcut(.cancelAction).disabled(batch.saving)
        }
      }
    }.padding(18).frame(minWidth: 540, idealWidth: 580, minHeight: 340)
      .interactiveDismissDisabled(batch.running || batch.saving)
  }
}
