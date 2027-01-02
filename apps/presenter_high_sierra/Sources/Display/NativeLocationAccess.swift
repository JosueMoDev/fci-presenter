import AppKit
import Core

public final class NativeLocationAccess: LocationAccess {
  public static let defaultLocation = "dev"

  public init() {}

  public func choose() -> Deferred<AssetLocation?> {
    Deferred { finish in self.showPanel { finish(.success($0)) } }
  }

  private func showPanel(_ finish: @escaping (AssetLocation?) -> Void) {
    let panel = NSOpenPanel()
    panel.canChooseFiles = false
    panel.canChooseDirectories = true
    panel.canCreateDirectories = true
    panel.allowsMultipleSelection = false
    panel.message = "Elige dónde guardar las imágenes para proyectar"
    panel.prompt = "Elegir"
    panel.begin { response in
      guard response == .OK, let folder = panel.url else { return finish(nil) }
      finish(AssetLocation(path: folder.path))
    }
  }

  public func open(_ location: AssetLocation?) -> Deferred<AssetLocation?> {
    .value(location ?? AssetLocation(path: "\(NSHomeDirectory())/\(NativeLocationAccess.defaultLocation)"))
  }

  public func reveal(_ path: String) -> Deferred<Bool> {
    .value(NSWorkspace.shared.open(URL(fileURLWithPath: path, isDirectory: true)))
  }
}
