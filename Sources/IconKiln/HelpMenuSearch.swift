import AppKit

final class HelpMenuSearch: NSObject, NSUserInterfaceItemSearching {
  private let open: @MainActor (HelpTopic, String) -> Void

  init(open: @escaping @MainActor (HelpTopic, String) -> Void) {
    self.open = open
  }

  // AppKit can search on a background thread. Keep the query with its result
  // so choosing it opens the same match even after another search.
  private final class Result: NSObject {
    let topic: HelpTopic
    let query: String

    init(topic: HelpTopic, query: String) {
      self.topic = topic
      self.query = query
    }
  }

  func searchForItems(withSearch searchString: String, resultLimit: Int,
                      matchedItemHandler handleMatchedItems: @escaping ([Any]) -> Void) {
    guard resultLimit > 0, !searchString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
      handleMatchedItems([])
      return
    }
    let matches = HelpTopic.matches(for: searchString).prefix(resultLimit)
    handleMatchedItems(matches.map { Result(topic: $0.topic, query: searchString) })
  }

  func localizedTitles(forItem item: Any) -> [String] {
    guard let result = item as? Result else { return [] }
    return [result.topic.title]
  }

  func performAction(forItem item: Any) {
    guard let result = item as? Result else { return }
    Task { @MainActor in open(result.topic, result.query) }
  }

  func showAllHelpTopics(forSearch searchString: String) {
    let first = HelpTopic.matches(for: searchString).first?.topic ?? .start
    Task { @MainActor in open(first, searchString) }
  }
}
