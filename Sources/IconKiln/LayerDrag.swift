import IconKilnCore
import SwiftUI
import UniformTypeIdentifiers

// A drag only carries identities. Keep image bytes and file URLs out of the pasteboard.
struct LayerDrag: Codable, Transferable {
  let document: UUID
  let revision: Int
  let layer: UUID

  static let type = UTType(exportedAs: "io.github.blankc6874.iconkiln.layer", conformingTo: .data)
  static var transferRepresentation: some TransferRepresentation {
    CodableRepresentation(contentType: type).visibility(.ownProcess)
  }
}

struct LayerReordering: ViewModifier {
  @ObservedObject var session: EditorSession
  let layer: UUID
  @State private var targeted = false

  func body(content: Content) -> some View {
    if session.project.layers.count > 1 {
      let drag = LayerDrag(document: session.documentID, revision: session.revision, layer: layer)
      let hint = localized("Drag onto another layer to move to its position.")
      content
        .overlay {
          if targeted {
            RoundedRectangle(cornerRadius: 5).strokeBorder(Color.accentColor, lineWidth: 2)
              .allowsHitTesting(false)
          }
        }
        .help(hint)
        .accessibilityHint(hint)
        .draggable(drag)
        .onDrop(of: [LayerDrag.type], delegate: LayerDrop(session: session, layer: layer, targeted: $targeted))
    } else {
      content
    }
  }
}

private struct LayerDrop: DropDelegate {
  let session: EditorSession
  let layer: UUID
  @Binding var targeted: Bool

  // Never reorder on hover. Leaving the list or pressing Escape cancels the drag.
  func dropEntered(info: DropInfo) { targeted = true }
  func dropExited(info: DropInfo) { targeted = false }
  func dropUpdated(info: DropInfo) -> DropProposal? { DropProposal(operation: .move) }

  func performDrop(info: DropInfo) -> Bool {
    targeted = false
    let providers = info.itemProviders(for: [LayerDrag.type])
    guard providers.count == 1, let provider = providers.first else { return false }
    _ = provider.loadTransferable(type: LayerDrag.self) { [session, layer] result in
      guard case .success(let drag) = result else { return }
      Task { @MainActor in session.move(drag, onto: layer) }
    }
    return true
  }
}
