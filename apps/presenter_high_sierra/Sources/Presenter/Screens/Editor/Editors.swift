import AppKit
import Core

extension Screen {
  public func showAnnouncementEditor(_ announcement: Announcement, in window: NSWindow?) {
    var sheet: ContentEditorSheet?
    var text: () -> String = { announcement.text }
    let created = ContentEditorSheet(heading: "Editar anuncio", details: [], textLabel: "Texto", text: announcement.text) { [weak self] in
      guard let self = self else { return .value(nil) }
      return SaveAnnouncement(self.context.ports.announcements)(text: text(), id: announcement.id).map { [weak self] result in
        switch result {
        case .success(let saved):
          self?.openSavedContent(saved.toProjectable())
          return nil
        case .failure(let reason):
          return saveFailureMessage(reason, missingText: "Escribe el texto del anuncio.")
        }
      }
    }
    sheet = created
    text = { [weak created] in created?.editedText ?? "" }
    created.present(over: window) {
      _ = sheet
      sheet = nil
    }
  }

  public func showSongEditor(_ song: Song?, in window: NSWindow?, onCreated: @escaping (Song) -> Void) {
    let title = EditorField(label: "Título", text: song?.title ?? "", identifier: "editor-title")
    let artists = EditorField(
      label: "Artista", text: song?.artists.joined(separator: ", ") ?? "", hint: "Si son varios, sepáralos con comas",
      identifier: "editor-artists")
    let genres = EditorField(label: "Género (opcional)", text: song?.genres.joined(separator: ", ") ?? "")
    let topics = EditorField(label: "Temas (opcional)", text: song?.topics.joined(separator: ", ") ?? "")
    let pair = NSStackView(views: [genres.view, topics.view])
    pair.distribution = .fillEqually
    pair.spacing = Spacing.medium
    pair.translatesAutoresizingMaskIntoConstraints = false
    var sheet: ContentEditorSheet?
    var created: Song?
    var lyrics: () -> String = { song?.lyrics ?? "" }
    let editor = ContentEditorSheet(
      heading: song == nil ? "Nueva canción" : "Editar canción", details: [title, artists, genres, topics], layout: [title.view, artists.view, pair],
      textLabel: "Letra", text: song?.lyrics ?? ""
    ) { [weak self] in
      guard let self = self else { return .value(nil) }
      return SaveSong(self.context.ports.songs)(
        title: title.text(), lyrics: lyrics(), id: song?.id, artists: artists.text().components(separatedBy: ","),
        genres: genres.text().components(separatedBy: ","), topics: topics.text().components(separatedBy: ",")
      ).map { [weak self] result in
        switch result {
        case .success(let saved):
          self?.openSavedContent(saved.toProjectable())
          if song == nil { created = saved }
          return nil
        case .failure(let reason):
          return saveFailureMessage(reason, missingText: "Escribe o pega la letra.")
        }
      }
    }
    sheet = editor
    lyrics = { [weak editor] in editor?.editedText ?? "" }
    editor.present(over: window) {
      _ = sheet
      sheet = nil
      if let song = created { onCreated(song) }
    }
  }
}
