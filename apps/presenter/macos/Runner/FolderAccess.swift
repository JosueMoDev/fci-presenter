import Cocoa
import FlutterMacOS

final class FolderAccess {
  private let channel: FlutterMethodChannel
  private var openFolders: [String: URL] = [:]

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "display/folders", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "home":
      result(homePath())
    case "choose":
      choose(result)
    case "open":
      result(open(permission: call.arguments as? String))
    case "reveal":
      guard let path = call.arguments as? String else {
        result(false)
        return
      }
      result(NSWorkspace.shared.open(URL(fileURLWithPath: path, isDirectory: true)))
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func homePath() -> String? {
    guard let home = getpwuid(getuid())?.pointee.pw_dir else { return nil }
    return String(cString: home)
  }

  private func choose(_ result: @escaping FlutterResult) {
    let panel = NSOpenPanel()
    panel.canChooseFiles = false
    panel.canChooseDirectories = true
    panel.canCreateDirectories = true
    panel.allowsMultipleSelection = false
    panel.message = "Elige dónde guardar las imágenes para proyectar"
    panel.prompt = "Elegir"
    panel.begin { response in
      guard response == .OK, let folder = panel.url else {
        result(nil)
        return
      }
      do {
        let permission = try folder.bookmarkData(
          options: .withSecurityScope)
        result(["path": folder.path, "permission": permission.base64EncodedString()])
      } catch {
        result(
          FlutterError(
            code: "NO_PERMISSION", message: error.localizedDescription, details: nil))
      }
    }
  }

  private func open(permission: String?) -> Any? {
    if let permission = permission, let folder = openFolders[permission] {
      return folder.path
    }
    var isStale = false
    guard let permission = permission,
      let data = Data(base64Encoded: permission),
      let folder = try? URL(
        resolvingBookmarkData: data, options: .withSecurityScope, relativeTo: nil,
        bookmarkDataIsStale: &isStale),
      folder.startAccessingSecurityScopedResource()
    else {
      return FlutterError(
        code: "NO_PERMISSION", message: "Folder permission is not valid", details: nil)
    }
    openFolders[permission] = folder
    return folder.path
  }
}
