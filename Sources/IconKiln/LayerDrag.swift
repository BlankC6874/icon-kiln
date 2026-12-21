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
  let layer: IconLayer
  @State private var targeted = false

  func body(content: Content) -> some View {
    if session.project.layers.count > 1 && !layer.isLocked {
      let drag = LayerDrag(document: session.documentID, revision: session.revision, layer: layer.id)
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
        .onDrop(of: [LayerDrag.type], delegate: LayerDrop(session: session, layer: layer.id, targeted: $targeted))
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

enum Centering: CaseIterable {
  case horizontal, vertical, both

  var title: String {
    switch self {
    case .horizontal: return localized("Center Horizontally")
    case .vertical: return localized("Center Vertically")
    case .both: return localized("Center Both Axes")
    }
  }

  var symbol: String {
    switch self {
    case .horizontal: return "align.horizontal.center"
    case .vertical: return "align.vertical.center"
    case .both: return "scope"
    }
  }

  func apply(to layer: inout IconLayer) {
    if self != .vertical { layer.x = 0 }
    if self != .horizontal { layer.y = 0 }
  }
}

struct CanvasDrag {
  let position: CGPoint
  let snapX: Bool
  let snapY: Bool

  init(origin: CGPoint, translation: CGSize, faceEdge: CGFloat, option: Bool) {
    // A fixed point tolerance would trap layers on tiny actual-size previews.
    let tolerance = min(5 / faceEdge, 0.1)
    let x = origin.x + translation.width / faceEdge
    let y = origin.y + translation.height / faceEdge
    snapX = !option && abs(x) <= tolerance
    snapY = !option && abs(y) <= tolerance
    position = CGPoint(x: snapX ? 0 : min(1, max(-1, x)), y: snapY ? 0 : min(1, max(-1, y)))
  }
}

struct CenterGuides: View {
  let drag: CanvasDrag
  let center: CGPoint

  var body: some View {
    Canvas { context, size in
      var path = Path()
      if drag.snapX {
        let x = size.width * center.x
        path.move(to: CGPoint(x: x, y: 0))
        path.addLine(to: CGPoint(x: x, y: size.height))
      }
      if drag.snapY {
        let y = size.height * center.y
        path.move(to: CGPoint(x: 0, y: y))
        path.addLine(to: CGPoint(x: size.width, y: y))
      }
      context.stroke(path, with: .color(.white), lineWidth: 2)
      context.stroke(path, with: .color(.indigo), lineWidth: 1)
    }
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }
}
