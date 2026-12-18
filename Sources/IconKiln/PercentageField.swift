import AppKit
import IconKilnCore
import SwiftUI

struct PercentageField: NSViewRepresentable {
  let name: String
  @Binding var value: Double
  let range: ClosedRange<Double>
  let reset: Double
  @Environment(\.locale) private var locale
  @Environment(\.isEnabled) private var enabled

  static func parse(_ text: String, range: ClosedRange<Double>) -> Double? {
    var number = text.trimmingCharacters(in: .whitespacesAndNewlines)
      .replacingOccurrences(of: "−", with: "-")
    if number.hasSuffix("%") { number.removeLast() }
    guard let points = Int(number.trimmingCharacters(in: .whitespaces)) else { return nil }
    let result = Double(points) / 100
    return range.contains(result) ? result : nil
  }

  func makeNSView(context: Context) -> Field {
    let field = Field()
    field.delegate = field
    field.alignment = .right
    field.font = .monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
    field.bezelStyle = .roundedBezel
    field.lineBreakMode = .byClipping
    field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    return field
  }

  func updateNSView(_ field: Field, context: Context) {
    field.isEnabled = enabled
    field.setAccessibilityLabel(name)
    let hint = localized("Enter a whole percentage. Use ↑ or ↓ to adjust, Esc to cancel or double-click to reset.")
    field.toolTip = "\(format(range.lowerBound)) – \(format(range.upperBound)). " + hint
    field.setAccessibilityHelp(field.toolTip)
    field.input = self
    if field.currentEditor() == nil { field.stringValue = format(value) }
  }

  private func format(_ amount: Double) -> String {
    adjustmentPercentage(amount, locale: locale)
  }

  // Keep the draft in AppKit's field editor. Even a long key repeat must
  // produce at most one project edit. Unchanged rounded values retain precision.
  final class Field: NSTextField, NSTextFieldDelegate {
    fileprivate var input: PercentageField!
    private var monitor: Any?

    override func mouseDown(with event: NSEvent) {
      let firstClick = currentEditor() == nil
      super.mouseDown(with: event)
      if firstClick { currentEditor()?.selectAll(nil) }
      if currentEditor() != nil { observeEditing() }
    }

    override func textDidBeginEditing(_ notification: Notification) {
      super.textDidBeginEditing(notification)
      observeEditing()
    }

    override func becomeFirstResponder() -> Bool {
      let accepted = super.becomeFirstResponder()
      if accepted { observeEditing() }
      return accepted
    }

    private func observeEditing() {
      guard monitor == nil else { return }
      // SwiftUI buttons need not resign the text editor on click. Commit
      // before their actions can change the selected layer or save the file.
      monitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .keyDown]) { [weak self] event in
        guard let self, event.window === window, let editor = currentEditor() else { return event }
        if event.type == .leftMouseDown {
          if bounds.contains(convert(event.locationInWindow, from: nil)) {
            if event.clickCount == 2 {
              editor.string = String(Int(input.reset * 100))
              window?.makeFirstResponder(nil)
              return nil
            }
          } else {
            window?.makeFirstResponder(nil)
          }
        } else if event.modifierFlags.contains(.command) {
          // Command-Delete belongs to the draft, never to Delete Selected Layer.
          if event.keyCode == 51 {
            editor.deleteToBeginningOfLine(nil)
            return nil
          }
          switch event.charactersIgnoringModifiers?.lowercased() {
          case "a", "x", "c", "v":
            if event.modifierFlags.contains(.shift) { window?.makeFirstResponder(nil) }
          case "z":
            if event.modifierFlags.contains(.shift) { editor.undoManager?.redo() }
            else { editor.undoManager?.undo() }
            return nil
          default: window?.makeFirstResponder(nil)
          }
        }
        return event
      }
    }

    override func textDidEndEditing(_ notification: Notification) {
      stopObserving()
      guard let input else {
        super.textDidEndEditing(notification)
        return
      }
      let draft = currentEditor()?.string ?? stringValue
      let original = input.format(input.value)
      super.textDidEndEditing(notification)
      guard draft != original else { return }
      if let amount = PercentageField.parse(draft, range: input.range) {
        stringValue = input.format(amount)
        input.value = amount
      } else {
        stringValue = original
        NSSound.beep()
      }
    }

    private func stopObserving() {
      if let monitor { NSEvent.removeMonitor(monitor) }
      monitor = nil
    }

    override func viewWillMove(toWindow newWindow: NSWindow?) {
      if newWindow == nil { stopObserving() }
      super.viewWillMove(toWindow: newWindow)
    }

    func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
      switch selector {
      case #selector(insertNewline(_:)):
        window?.makeFirstResponder(nil)
      case #selector(cancelOperation(_:)):
        textView.string = input.format(input.value)
        window?.makeFirstResponder(nil)
      case #selector(moveUp(_:)), #selector(moveDown(_:)):
        let base = PercentageField.parse(textView.string, range: input.range) ?? input.value
        let step = selector == #selector(moveUp(_:)) ? 1.0 : -1.0
        let next = ((base * 100).rounded() + step) / 100
        textView.string = input.format(min(input.range.upperBound, max(input.range.lowerBound, next)))
        textView.selectAll(nil)
      default: return false
      }
      return true
    }
  }
}
