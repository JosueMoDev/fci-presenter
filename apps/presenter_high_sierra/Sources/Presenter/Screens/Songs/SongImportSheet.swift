import AppKit
import Core

private struct ReadSongs {
  let songs: SongImport?
  let problem: String?
}

private func pickSongFile(in window: NSWindow?) -> Deferred<URL?> {
  Deferred { finish in
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = false
    panel.canChooseDirectories = false
    panel.allowedFileTypes = ["json", "public.json"]
    panel.prompt = "Abrir"
    let done: (NSApplication.ModalResponse) -> Void = { response in finish(.success(response == .OK ? panel.url : nil)) }
    if let window = window { panel.beginSheetModal(for: window, completionHandler: done) } else { panel.begin(completionHandler: done) }
  }
}

private func reasonOf(_ problem: SongFileProblem) -> String {
  switch problem {
  case .missingId: return "le falta el identificador"
  case .missingTitle: return "le falta el título"
  case .missingLyrics: return "le falta la letra"
  case .invalid: return "sus datos no tienen el formato correcto"
  }
}

extension Screen {
  public func importSongs(from button: AppButton) {
    let window = button.window
    button.isEnabled = false
    button.setTitle("Leyendo…")
    readSongs(in: window).onValue { [weak self, weak button] read in
      button?.isEnabled = true
      button?.setTitle("Importar canciones")
      guard let self = self, button?.window != nil else { return }
      if let songs = read.songs {
        self.showSongImport(songs, in: window).onValue { [weak self] message in
          if let message = message { self?.context.notify(message) }
        }
      } else if let problem = read.problem {
        self.context.notify(problem)
      }
    }
  }

  private func readSongs(in window: NSWindow?) -> Deferred<ReadSongs> {
    let songs = context.ports.songs
    return pickSongFile(in: window).then { url -> Deferred<ReadSongs> in
      guard let url = url else { return .value(ReadSongs(songs: nil, problem: nil)) }
      return Deferred<Data>.on(.global(qos: .userInitiated)) { try Data(contentsOf: url) }.then { bytes in
        songs.all().then { library in
          Deferred<SongImport?>.on(.global(qos: .userInitiated)) { SongImport.tryRead(bytes, library: library) }
        }
      }.map { read in
        ReadSongs(songs: read, problem: read == nil ? "«\(url.lastPathComponent)» no es un archivo de canciones de esta app." : nil)
      }.recover { _ in ReadSongs(songs: nil, problem: "No se pudo leer el archivo.") }
    }
  }

  private func showSongImport(_ songs: SongImport, in window: NSWindow?) -> Deferred<String?> {
    let repository = context.ports.songs
    return Deferred { finish in
      let count = songs.newSongs.count
      var sheet: QuestionSheet?
      var isSaving = false
      var hasFailed = false
      let notesHolder = FlippedView()
      notesHolder.translatesAutoresizingMaskIntoConstraints = false
      let cancel = AppButton("Cancelar", kind: .outlined)
      let confirm = AppButton(count == 0 ? "Cerrar" : "Importar", kind: .filled)
      let done = { (message: String?) in
        sheet?.close { finish(.success(message)) }
        sheet = nil
      }
      var refresh: () -> Void = {}
      refresh = {
        notesHolder.removeAllSubviews()
        _ = notesHolder.pin(BoxView.inset(Screen.importNotes(songs, isSaving: isSaving, hasFailed: hasFailed)))
        cancel.isEnabled = !isSaving
        confirm.isEnabled = !isSaving
      }
      cancel.onPress = { if !isSaving { done(nil) } }
      confirm.onPress = {
        guard count > 0 else { return done(nil) }
        guard !isSaving else { return }
        isSaving = true
        hasFailed = false
        refresh()
        repository.addAll(songs.newSongs).whenDone { outcome in
          if case .failure = outcome {
            isSaving = false
            hasFailed = true
            refresh()
            return
          }
          done(count == 1 ? "Se importó 1 canción." : "Se importaron \(count) canciones.")
        }
      }
      refresh()
      let detail = count == 0 ? "No hay canciones nuevas." : count == 1 ? "1 canción nueva." : "\(count) canciones nuevas."
      let created = QuestionSheet(
        icon: .importFile, title: "Importar canciones", detail: detail, content: notesHolder,
        actions: count == 0 ? [confirm] : [cancel, confirm])
      created.setAccessibilityIdentifier("song-import")
      created.onCancel = { if !isSaving { done(nil) } }
      sheet = created
      created.present(over: window, palette: (window as? PaletteHost)?.palette ?? .dark)
      created.initialFirstResponder = confirm
      _ = created.makeFirstResponder(confirm)
    }
  }

  private static func importNotes(_ songs: SongImport, isSaving: Bool, hasFailed: Bool) -> NSView {
    var notes: [NSView] = []
    let text = { (value: String) in AppLabel(value, font: AppFont.regular(14), lines: 0) }
    if songs.knownCount > 0 {
      notes.append(
        text(songs.knownCount == 1 ? "1 ya está en tu biblioteca. No se cambia." : "\(songs.knownCount) ya están en tu biblioteca. No se cambian."))
    }
    if !songs.unreadable.isEmpty {
      notes.append(text(songs.unreadable.count == 1 ? "1 no se puede leer:" : "\(songs.unreadable.count) no se pueden leer:"))
      let problems = stretchedColumn(
        songs.unreadable.map { AppLabel("\($0.name): \(reasonOf($0.problem))", font: AppFont.regular(14), color: { $0.mutedText }, lines: 0) })
      let scroll = hiddenScroll(problems)
      let height = scroll.heightAnchor.constraint(equalTo: problems.heightAnchor)
      height.priority = .defaultHigh
      height.isActive = true
      scroll.heightAnchor.constraint(lessThanOrEqualToConstant: 220).isActive = true
      notes.append(scroll)
    }
    if songs.knownCount == 0 && songs.unreadable.isEmpty { notes.append(text("Se agregan a tu biblioteca. Las que ya tienes no cambian.")) }
    if hasFailed { notes.append(text("No se pudieron guardar. Tu biblioteca quedó como estaba.")) }
    if isSaving {
      let line = LoadingLine()
      line.isLoading = true
      notes.append(line)
    }
    return stretchedColumn(notes, spacing: Spacing.small)
  }
}
