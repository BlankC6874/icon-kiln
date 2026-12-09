import Foundation

/// The packaged app shares its main localization bundle with the macOS menus.
/// SwiftPM uses its resource bundle when running the tools or tests directly.
public func localized(_ text: String.LocalizationValue) -> String {
  let bundle = Bundle.main.bundleIdentifier == "io.github.blankc6874.iconkiln" ? Bundle.main : Bundle.module
  return String(localized: text, bundle: bundle)
}
