import IconKilnCore
import SwiftUI

struct BatchView: View {
  @StateObject var batch: BatchSession
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text("批量导出").font(.title2)
      Text("每张素材替换画布最底部的图像层，保留其他图层与编辑参数。每批最多 32 项，成品合计限 256 MiB。")
        .fixedSize(horizontal: false, vertical: true)
      HStack {
        Text("格式 · " + batch.format.rawValue)
        Spacer()
        Button(batch.rows.isEmpty ? "选择素材…" : "选择新一批…") { batch.choose() }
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
            Button("重试") { batch.retry(row.id) }.disabled(batch.running || batch.saving)
              .accessibilityLabel("重试 " + row.input.source.lastPathComponent)
          }
        }
      }
      HStack {
        FinderIconHelp()
        Text(batch.message).font(.callout)
        Spacer()
        if batch.running {
          Button("取消剩余任务") { batch.cancel() }.keyboardShortcut(.cancelAction)
        } else {
          if batch.rows.contains(where: { $0.state.canRetry }) {
            Button("重试未完成项") { batch.retry() }.disabled(batch.saving)
          }
          Button("保存 ZIP…") { batch.save() }.keyboardShortcut("s")
            .disabled(batch.successes == 0 || batch.saving)
          Button("关闭") { dismiss() }.keyboardShortcut(.cancelAction).disabled(batch.saving)
        }
      }
    }.padding(18).frame(minWidth: 540, idealWidth: 580, minHeight: 340)
      .interactiveDismissDisabled(batch.running || batch.saving)
  }
}
