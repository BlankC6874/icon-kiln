import AppKit
import Darwin
import IconKilnCore

/// Preparing a confirmation is read-only. The destination always comes from
/// the user's file panel, never from the project or a bundle-ID lookup.
@MainActor
struct AppIconRestoration {
  let target: URL
  private let before: Snapshot
  private let image: NSImage?

  init(target: URL, backup: AppIconBackup?) throws {
    self.target = target
    before = try Snapshot(target)
    if let backup {
      try backup.validate()
      let matches: Bool
      switch (backup.bundleIdentifier, before.identifier) {
      case let (saved?, current?): matches = saved.lowercased() == current.lowercased()
      case (nil, nil): matches = backup.name.lowercased() == target.lastPathComponent.lowercased()
      default: matches = false
      }
      guard matches else { throw EditorError.message(localized("restore.mismatch")) }
      guard let original = NSImage(data: backup.png) else { throw PNGError.invalidFile }
      image = original
    } else {
      image = nil
    }
  }

  func apply() throws {
    guard (try? Snapshot(target)) == before else {
      throw EditorError.message(localized("restore.changed"))
    }
    if image == nil && !before.custom { return }
    guard NSWorkspace.shared.setIcon(image, forFile: target.path, options: []),
      AppIconBackup.hasCustomIcon(at: target) == (image != nil)
    else { throw EditorError.message(localized("restore.failed")) }
  }

  private struct Snapshot: Equatable {
    let identifier: String?
    let custom: Bool
    let app, info, executable: Stamp
    let icon: Stamp?

    init(_ url: URL) throws {
      let invalid = EditorError.message(localized("Choose a valid Mac application (.app)."))
      let fm = FileManager.default
      guard url.isFileURL, url.pathExtension.lowercased() == "app",
        let app = Stamp(url, type: S_IFDIR),
        (try? url.resourceValues(forKeys: [.isApplicationKey]).isApplication) == true,
        let info = Stamp(url.appendingPathComponent("Contents/Info.plist")),
        // Read the current metadata rather than a cached Bundle at this path.
        let values = CFBundleCopyInfoDictionaryForURL(url as CFURL) as? [String: Any],
        values["CFBundlePackageType"] as? String == "APPL",
        let name = values["CFBundleExecutable"] as? String,
        !name.isEmpty, !name.contains("/"), !name.contains("\0")
      else { throw invalid }
      let binary = url.appendingPathComponent("Contents/MacOS").appendingPathComponent(name)
        .resolvingSymlinksInPath()
      guard binary.path.hasPrefix(url.resolvingSymlinksInPath().path + "/"),
        let executable = Stamp(binary), fm.isExecutableFile(atPath: binary.path)
      else { throw invalid }
      let unwritable = EditorError.message(localized("restore.unwritable"))
      guard fm.isWritableFile(atPath: url.path),
        let custom = AppIconBackup.hasCustomIcon(at: url)
      else { throw unwritable }
      // Finder stores the custom image in the resource fork of Icon<CR>.
      // Reject links and unrelated files here even if the app itself is real.
      let resource = url.appendingPathComponent("Icon\r")
      var file = stat()
      if lstat(resource.path, &file) == 0 {
        guard custom, (file.st_mode & S_IFMT) == S_IFREG, file.st_nlink == 1, file.st_size == 0,
          fm.isWritableFile(atPath: resource.path) else { throw unwritable }
        icon = Stamp(file)
      } else {
        guard errno == ENOENT else { throw unwritable }
        icon = nil
      }
      identifier = values["CFBundleIdentifier"] as? String
      self.app = app
      self.info = info
      self.executable = executable
      self.custom = custom
    }
  }

  // Track both replacement and in-place changes during the confirmation.
  private struct Stamp: Equatable {
    let device: dev_t
    let inode: ino_t
    let seconds: time_t
    let nanoseconds: Int

    init?(_ url: URL, type: mode_t = S_IFREG) {
      var file = stat()
      guard lstat(url.path, &file) == 0, (file.st_mode & S_IFMT) == type else { return nil }
      self.init(file)
    }

    init(_ file: stat) {
      device = file.st_dev
      inode = file.st_ino
      seconds = file.st_ctimespec.tv_sec
      nanoseconds = file.st_ctimespec.tv_nsec
    }
  }
}
