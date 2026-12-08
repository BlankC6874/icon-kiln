import AppKit
import SwiftUI
import UniformTypeIdentifiers
import IconKilnCore

@main
struct IconKilnApp: App {
    var body: some Scene {
        Window("Icon Kiln", id: "editor") {
            EditorView()
        }
        .defaultSize(width: 640, height: 480)
    }
}

private struct EditorView: View {
    @State private var source: PNGIcon?
    @State private var name = ""
    @State private var size = 256
    @State private var rendered: Data?
    @State private var busy = false
    @State private var status = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("PNG 图标").font(.title.bold())
                Spacer()
                Button("选择 PNG…", action: choose).keyboardShortcut("o")
            }
            ZStack {
                if let rendered, let image = NSImage(data: rendered) {
                    Checkerboard().accessibilityHidden(true)
                    Image(nsImage: image).resizable().interpolation(.high).scaledToFit()
                        .accessibilityLabel("透明 PNG 预览")
                } else {
                    ContentUnavailableView("选择 PNG 图片", systemImage: "photo",
                        description: Text("图片在这台 Mac 上处理。最多 8 MiB、1600 万像素。"))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.quaternary.opacity(0.4)).clipShape(RoundedRectangle(cornerRadius: 8))
            if !name.isEmpty { Text(name).lineLimit(1).truncationMode(.middle) }
            HStack {
                Picker("输出尺寸", selection: $size) {
                    ForEach(PNGIcon.sizes, id: \.self) { edge in
                        Text("\(edge) × \(edge)").tag(edge)
                    }
                }.fixedSize()
                Spacer()
                Button("清除", action: clear).disabled(source == nil)
                Button("导出 PNG…", action: save)
                    .keyboardShortcut("s").disabled(rendered == nil)
            }
            Text(busy ? "正在处理…" : status.isEmpty ? "等比缩放，透明留白。" : status)
                .font(.callout).foregroundStyle(.secondary)
        }
        .padding(24).frame(minWidth: 500, minHeight: 390)
        .disabled(busy)
        .onChange(of: size) { _, edge in
            guard let source else { return }
            process(file: nil, existing: source, edge: edge)
        }
    }

    private func choose() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.png]
        panel.canChooseDirectories = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        process(file: url, existing: nil, edge: size)
    }

    private func process(file: URL?, existing: PNGIcon?, edge: Int) {
        busy = true
        Task { @MainActor in
            defer { busy = false }
            do {
                let (input, output) = try await Task.detached(priority: .userInitiated) {
                    let input: PNGIcon
                    if let file { input = try PNGIcon(file: file) }
                    else if let existing { input = existing }
                    else { throw PNGError.invalidFile }
                    return (input, try input.render(size: edge))
                }.value
                source = input
                rendered = output
                if let file { name = file.lastPathComponent }
                status = "预览已更新，可以导出。"
            } catch {
                if file == nil { rendered = nil }
                status = error.localizedDescription
            }
        }
    }

    private func save() {
        guard let rendered else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.nameFieldStringValue = "icon-\(size).png"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try rendered.write(to: url, options: .atomic)
            status = "已保存 \(url.lastPathComponent)"
        } catch { status = error.localizedDescription }
    }

    private func clear() {
        source = nil
        rendered = nil
        name = ""
        status = "已清除当前图片。"
    }
}

private struct Checkerboard: View {
    var body: some View {
        Canvas { ctx, size in
            let tile = 12
            for y in stride(from: 0, to: Int(size.height.rounded(.up)), by: tile) {
                for x in stride(from: (y / tile % 2) * tile, to: Int(size.width.rounded(.up)), by: tile * 2) {
                    ctx.fill(Path(CGRect(x: x, y: y, width: tile, height: tile)), with: .color(.gray.opacity(0.15)))
                }
            }
        }
    }
}
