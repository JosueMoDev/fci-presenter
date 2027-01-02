import AppKit
import Core

private let notSaved = "No se pudieron guardar los ajustes. Valen hasta cerrar la app."

extension Screen {
  public func applySettings(_ next: AppSettings, in window: NSWindow?) -> Deferred<String?> {
    let context = self.context
    let location = context.settings.state.assetLocation
    guard next.assetLocation != location else {
      return context.settings.apply(next).map { $0 ? nil : notSaved }
    }
    let store = context.ports.assets
    let move = context.folderMove
    return store.inspect(location).then { before in store.inspect(next.assetLocation).map { (before, $0) } }
      .then { before, after -> Deferred<String?> in
        guard after.isAvailable else { return .value("No se puede usar esa ubicación. No cambió nada.") }
        if before.path == after.path { return move.startIn(next).map { $0 ? nil : notSaved } }
        guard window != nil else { return .value(nil) }
        guard before.isAvailable else {
          return askConfirmation(
            in: window, icon: .folder, title: "La carpeta anterior no está disponible",
            message: "Sus imágenes no se pueden copiar y se quedan donde están: \(before.path)\n\nLa app usará \(after.path)",
            confirmLabel: "Usar la nueva"
          ).then { isConfirmed -> Deferred<String?> in
            guard isConfirmed else { return .value(nil) }
            return move.startIn(next).map { $0 ? nil : notSaved }
          }
        }
        return askToMoveFolder(in: window, from: before, to: after).then { isConfirmed -> Deferred<String?> in
          guard isConfirmed, window != nil else { return .value(nil) }
          return showMoving(in: window) { onProgress in move.moveTo(next, onProgress: onProgress) }.map { outcome in
            switch outcome {
            case .moved: return "Las imágenes ahora están en \(after.path)"
            case .keptPrevious:
              return "Las imágenes ahora están en \(after.path). La carpeta anterior no se borró porque tiene algo más."
            case .failed: return "No se pudieron mover las imágenes. Siguen en \(before.path)"
            }
          }
        }
      }
  }
}
