import AppKit
import Presenter

enum AppMenu {
  static func make(onHelp: @escaping () -> Void) -> (NSMenu, MenuAction) {
    let main = NSMenu()
    let help = MenuAction(onHelp)
    main.addItem(submenu(appName, appItems()))
    main.addItem(submenu("Edición", editItems()))
    main.addItem(submenu("Ventana", windowItems()))
    let helpItem = NSMenuItem(title: "Teclas", action: #selector(MenuAction.run), keyEquivalent: "")
    helpItem.target = help
    main.addItem(submenu("Ayuda", [helpItem]))
    return (main, help)
  }

  private static func submenu(_ title: String, _ items: [NSMenuItem]) -> NSMenuItem {
    let holder = NSMenuItem(title: title, action: nil, keyEquivalent: "")
    let menu = NSMenu(title: title)
    items.forEach { menu.addItem($0) }
    holder.submenu = menu
    return holder
  }

  private static func item(_ title: String, _ action: Selector, _ key: String, _ modifiers: NSEvent.ModifierFlags = .command) -> NSMenuItem {
    let made = NSMenuItem(title: title, action: action, keyEquivalent: key)
    made.keyEquivalentModifierMask = modifiers
    return made
  }

  private static func appItems() -> [NSMenuItem] {
    [
      item("Acerca de \(appName)", #selector(NSApplication.orderFrontStandardAboutPanel(_:)), ""),
      .separator(),
      item("Ocultar \(appName)", #selector(NSApplication.hide(_:)), "h"),
      item("Ocultar otras", #selector(NSApplication.hideOtherApplications(_:)), "h", [.command, .option]),
      item("Mostrar todo", #selector(NSApplication.unhideAllApplications(_:)), ""),
      .separator(),
      item("Salir de \(appName)", #selector(NSApplication.terminate(_:)), "q"),
    ]
  }

  private static func editItems() -> [NSMenuItem] {
    [
      item("Deshacer", Selector(("undo:")), "z"),
      item("Rehacer", Selector(("redo:")), "z", [.command, .shift]),
      .separator(),
      item("Cortar", #selector(NSText.cut(_:)), "x"),
      item("Copiar", #selector(NSText.copy(_:)), "c"),
      item("Pegar", #selector(NSText.paste(_:)), "v"),
      item("Seleccionar todo", #selector(NSText.selectAll(_:)), "a"),
    ]
  }

  private static func windowItems() -> [NSMenuItem] {
    [
      item("Minimizar", #selector(NSWindow.performMiniaturize(_:)), "m"),
      item("Zoom", #selector(NSWindow.performZoom(_:)), ""),
    ]
  }
}

final class MenuAction: NSObject {
  private let action: () -> Void

  init(_ action: @escaping () -> Void) {
    self.action = action
  }

  @objc func run() { action() }
}
