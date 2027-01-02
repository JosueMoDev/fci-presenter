import AppKit
import Core

public protocol Dialogs: AnyObject {
  var window: NSWindow? { get }
  func showSongEditor(_ song: Song?)
  func showAnnouncementEditor(_ announcement: Announcement)
  func showSongBackground(songId: String, title: String)
  func showKeyboardHelp(_ section: LibrarySection)
  func showAnimations()
  func showImageGallery()
}

public final class Screen {
  public let context: AppContext
  public unowned let dialogs: Dialogs

  public init(context: AppContext, dialogs: Dialogs) {
    self.context = context
    self.dialogs = dialogs
  }

  public func confirmAndDelete(_ content: ProjectableContent) {
    let origin = content.origin
    askConfirmation(
      in: dialogs.window, icon: .trash, title: "¿Borrar \"\(content.title)\"?",
      message: "Se borrará de la biblioteca y de Mi servicio. No se puede deshacer.", confirmLabel: "Borrar"
    ).onValue { [weak self] isConfirmed in
      guard isConfirmed, let self = self else { return }
      self.context.ports.songs.delete(origin.id).whenDone { [weak self] outcome in
        guard let self = self else { return }
        if case .failure = outcome { return self.context.notify("No se pudo borrar. Intenta de nuevo.") }
        self.context.servicePlan.forget(origin)
        self.context.workspace.closeWhere { $0 == origin }
      }
    }
  }

  public func openSavedContent(_ content: ProjectableContent) {
    context.workspace.open(content)
    context.servicePlan.refresh(content)
  }

  public func markableSong(_ match: SongMatch) -> Markable {
    let song = match.song
    return Markable(
      id: ContentOrigin(module: Song.module, id: song.id),
      onOpen: { [weak self] in self?.context.workspace.open(song.toProjectable()) },
      onProject: { [weak self] in
        let content = song.toProjectable()
        let index = match.lineIndex ?? 0
        guard index < content.fragments.count else { return }
        self?.context.openAndProject(content, content.fragments[index])
      },
      onAdd: { [weak self] in self?.context.addToService(song.toProjectable()) },
      onRemove: { [weak self] in self?.confirmAndDelete(song.toProjectable()) })
  }
}
