import Foundation
import IconKilnCore
import SwiftUI

@MainActor
final class ReleaseUpdates: ObservableObject {
  enum Result: Equatable {
    case idle, checking, current(String), available(String, URL), unavailable
  }

  static let automaticKey = "checkForUpdatesAtLaunch"
  let installedVersion: String?
  private let response: (URLRequest) async throws -> URLResponse
  private let preferences: UserDefaults
  @Published private(set) var result = Result.idle
  private var checkedAtLaunch = false

  init(
    installedVersion: String? = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
    preferences: UserDefaults = .standard,
    response: @escaping (URLRequest) async throws -> URLResponse = {
      try await URLSession.shared.data(for: $0).1
    }
  ) {
    self.installedVersion = installedVersion
    self.preferences = preferences
    self.response = response
  }

  func checkAtLaunch() async {
    guard !checkedAtLaunch else { return }
    checkedAtLaunch = true
    if preferences.bool(forKey: Self.automaticKey) { await check() }
  }

  func check() async {
    if case .checking = result { return }
    result = .checking
    let latest = URL(string: "https://github.com/BlankC6874/icon-kiln/releases/latest")!
    var request = URLRequest(url: latest, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
    request.httpMethod = "HEAD"
    do {
      let reply = try await response(request)
      guard let http = reply as? HTTPURLResponse, http.statusCode == 200,
        let url = http.url, url.scheme == "https", url.host == latest.host,
        url.deletingLastPathComponent().path == "/BlankC6874/icon-kiln/releases/tag",
        let installedVersion, let installed = versionNumbers(installedVersion),
        url.lastPathComponent.hasPrefix("v"),
        let published = versionNumbers(String(url.lastPathComponent.dropFirst()))
      else {
        result = .unavailable
        return
      }
      result = installed.lexicographicallyPrecedes(published)
        ? .available(url.lastPathComponent, url) : .current(installedVersion)
    } catch {
      result = .unavailable
    }
  }

  private func versionNumbers(_ version: String) -> [Int]? {
    let parts = version.split(separator: ".", omittingEmptySubsequences: false)
    guard parts.count == 3, parts.allSatisfy({ !$0.isEmpty && $0.utf8.allSatisfy { (48...57).contains($0) } })
    else { return nil }
    let numbers = parts.compactMap { Int($0) }
    return numbers.count == parts.count ? numbers : nil
  }
}

enum InterfaceLanguage: String, CaseIterable {
  case system, chinese = "zh-Hans", english = "en"

  var title: String {
    switch self {
    case .system: return localized("System Default")
    case .chinese: return "简体中文"
    case .english: return "English"
    }
  }

  static var selection: Self {
    guard let id = Bundle.main.bundleIdentifier,
      let values = UserDefaults.standard.persistentDomain(forName: id)?["AppleLanguages"] as? [String],
      let first = values.first
    else { return .system }
    if first == "en" || first.hasPrefix("en-") { return .english }
    if first == "zh-Hans" || first.hasPrefix("zh-Hans-") { return .chinese }
    return .system
  }

  func save() {
    if self == .system {
      UserDefaults.standard.removeObject(forKey: "AppleLanguages")
    } else {
      UserDefaults.standard.set([rawValue], forKey: "AppleLanguages")
    }
  }
}

enum AppIconImport {
  static let fitKey = "fitImportedAppIcons"
  static var fitEnabled: Bool {
    UserDefaults.standard.object(forKey: fitKey) as? Bool ?? true
  }
}

struct AppSettings: View {
  @ObservedObject var updates: ReleaseUpdates
  @ObservedObject var session: EditorSession
  let launchLanguage: InterfaceLanguage
  @Binding var previewPNGAtActualSize: Bool
  @State private var confirmRestart = false
  @State private var restartError: String?
  @State private var language = InterfaceLanguage.selection
  @AppStorage(ReleaseUpdates.automaticKey) private var automatic = false
  @AppStorage(AppIconImport.fitKey) private var fitAppIcons = true

  var body: some View {
    TabView {
      languageSettings
        .tabItem { Label(localized("Language"), systemImage: "globe") }
      importSettings
        .tabItem { Label(localized("Import"), systemImage: "square.and.arrow.down") }
      previewSettings
        .tabItem { Label(localized("Preview"), systemImage: "eye") }
      updateSettings
        .tabItem { Label(localized("Updates"), systemImage: "arrow.triangle.2.circlepath") }
    }
    .formStyle(.grouped)
    .frame(width: 460)
    .fixedSize(horizontal: false, vertical: true)
  }

  private var languageSettings: some View {
    Form {
      Section {
        Picker(localized("Language"), selection: Binding(
          get: { language }, set: { choice in
            choice.save()
            language = choice
          })) {
          ForEach(InterfaceLanguage.allCases, id: \.self) { Text($0.title).tag($0) }
        }
        Text(localized("Language changes take effect the next time you open Icon Kiln."))
          .font(.callout).foregroundStyle(.secondary)
        if language != launchLanguage {
          Button(localized("Restart Now")) {
            restartError = nil
            if NSApp.windows.contains(where: { $0.attachedSheet != nil }) {
              restartError = localized("Close the open sheet before restarting.")
            } else if !session.project.layers.isEmpty || session.canUndo || session.canRedo {
              confirmRestart = true
            } else {
              restart()
            }
          }
          .frame(maxWidth: .infinity, alignment: .trailing)
          .disabled(session.busy)
          .alert(localized("Save the canvas before restarting?"), isPresented: $confirmRestart) {
            Button(localized("Save and Restart…")) {
              session.saveProjectThen { url in restart(opening: url) }
            }
            Button(localized("Restart Without Saving"), role: .destructive) { restart() }
            Button(localized("Cancel"), role: .cancel) {}
          } message: {
            Text(localized("Save a project to reopen this canvas in the new language."))
          }
          if let restartError { Text(restartError).font(.callout) }
        }
      }
    }
  }

  private var importSettings: some View {
    Form {
      Toggle(localized("Automatically fit app icons"), isOn: $fitAppIcons)
        .toggleStyle(.checkbox)
      Text(localized("In App Icon, fit newly imported .app icons to the frame and use no background color by default."))
        .font(.callout).foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  private var previewSettings: some View {
    Form {
      Toggle(localized("Show PNG previews at actual size"), isOn: $previewPNGAtActualSize)
        .toggleStyle(.checkbox)
      Text(localized("For Folder, Document and Storage Media, a 128 px icon stays 128 px wide as you resize the window. Turn this off to fit the preview to the window. Export size stays the same."))
        .font(.callout).foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  private var updateSettings: some View {
    Form {
      Section {
        Toggle(localized("Check for updates at launch"), isOn: $automatic)
        HStack {
          if let version = updates.installedVersion,
            let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String {
            Text(localized("Running version: \(version) (build \(build))"))
          }
          Spacer()
          Button(localized("Check Now")) { Task { await updates.check() } }
            .disabled(isChecking)
        }
        switch updates.result {
        case .idle: EmptyView()
        case .checking: Text(localized("Checking for updates…"))
        case .current(let version): Text(localized("Icon Kiln \(version) is up to date."))
        case .available(let version, let url):
          HStack {
            Text(localized("Version \(version) is available."))
            Link(localized("View Release"), destination: url)
          }
        case .unavailable: Text(localized("Could not check for updates. Try again later."))
        }
      }
    }
  }

  private func restart(opening project: URL? = nil) {
    guard !NSApp.windows.contains(where: { $0.attachedSheet != nil }) else {
      restartError = localized("Close the open sheet before restarting.")
      return
    }
    session.relaunch(opening: project) { error in
      restartError = error.localizedDescription
    }
  }

  private var isChecking: Bool {
    if case .checking = updates.result { return true }
    return false
  }
}
