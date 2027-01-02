import AppKit
import Core

public func rejectedFileText(_ file: RejectedFile) -> String { "\(file.name): \(reasonOf(file.reason))" }

private func reasonOf(_ reason: FileFailure) -> String {
  switch reason {
  case .unsupported: return "solo se pueden agregar PDF, JPG, PNG, MP4 y MOV."
  case .unreadable: return "no se pudo leer. Agrégalo otra vez."
  case .damaged: return "está dañado y no se puede abrir."
  case .needsPassword: return "tiene contraseña. Guárdalo sin ella."
  case .notConverted: return "no se pudo convertir."
  case .notSaved: return "no se pudo guardar. Revisa la carpeta de imágenes en Ajustes."
  }
}

public func pickFiles(in window: NSWindow?) -> Deferred<[URL]> {
  Deferred { finish in
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = true
    panel.canChooseDirectories = false
    panel.allowedFileTypes = ["pdf", "jpg", "jpeg", "png", "mp4", "mov", "m4v", "com.adobe.pdf", "public.jpeg", "public.png", "public.mpeg-4", "com.apple.quicktime-movie"]
    let done: (NSApplication.ModalResponse) -> Void = { response in
      finish(.success(response == .OK ? panel.urls : []))
    }
    if let window = window { panel.beginSheetModal(for: window, completionHandler: done) } else { panel.begin(completionHandler: done) }
  }
}

public func askAboutVideo(in window: NSWindow?, context: AppContext, video: UnplayableVideo) {
  var sheet: QuestionSheet?
  var answered = false
  let answer = { [weak context] (wantsToConvert: Bool) in
    guard !answered else { return }
    answered = true
    sheet?.close {
      if wantsToConvert { context?.fileImport.convert(video) } else { context?.fileImport.discard(video) }
    }
    sheet = nil
  }
  let message = video.canConvert
    ? "Esta computadora no lo reproduce como está. Se puede convertir mientras sigues trabajando. El original no cambia."
    : "Está dañado, o esta computadora no reproduce ese formato. No se agregó."
  let ok = AppButton("OK", kind: .outlined) { answer(false) }
  var actions: [NSView] = [ok]
  if video.canConvert { actions.append(AppButton("Convertir para reproducir", kind: .filled) { answer(true) }) }
  let created = QuestionSheet(icon: .film, title: "No se puede abrir \"\(video.name)\"", content: messageBox(message), actions: actions)
  created.onCancel = { answer(false) }
  sheet = created
  created.present(over: window, palette: (window as? PaletteHost)?.palette ?? .dark)
  created.initialFirstResponder = ok
  _ = created.makeFirstResponder(ok)
}

public final class FileDropArea: FlippedView {
  public var isEnabled = true
  public var onOverChange: ((Bool) -> Void)?
  public var onDrop: (([URL]) -> Void)?
  private var isOver = false { didSet { if isOver != oldValue { onOverChange?(isOver) } } }

  public override init(frame: NSRect) {
    super.init(frame: frame)
    translatesAutoresizingMaskIntoConstraints = false
    registerForDraggedTypes([.fileURL])
  }

  public required init?(coder: NSCoder) { nil }

  private var canDrop: Bool { isEnabled && window?.attachedSheet == nil }

  public override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation { enter() }

  public override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation { enter() }

  public override func draggingExited(_ sender: NSDraggingInfo?) { isOver = false }

  public override func draggingEnded(_ sender: NSDraggingInfo) { isOver = false }

  public override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
    isOver = false
    guard canDrop else { return false }
    let options: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
    let read = sender.draggingPasteboard.readObjects(forClasses: [NSURL.self], options: options) ?? []
    let urls = read.compactMap { $0 as? URL }
    onDrop?(urls)
    return true
  }

  private func enter() -> NSDragOperation {
    isOver = canDrop
    return canDrop ? .copy : []
  }
}
