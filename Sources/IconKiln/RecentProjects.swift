import Foundation

struct RecentProjects {
  private static let key = "recentProjectPaths"
  private static let limit = 10
  private let defaults: UserDefaults?
  private(set) var urls: [URL] = []

  init(defaults: UserDefaults?) {
    self.defaults = defaults
    // Build the menu without accessing files, including those on offline volumes.
    for path in defaults?.stringArray(forKey: Self.key) ?? [] where path.hasPrefix("/") {
      let url = URL(fileURLWithPath: path, isDirectory: false).standardized
      guard url.pathExtension.lowercased() == "iconkiln", !urls.contains(url) else { continue }
      urls.append(url)
      if urls.count == Self.limit { break }
    }
  }

  func title(for url: URL) -> String {
    let name = url.lastPathComponent
    guard urls.contains(where: { $0 != url && $0.lastPathComponent == name }) else { return name }
    let parent = url.deletingLastPathComponent().path as NSString
    return "\(name) — \(parent.abbreviatingWithTildeInPath)"
  }

  mutating func record(_ url: URL) {
    guard url.isFileURL, url.pathExtension.lowercased() == "iconkiln" else { return }
    let project = url.standardized
    urls.removeAll { $0 == project }
    urls.insert(project, at: 0)
    if urls.count > Self.limit { urls.removeLast() }
    persist()
  }

  mutating func remove(_ url: URL) {
    urls.removeAll { $0 == url.standardized }
    persist()
  }

  mutating func clear() {
    urls.removeAll()
    defaults?.removeObject(forKey: Self.key)
  }

  private func persist() {
    defaults?.set(urls.map(\.path), forKey: Self.key)
  }
}
