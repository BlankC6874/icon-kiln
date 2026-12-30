import XCTest
import SwiftUI
import IconKilnCore
@testable import IconKiln

final class AppSettingsTests: XCTestCase {
  func testOfflineHelpFindsEditorPasteBatchSelectionAndWindowAppearance() {
    for (topic, term) in [(HelpTopic.start, "⌘V"), (.batch, localized("Choose Inputs…")),
                          (.application, localized("Appearance")), (.layers, "Option"),
                          (.layers, localized("Trim Transparent Edges")), (.start, localized("Open Recent")),
                          (.layers, localized("Add Text Layer…")), (.batch, localized("Retry Unfinished Items")),
                          (.application, localized("Design Generation")), (.application, localized("ios.previewContent")),
                          (.application, localized("ios.systemAppearance")), (.application, localized("ios.exportArtwork"))] {
      XCTAssertTrue(HelpTopic.matches(for: term).contains { $0.topic == topic }, term)
    }
  }

  func testAdaptiveHelpExplainsManualFormatsAndFinder() {
    for term in ["macOS", "ICNS", "iconset", "1024", "Finder", ".iconkiln"] {
      XCTAssertTrue(HelpTopic.matches(for: term).contains { $0.topic == .adaptiveDocument }, term)
    }
    for format in [ExportFormat.png, .icns, .iconset] {
      let hint = HelpTopic.documentExportNote(format)
      XCTAssertTrue(hint.contains(format == .iconset ? "PNG" : format.title))
    }
  }

  func testWindowThemeAndModeAreIndependent() {
    XCTAssertNil(WindowMode.system.appearance)
    XCTAssertNil(WindowMode.system.scheme)
    XCTAssertEqual(WindowMode.dark.appearance?.name, .darkAqua)
    XCTAssertEqual(WindowMode.light.appearance?.name, .aqua)
    for mode in WindowMode.allCases {
      for scheme in [ColorScheme.light, .dark] {
        let effective = mode.scheme ?? scheme
        let native = WindowPalette(theme: .native, scheme: effective)
        let kiln = WindowPalette(theme: .kiln, scheme: effective)
        XCTAssertNil(native.controlTint)
        XCTAssertEqual(native.base, .clear)
        XCTAssertEqual(kiln.controlTint, kiln.accent)
        let expected = effective == .dark
          ? Color(.sRGB, red: 1, green: 0xAE / 255, blue: 0x41 / 255)
          : Color(red: 0.67, green: 0.225, blue: 0.09)
        XCTAssertEqual(kiln.accent, expected)
        XCTAssertNotEqual(kiln.base, kiln.panel)
      }
    }
  }

  private let releases = "https://github.com/BlankC6874/icon-kiln/releases"
  private let metadata = "https://raw.githubusercontent.com/BlankC6874/icon-kiln/refs/tags/v1.0.4/macos/Info.plist"

  private func reply(_ target: String, status: Int = 200, data: Data = Data()) throws -> (Data, URLResponse) {
    let url = try XCTUnwrap(URL(string: target))
    return (data, try XCTUnwrap(HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)))
  }

  private func plist(build: String?, version: String = "1.0.4", id: String = "io.github.blankc6874.iconkiln") throws -> Data {
    var info = ["CFBundleIdentifier": id, "CFBundleShortVersionString": version]
    info["CFBundleVersion"] = build
    return try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
  }

  @MainActor
  func testUpdatesAreOptInAndRecoverAfterGoingOffline() async throws {
    let suite = UUID().uuidString
    let preferences = try XCTUnwrap(UserDefaults(suiteName: suite))
    defer { preferences.removePersistentDomain(forName: suite) }
    var requests = 0
    let published = try XCTUnwrap(URL(string: releases + "/tag/v1.0.10"))
    let fetch: (URLRequest) async throws -> (Data, URLResponse) = { request in
      requests += 1
      XCTAssertEqual(request.httpMethod, "HEAD")
      XCTAssertEqual(request.url?.absoluteString, self.releases + "/latest")
      if requests == 1 { throw URLError(.notConnectedToInternet) }
      return try self.reply(published.absoluteString)
    }
    let manual = ReleaseUpdates(installedVersion: "1.0.2", installedBuild: "99", preferences: preferences, response: fetch)
    await manual.checkAtLaunch()
    XCTAssertEqual(manual.result, .idle)
    XCTAssertEqual(requests, 0)
    await manual.check()
    XCTAssertEqual(manual.result, .unavailable)
    await manual.check()
    XCTAssertEqual(manual.result, .available(.init(version: "v1.0.10", build: nil, url: published)))
    preferences.set(true, forKey: ReleaseUpdates.automaticKey)
    let automatic = ReleaseUpdates(installedVersion: "1.1.0", installedBuild: "1", preferences: preferences, response: fetch)
    await automatic.checkAtLaunch()
    await automatic.checkAtLaunch()
    XCTAssertEqual(automatic.result, .current("1.1.0"))
    XCTAssertEqual(requests, 3)
  }

  @MainActor
  func testEqualVersionsCompareNumericBuildComponents() async throws {
    let url = try XCTUnwrap(URL(string: releases + "/tag/v1.0.4"))
    for (local, remote, newer) in [
      ("6", "7", true), ("7", "7", false), ("8", "7", false), ("9", "10", true),
      ("10", "9", false), ("7", "7.0.0", false), ("7.9", "7.10", true), ("7.1.1", "7.1", false)
    ] {
      var methods: [String] = []
      let updates = ReleaseUpdates(installedVersion: "1.0.4", installedBuild: local) { request in
        methods.append(request.httpMethod ?? "")
        XCTAssertEqual(request.cachePolicy, .reloadIgnoringLocalCacheData)
        if request.httpMethod == "HEAD" { return try self.reply(url.absoluteString) }
        XCTAssertEqual(request.url?.absoluteString, self.metadata)
        XCTAssertEqual(request.value(forHTTPHeaderField: "Cache-Control"), "no-cache")
        return try self.reply(self.metadata, data: self.plist(build: remote))
      }
      await updates.check()
      XCTAssertEqual(methods, ["HEAD", "GET"])
      let available = ReleaseUpdates.Update(version: "1.0.4", build: remote, url: url)
      XCTAssertEqual(updates.result, newer ? .available(available) : .current("1.0.4"), "\(local) vs \(remote)")
    }
  }

  @MainActor
  func testAutomaticCheckReadsBuildOnceAndManualRetryRefreshesTheSameTag() async throws {
    let suite = UUID().uuidString
    let preferences = try XCTUnwrap(UserDefaults(suiteName: suite))
    defer { preferences.removePersistentDomain(forName: suite) }
    preferences.set(true, forKey: ReleaseUpdates.automaticKey)
    let url = try XCTUnwrap(URL(string: releases + "/tag/v1.0.10"))
    var lookups = 0
    let updates = ReleaseUpdates(installedVersion: "1.0.10", installedBuild: "7", preferences: preferences) { request in
      if request.httpMethod == "HEAD" { return try self.reply(url.absoluteString) }
      lookups += 1
      if lookups == 2 { throw URLError(.timedOut) }
      let file = self.metadata.replacingOccurrences(of: "v1.0.4", with: "v1.0.10")
      XCTAssertEqual(request.url?.absoluteString, file)
      let data = try self.plist(build: lookups == 1 ? "7" : "8", version: "1.0.10")
      return try self.reply(file, data: data)
    }
    await updates.checkAtLaunch()
    await updates.checkAtLaunch()
    XCTAssertEqual(lookups, 1)
    XCTAssertEqual(updates.result, .current("1.0.10"))
    await updates.check()
    XCTAssertEqual(updates.result, .unavailable)
    await updates.check()
    XCTAssertEqual(updates.result, .available(.init(version: "1.0.10", build: "8", url: url)))
  }

  @MainActor
  func testUnavailableWhenBuildCannotBeVerified() async throws {
    let valid = try plist(build: "8")
    let invalid: [(String, Int, Data)] = try [
      (metadata, 404, valid), (metadata, 200, Data("bad data".utf8)),
      (metadata.replacingOccurrences(of: "refs/tags/v1.0.4", with: "main"), 200, valid),
      (metadata, 200, plist(build: "8", version: "1.0.5")), (metadata, 200, plist(build: "8", id: "other"))
    ]
    let badBuilds: [String?] = [nil, "", "-1", "1..2", "2.", "7b1", "1.2.3.4", String(repeating: "9", count: 40)]
    for (target, status, data) in invalid + (try badBuilds.map { (metadata, 200, try plist(build: $0)) }) {
      let updates = ReleaseUpdates(installedVersion: "1.0.4", installedBuild: "7") { request in
        if request.httpMethod == "HEAD" { return try self.reply(self.releases + "/tag/v1.0.4") }
        return try self.reply(target, status: status, data: data)
      }
      await updates.check()
      XCTAssertEqual(updates.result, .unavailable)
    }
    for build in badBuilds {
      let updates = ReleaseUpdates(installedVersion: "1.0.4", installedBuild: build) { request in
        XCTAssertEqual(request.httpMethod, "HEAD")
        return try self.reply(self.releases + "/tag/v1.0.4")
      }
      await updates.check()
      XCTAssertEqual(updates.result, .unavailable)
    }
  }

  @MainActor
  func testUpdateCheckRejectsInvalidDestinationsAndPrereleases() async throws {
    for (target, status) in [
      (releases + "/tag/v1.0.3-beta", 200), (releases + "/tag/v1.0.3", 404),
      ("https://example.org/BlankC6874/icon-kiln/releases/tag/v1.0.3", 200),
      (releases + "/tag/v1.0.3?other=1", 200), (releases + "/tag/v1.0.3/", 200),
      (releases + "/latest", 200), (releases + "/tag/v1.2", 200)
    ] {
      let updates = ReleaseUpdates(installedVersion: "1.0.2") { _ in
        try self.reply(target, status: status)
      }
      await updates.check()
      XCTAssertEqual(updates.result, .unavailable, target)
    }
  }
}
