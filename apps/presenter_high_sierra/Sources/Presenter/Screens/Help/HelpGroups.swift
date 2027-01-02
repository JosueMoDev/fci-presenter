import Foundation

public struct HelpKey: Equatable {
  public let keys: String
  public let action: String
}

public struct HelpGroup: Equatable {
  public let name: String
  public let title: String
  public let keys: [HelpKey]
}

private func key(_ keys: String, _ action: String) -> HelpKey { HelpKey(keys: keys, action: action) }

private let general = HelpGroup(
  name: "general", title: "En todas las pestañas",
  keys: [
    key("↓ →", "Proyecta la línea o el versículo siguiente"),
    key("↑ ←", "Proyecta el anterior"),
    key("Espacio", "Pausa o sigue el video, o las imágenes que pasan solas"),
    key("← →", "Con un video en vivo, 10 segundos atrás o adelante"),
    key("1 2 3… Enter", "Proyecta esa línea o ese versículo"),
    key("⌥ ⌫", "Quita o devuelve el texto y deja el fondo"),
    key("⌘ ⌫", "Limpia lo que está en vivo"),
    key("⌘ ← →", "Cambia de pestaña"),
    key("⌘ L", "Abre los libros de la Biblia"),
    key("Esc", "Cancela, quita la marca o vuelve a la lista"),
    key("Tab", "Pasa al control siguiente. Con ⇧, al anterior"),
    key("⇧ ↓ ↑ ← →", "Va al control más cercano en esa dirección"),
    key("Espacio", "Activa el control con foco, igual que Enter"),
    key("F1", "Abre esta ayuda"),
  ])

private let editor = HelpGroup(
  name: "editor", title: "Al escribir una canción o corregir un anuncio",
  keys: [key("⌘ S", "Guarda"), key("Esc", "Cancela. Con cambios, pregunta antes")])

private let list = [
  key("⌘ K", "Va al buscador"),
  key("↓ ↑", "En el buscador, pasan de un resultado a otro"),
  key("⌘ ↓ ↑", "Marcan una fila, sin proyectar"),
  key("Enter", "Abre la fila marcada"),
  key("⌥ Enter", "La proyecta"),
  key("⌘ Enter", "La agrega a Mi servicio"),
  key("⌫", "La borra, después de confirmar"),
]

private let songs = HelpGroup(name: "songs", title: "Música", keys: list + [key("⌘ N", "Escribe una canción nueva")])

private let bible = HelpGroup(
  name: "bible", title: "Biblia",
  keys: [
    key("⌘ K", "Va al buscador"),
    key("⌘ ↓ ↑", "Recorren los versículos o los resultados"),
    key("Enter", "Proyecta el versículo o abre el resultado"),
    key("⌘ Enter", "Agrega el versículo a Mi servicio"),
    key("⌥ ← →", "Cambia de versión"),
  ])

private let service = HelpGroup(
  name: "service", title: "Mi servicio",
  keys: [
    key("⌥ ← →", "Cambia de paso"),
    key("⌘ ↓ ↑", "Marcan un elemento, sin proyectar"),
    key("⌥ Enter", "Proyecta el elemento marcado. En Mi servicio, también lo detiene"),
    key("⌘ P", "Elige en qué pantalla, con dos o más proyectando"),
    key("Enter", "Lo abre"),
    key("⌥ ↓ ↑", "Lo mueven dentro de su paso"),
    key("⌫", "Lo quita"),
    key("⌘ K", "Va al primer campo del paso"),
  ])

public func helpFor(_ section: LibrarySection) -> [HelpGroup] {
  let groups = [general, songs, bible, service, editor]
  let name = "\(section)"
  return groups.filter { $0.name == name } + groups.filter { $0.name != name }
}

public func keysFor(_ keys: String, isApple: Bool) -> String {
  isApple
    ? keys
    : keys.replacingOccurrences(of: "⌘", with: "Ctrl").replacingOccurrences(of: "⌥", with: "Alt")
      .replacingOccurrences(of: "⌫", with: "Retroceso")
}
