import IconKilnCore
import SwiftUI

enum WindowTheme: String, CaseIterable {
  case native, kiln

  var title: String { self == .native ? localized("macOS Native") : "Icon Kiln" }
}

enum WindowMode: String, CaseIterable {
  case system, light, dark

  var appearance: NSAppearance? {
    switch self {
    case .system: return nil
    case .light: return NSAppearance(named: .aqua)
    case .dark: return NSAppearance(named: .darkAqua)
    }
  }

  var scheme: ColorScheme? {
    switch self {
    case .system: return nil
    case .light: return .light
    case .dark: return .dark
    }
  }

  var title: String {
    switch self {
    case .system: return localized("System Default")
    case .light: return localized("Light")
    case .dark: return localized("Dark")
    }
  }
}

// The icon's glaze and ceramic form the window surfaces. Darken the flame
// against light backgrounds to keep controls and selected marks legible.
struct WindowPalette {
  let theme: WindowTheme
  let scheme: ColorScheme
  private var dark: Bool { scheme == .dark }

  var base: Color {
    guard theme == .kiln else { return .clear }
    return dark ? Color(red: 0.055, green: 0.134, blue: 0.16)
                : Color(red: 1, green: 0.977, blue: 0.937)
  }

  var panel: Color {
    guard theme == .kiln else { return .clear }
    return dark ? Color(red: 0.087, green: 0.205, blue: 0.247)
                : Color(red: 0.983, green: 0.93, blue: 0.858)
  }

  // Segmented controls and prominent buttons draw white labels in both modes.
  var controlTint: Color? {
    guard theme == .kiln else { return nil }
    return dark ? Color(red: 0.74, green: 0.285, blue: 0.095) : accent
  }

  var accent: Color {
    guard theme == .kiln else { return .accentColor }
    return dark ? Color(red: 1, green: 0.68, blue: 0.255)
                : Color(red: 0.67, green: 0.225, blue: 0.09)
  }
}

private struct PaletteKey: EnvironmentKey {
  static let defaultValue = WindowPalette(theme: .native, scheme: .light)
}

extension EnvironmentValues {
  var windowPalette: WindowPalette {
    get { self[PaletteKey.self] }
    set { self[PaletteKey.self] = newValue }
  }
}

struct WindowAppearance: ViewModifier {
  static let themeKey = "windowTheme"
  static let modeKey = "windowMode"
  @AppStorage(themeKey) private var theme = WindowTheme.native
  @AppStorage(modeKey) private var mode = WindowMode.system
  @Environment(\.colorScheme) private var systemScheme

  func body(content: Content) -> some View {
    let palette = WindowPalette(theme: theme, scheme: mode.scheme ?? systemScheme)
    content
      .environment(\.windowPalette, palette)
      .tint(theme == .kiln ? palette.accent : nil)
      .background(palette.base.ignoresSafeArea())
      .toolbarBackground(palette.panel, for: .windowToolbar)
      .toolbarBackground(theme == .kiln ? .visible : .automatic, for: .windowToolbar)
      // Clear the application override when returning to the system, including
      // when Settings is the only window open.
      .onChange(of: mode, initial: true) { _, newMode in
        if NSApp.appearance?.name != newMode.appearance?.name {
          NSApp.appearance = newMode.appearance
        }
      }
  }
}

struct AppearanceSettings: View {
  @Environment(\.windowPalette) private var palette
  @AppStorage(WindowAppearance.themeKey) private var theme = WindowTheme.native
  @AppStorage(WindowAppearance.modeKey) private var mode = WindowMode.system
  @Environment(\.colorScheme) private var scheme
  @Environment(\.colorSchemeContrast) private var contrast

  var body: some View {
    Form {
      VStack(spacing: 8) {
        HStack(spacing: 16) {
          ForEach(WindowTheme.allCases, id: \.self) { choice in
            let selected = theme == choice
            Button {
              theme = choice
            } label: {
              VStack(spacing: 6) {
                sample(WindowPalette(theme: choice, scheme: mode.scheme ?? scheme))
                  .overlay {
                    RoundedRectangle(cornerRadius: 7)
                      .strokeBorder(selected ? Color.primary : Color.secondary.opacity(0.5),
                                    lineWidth: selected ? (contrast == .increased ? 3 : 2) : 1)
                  }
                HStack(spacing: 4) {
                  Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                  Text(choice.title)
                }
              }.contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(choice.title)
            .accessibilityAddTraits(selected ? .isSelected : [])
          }
        }
      }.padding(.vertical, 4)
      Picker(localized("Mode"), selection: $mode) {
        ForEach(WindowMode.allCases, id: \.self) { Text($0.title).tag($0) }
      }.pickerStyle(.segmented).tint(palette.controlTint)
      Text(localized("These settings change windows only. Icon Appearance, copied icons and exported files stay the same."))
        .font(.callout).foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
    .scrollContentBackground(.hidden)
  }

  private func sample(_ palette: WindowPalette) -> some View {
    VStack(spacing: 0) {
      HStack(spacing: 3) {
        ForEach(0..<3) { _ in Circle().fill(.secondary).frame(width: 4, height: 4) }
        Spacer()
      }.padding(7).background(palette.panel)
      Divider()
      HStack(spacing: 0) {
        Image(systemName: "flame.fill").font(.title2).foregroundStyle(palette.accent)
          .frame(maxWidth: .infinity)
        Divider()
        VStack(alignment: .leading, spacing: 5) {
          Capsule().fill(palette.accent).frame(width: 36, height: 5)
          Capsule().fill(.secondary).frame(width: 25, height: 3)
          Capsule().fill(.secondary).frame(width: 32, height: 3)
        }.padding(10).frame(maxHeight: .infinity).background(palette.panel)
      }
    }
    .frame(maxWidth: .infinity).frame(height: 68)
    .background(palette.base).background(.background)
    .clipShape(RoundedRectangle(cornerRadius: 7))
    .accessibilityHidden(true)
  }
}
