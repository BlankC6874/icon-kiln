import XCTest
@testable import IconKiln

final class AppSettingsTests: XCTestCase {
  private let releases = "https://github.com/BlankC6874/icon-kiln/releases"

  @MainActor
  func testUpdatesAreOptInAndRecoverAfterGoingOffline() async throws {
    let suite = UUID().uuidString
    let preferences = try XCTUnwrap(UserDefaults(suiteName: suite))
    defer { preferences.removePersistentDomain(forName: suite) }
    var requests = 0
    let published = try XCTUnwrap(URL(string: releases + "/tag/v1.0.10"))
    let fetch: (URLRequest) async throws -> URLResponse = { request in
      requests += 1
      XCTAssertEqual(request.httpMethod, "HEAD")
      XCTAssertEqual(request.url?.absoluteString, self.releases + "/latest")
      if requests == 1 { throw URLError(.notConnectedToInternet) }
      return try XCTUnwrap(HTTPURLResponse(url: published, statusCode: 200, httpVersion: nil, headerFields: nil))
    }
    let manual = ReleaseUpdates(installedVersion: "1.0.2", preferences: preferences, response: fetch)
    await manual.checkAtLaunch()
    XCTAssertEqual(manual.result, .idle)
    XCTAssertEqual(requests, 0)
    await manual.check()
    XCTAssertEqual(manual.result, .unavailable)
    await manual.check()
    XCTAssertEqual(manual.result, .available("v1.0.10", published))
    preferences.set(true, forKey: ReleaseUpdates.automaticKey)
    let automatic = ReleaseUpdates(installedVersion: "1.0.10", preferences: preferences, response: fetch)
    await automatic.checkAtLaunch()
    await automatic.checkAtLaunch()
    XCTAssertEqual(automatic.result, .current("1.0.10"))
    XCTAssertEqual(requests, 3)
  }

  @MainActor
  func testUpdateCheckRejectsInvalidDestinationsAndPrereleases() async throws {
    for (target, status) in [
      (releases + "/tag/v1.0.3-beta", 200), (releases + "/tag/v1.0.3", 404),
      ("https://example.org/BlankC6874/icon-kiln/releases/tag/v1.0.3", 200),
      (releases + "/latest", 200), (releases + "/tag/v1.2", 200)
    ] {
      let url = try XCTUnwrap(URL(string: target))
      let updates = ReleaseUpdates(installedVersion: "1.0.2") { _ in
        try XCTUnwrap(HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil))
      }
      await updates.check()
      XCTAssertEqual(updates.result, .unavailable, target)
    }
  }
}
