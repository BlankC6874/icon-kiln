import IconKilnCore
import SwiftUI

@MainActor
final class CompositionPresets: ObservableObject {
  private let defaults: UserDefaults
  private static let key = "compositionPresets.v1"
  @Published private var entries: [String: Data] {
    didSet { defaults.set(entries, forKey: Self.key) }
  }

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    entries = defaults.dictionary(forKey: Self.key) as? [String: Data] ?? [:]
  }

  var names: [String] { entries.keys.sorted { $0.localizedStandardCompare($1) == .orderedAscending } }

  func contains(_ name: String) -> Bool {
    entries.keys.contains { $0.localizedCaseInsensitiveCompare(name) == .orderedSame }
  }

  func save(_ project: IconProject, as draft: String) throws {
    guard let name = EditorSession.layerName(draft), !contains(name) else {
      throw EditorError.message(localized("Choose a different preset name."))
    }
    entries[name] = try PropertyListEncoder().encode(IconProject.Preset(project))
  }

  func delete(_ name: String) {
    entries[name] = nil
  }

  func apply(_ name: String, to session: EditorSession) throws {
    guard !session.busy, session.pendingProject == nil else { return }
    guard let data = entries[name],
      let preset = try? PropertyListDecoder().decode(IconProject.Preset.self, from: data)
    else { throw EditorError.message(localized("This preset could not be read.")) }
    let result = try preset.applying(to: session.project)
    session.edit { $0 = result }
    session.status = localized("Applied preset “\(name)”.")
  }
}

struct CompositionPresetMenu: View {
  @ObservedObject var session: EditorSession
  @Binding var saving: Bool
  @StateObject private var presets = CompositionPresets()
  @State private var draft = ""
  @State private var problem = ""
  @State private var showingProblem = false
  @State private var deleting: String?

  var body: some View {
    let names = presets.names
    Menu(localized("Presets")) {
      Button(localized("Save Preset…")) {
        draft = ""
        problem = ""
        saving = true
      }
      if !names.isEmpty {
        Section(localized("Apply")) {
          ForEach(names, id: \.self) { name in
            Button(name) {
              do { try presets.apply(name, to: session) }
              catch {
                problem = error.localizedDescription
                showingProblem = true
              }
            }
          }
        }
        Divider()
        Menu(localized("Delete Preset…")) {
          ForEach(names, id: \.self) { name in
            Button(name) { deleting = name }
          }
        }
      }
    }
    .fixedSize()
    .help(localized("Reuse the canvas, export options and layer settings with different artwork."))
    .disabled(session.busy || session.pendingProject != nil)
    .sheet(isPresented: $saving) { saveSheet.modifier(WindowAppearance()) }
    .alert(localized("Could not apply preset"), isPresented: $showingProblem) {
      Button(localized("OK")) {}
    } message: { Text(problem) }
    .alert(localized("Delete preset “\(deleting ?? "")”?"), isPresented: Binding(
      get: { deleting != nil }, set: { if !$0 { deleting = nil } }
    ), presenting: deleting) { name in
      Button(localized("Delete"), role: .destructive) { presets.delete(name) }
      Button(localized("Cancel"), role: .cancel) {}
    } message: { _ in
      Text(localized("This removes the preset from this Mac. Your projects stay unchanged."))
    }
  }

  private var saveSheet: some View {
    let name = EditorSession.layerName(draft)
    let duplicate = name.map(presets.contains) ?? false
    return VStack(alignment: .leading, spacing: 12) {
      Text(localized("Save Preset")).font(.headline)
      Text(session.project.layers.isEmpty
        ? localized("Save the canvas and export options on this Mac. Apply them to any project.")
        : localized("Save canvas, export and layer settings on this Mac. Use the same layer types in the same order. Images and text stay in the project."))
        .fixedSize(horizontal: false, vertical: true)
      TextField(localized("Preset Name"), text: $draft)
      if duplicate || (name == nil && !draft.isEmpty) {
        Text(localized("Choose a different preset name.")).foregroundStyle(.secondary)
      } else if !problem.isEmpty {
        Text(problem)
      }
      HStack {
        Spacer()
        Button(localized("Cancel")) { saving = false }.keyboardShortcut(.cancelAction)
        Button(localized("Save")) {
          guard let name else { return }
          do {
            try presets.save(session.project, as: name)
            session.status = localized("Saved preset “\(name)”.")
            saving = false
          } catch {
            problem = error.localizedDescription
          }
        }.keyboardShortcut(.defaultAction).disabled(name == nil || duplicate)
      }
    }.padding(20).frame(width: 360)
  }
}
