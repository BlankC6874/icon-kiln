import Foundation
import IconKilnCore
import SwiftUI

@MainActor
final class ReleaseUpdates: ObservableObject {
  struct Update: Equatable {
    let version: String
    let build: String?
    let url: URL

    var message: String {
      if let build { return localized("Version \(version) (build \(build)) is available.") }
      return localized("Version \(version) is available.")
    }
  }

  enum Result: Equatable {
    case idle, checking, current(String), available(Update), unavailable
  }

  static let automaticKey = "checkForUpdatesAtLaunch"
  let installedVersion: String?
  let installedBuild: String?
  private let response: (URLRequest) async throws -> (Data, URLResponse)
  private let preferences: UserDefaults
  @Published private(set) var result = Result.idle
  private var checkedAtLaunch = false

  init(
    installedVersion: String? = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
    installedBuild: String? = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String,
    preferences: UserDefaults = .standard,
    response: @escaping (URLRequest) async throws -> (Data, URLResponse) = { request in
      let (bytes, reply) = try await URLSession.shared.bytes(for: request)
      var data = Data()
      for try await byte in bytes {
        guard data.count < 64 * 1024 else { throw URLError(.dataLengthExceedsMaximum) }
        data.append(byte)
      }
      return (data, reply)
    }
  ) {
    self.installedVersion = installedVersion
    self.installedBuild = installedBuild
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
    do {
      result = try await latestRelease()
    } catch {
      result = .unavailable
    }
  }

  private func latestRelease() async throws -> Result {
    let releases = "https://github.com/BlankC6874/icon-kiln/releases"
    var request = URLRequest(url: URL(string: releases + "/latest")!,
      cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
    request.httpMethod = "HEAD"
    let (_, reply) = try await response(request)
    guard let http = reply as? HTTPURLResponse, http.statusCode == 200, let url = http.url,
      let installedVersion, let installed = numbers(installedVersion),
      url.lastPathComponent.hasPrefix("v"),
      url.absoluteString == releases + "/tag/" + url.lastPathComponent
    else { return .unavailable }

    let tag = url.lastPathComponent
    let version = String(tag.dropFirst())
    guard let published = numbers(version) else { return .unavailable }
    if installed.lexicographicallyPrecedes(published) {
      return .available(Update(version: tag, build: nil, url: url))
    }
    guard installed == published else { return .current(installedVersion) }

    // Same-version releases reuse their tag. Check the plist packaged from that tag, never main.
    guard let installedBuild, let local = numbers(installedBuild, isBuild: true),
      let metadata = URL(string: "https://raw.githubusercontent.com/BlankC6874/icon-kiln/refs/tags/\(tag)/macos/Info.plist")
    else { return .unavailable }
    var lookup = URLRequest(url: metadata, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
    lookup.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
    let (data, metadataReply) = try await response(lookup)
    guard let file = metadataReply as? HTTPURLResponse, file.statusCode == 200, file.url == metadata,
      let info = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
      info["CFBundleIdentifier"] as? String == "io.github.blankc6874.iconkiln",
      info["CFBundleShortVersionString"] as? String == version,
      let build = info["CFBundleVersion"] as? String,
      let remote = numbers(build, isBuild: true)
    else { return .unavailable }
    return local.lexicographicallyPrecedes(remote)
      ? .available(Update(version: version, build: build, url: url)) : .current(installedVersion)
  }

  private func numbers(_ value: String, isBuild: Bool = false) -> [Int]? {
    let parts = value.split(separator: ".", omittingEmptySubsequences: false)
    guard (isBuild ? (1...3).contains(parts.count) : parts.count == 3),
      parts.allSatisfy({ !$0.isEmpty && $0.utf8.allSatisfy { (48...57).contains($0) } })
    else { return nil }
    let numbers = parts.compactMap { Int($0) }
    guard numbers.count == parts.count else { return nil }
    // CFBundleVersion permits omitted minor and patch components.
    return numbers + Array(repeating: 0, count: 3 - numbers.count)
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
  @Environment(\.windowPalette) private var palette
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
      AppearanceSettings()
        .tabItem { Label(localized("Appearance"), systemImage: "paintpalette") }
      importSettings
        .tabItem { Label(localized("Import"), systemImage: "square.and.arrow.down") }
      previewSettings
        .tabItem { Label(localized("Preview"), systemImage: "eye") }
      updateSettings
        .tabItem { Label(localized("Updates"), systemImage: "arrow.triangle.2.circlepath") }
    }
    .formStyle(.grouped)
    .scrollContentBackground(.hidden)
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
            } else if session.hasProjectContent || session.canUndo || session.canRedo {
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
          if let version = updates.installedVersion, let build = updates.installedBuild {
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
        case .available(let update):
          HStack {
            Text(update.message)
            Link(localized("View Release"), destination: update.url).tint(palette.accent)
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
