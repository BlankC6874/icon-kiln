import IconKilnCore
import SwiftUI

struct HelpLocation {
  var topic: HelpTopic = .start
  var query = ""
}

struct HelpCommands: Commands {
  @Binding var location: HelpLocation
  @Environment(\.openWindow) private var openWindow

  var body: some Commands {
    CommandGroup(replacing: .help) {
      Button(localized("Icon Kiln Help")) { show(.start) }
      Divider()
      ForEach(HelpTopic.allCases, id: \.self) { topic in
        Button(topic.title) { show(topic) }
      }
    }
  }

  private func show(_ topic: HelpTopic) {
    location = HelpLocation(topic: topic)
    openWindow(id: HelpGuide.windowID)
  }
}

struct HelpGuide: View {
  static let windowID = "help-guide"
  @Binding var location: HelpLocation

  var body: some View {
    let query = location.query.trimmingCharacters(in: .whitespacesAndNewlines)
    let matches = HelpTopic.matches(for: query)
    let selected = matches.first { $0.topic == location.topic } ?? matches.first
    NavigationSplitView {
      List(selection: Binding<HelpTopic?>(
        get: { selected?.topic },
        set: { if let topic = $0 { location.topic = topic } }
      )) {
        ForEach(matches, id: \.topic) { match in
          Text(match.topic.title).lineLimit(2).fixedSize(horizontal: false, vertical: true)
            .tag(match.topic)
        }
      }
      .listStyle(.sidebar)
      .navigationSplitViewColumnWidth(min: 196, ideal: 225, max: 300)
      .searchable(text: $location.query, placement: .sidebar, prompt: Text(localized("Search Help")))
    } detail: {
      if let selected {
        ScrollView {
          VStack(alignment: .leading, spacing: 20) {
            Text(selected.topic.title)
              .font(.title.bold())
              .accessibilityAddTraits(.isHeader)
            if query.isEmpty {
              switch selected.topic {
              case .start: FolderLayoutExamples(comparison: .layouts)
              case .artwork: FolderLayoutExamples(comparison: .logo)
              default: EmptyView()
              }
            }
            ForEach(selected.steps, id: \.title) { step in
              VStack(alignment: .leading, spacing: 5) {
                Text(step.title).font(.headline).accessibilityAddTraits(.isHeader)
                Text(step.detail).fixedSize(horizontal: false, vertical: true)
              }
            }
            if !query.isEmpty {
              Button(localized("Read Entire Topic")) { location = HelpLocation(topic: selected.topic) }
            }
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(24)
          .textSelection(.enabled)
        }
        .id(selected.topic)
      } else {
        ContentUnavailableView.search(text: query)
      }
    }
    .frame(minWidth: 640, minHeight: 370)
  }
}
