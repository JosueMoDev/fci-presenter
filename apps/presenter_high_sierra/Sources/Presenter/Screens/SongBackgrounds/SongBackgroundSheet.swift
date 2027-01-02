import AppKit
import Core

private let songPaces: [BackgroundPace] = [.halfMinute, .oneMinute, .fiveMinutes, .tenMinutes, .eachLine]

private final class SongBackgroundChoice {
  var kind: SongBackgroundKind
  var tempo: Tempo
  var motion: BackgroundMotion?
  var marked: [String] = []
  var behind: [String] = []
  var isChoosingBehind = false
  var pace = BackgroundPace.halfMinute

  init(saved: SongBackground?, now: Date) {
    kind = SongBackgroundKind.of(saved)
    tempo = Tempo(startedAt: now)
    switch saved {
    case .motion(let chosen, let group)?:
      motion = chosen.motion
      tempo = chosen.tempo
      behind = group?.images ?? []
      pace = group?.pace ?? pace
    case .images(let group)?:
      marked = group.images
      pace = group.pace
    case nil:
      break
    }
  }

  func groupOf(_ names: [String]) -> BackgroundGroup? { names.isEmpty ? nil : BackgroundGroup(images: names, pace: pace) }

  static func toggled(_ names: [String], _ name: String) -> [String] {
    names.contains(name) ? names.filter { $0 != name } : names + [name]
  }
}

private func countOf(_ marked: [String]) -> String {
  marked.isEmpty ? "Elige una o más" : marked.count == 1 ? "1 elegida" : "\(marked.count) elegidas"
}

private func statusLabel(_ text: String) -> AppLabel {
  let label = AppLabel(text, font: AppFont.body)
  label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
  if !text.isEmpty { NSAccessibility.post(element: label, notification: .announcementRequested, userInfo: [.announcement: text]) }
  return label
}

extension Screen {
  public func showSongBackground(songId: String, title: String, in window: NSWindow?) {
    let context = self.context
    let work = GalleryWork(context: context)
    let choice = SongBackgroundChoice(saved: context.songBackgrounds.state[songId], now: context.ports.now())
    var sheet: GallerySheet?
    let switchHolder = FlippedView()
    switchHolder.translatesAutoresizingMaskIntoConstraints = false
    let bodyHolder = FlippedView()
    bodyHolder.translatesAutoresizingMaskIntoConstraints = false
    var motions: MotionChoiceView?
    var shelf: ImageShelfView?
    var render: () -> Void = {}

    let save = { (background: SongBackground?) in
      work.whileBusy {
        context.songBackgrounds.choose(songId, background).map { isSaved in
          guard isSaved else { return "No se pudo guardar. Intenta de nuevo." }
          sheet?.close()
          return nil
        }
      }
    }
    let addButton = { () -> AppButton in
      let add = AppButton("Agregar imágenes", kind: .outlined) { work.addImages() }
      add.isEnabled = !work.isBusy
      return add
    }
    let actions = { (status: String, background: SongBackground?, canSave: Bool, extra: NSView?) -> NSView in
      let cancel = AppButton("Cancelar", kind: .text) { sheet?.close() }
      let saveButton = AppButton("Guardar", kind: .filled) { save(background) }
      saveButton.setAccessibilityIdentifier("save-song-background")
      saveButton.isEnabled = canSave && !work.isBusy
      let buttons = row([extra, cancel, saveButton].compactMap { $0 }, spacing: Spacing.small)
      return row([statusLabel(status), spacer(), buttons], spacing: Spacing.small)
    }
    let imagesFooter = { (marked: [String], below: NSView) -> NSView in
      var parts: [NSView] = []
      if marked.count > 1 {
        parts.append(pacePicker(songPaces, selected: choice.pace) { pace in
          choice.pace = pace
          shelf?.refresh()
        })
      }
      parts.append(below)
      return stretchedColumn(parts, spacing: Spacing.medium)
    }
    let images = { (isBehind: Bool) -> NSView in
      let made = ImageShelfView(
        context: context, marked: Set(isBehind ? choice.behind : choice.marked),
        onUse: { image in
          if isBehind {
            choice.behind = SongBackgroundChoice.toggled(choice.behind, image.name)
            shelf?.marked = Set(choice.behind)
          } else {
            choice.marked = SongBackgroundChoice.toggled(choice.marked, image.name)
            shelf?.marked = Set(choice.marked)
          }
        },
        onDelete: { image in work.deleteImage(image) },
        onAdd: { work.addImages() },
        footer: { _, marked in
          if isBehind {
            let done = AppButton("Listo", kind: .filled) {
              choice.isChoosingBehind = false
              render()
            }
            done.setAccessibilityIdentifier("behind-done")
            return imagesFooter(marked, row([statusLabel(countOf(marked)), spacer(), addButton(), done], spacing: Spacing.small))
          }
          let background = choice.groupOf(marked).map { SongBackground.images($0) }
          return imagesFooter(marked, actions(countOf(marked), background, !marked.isEmpty, addButton()))
        })
      made.isAddEnabled = !work.isBusy
      shelf = made
      return made
    }
    let motionBody = { () -> NSView in
      let actionsHolder = FlippedView()
      actionsHolder.translatesAutoresizingMaskIntoConstraints = false
      let showActions = {
        actionsHolder.removeAllSubviews()
        let background = choice.motion.map { motion in
          SongBackground.motion(MotionBackground(motion: motion, tempo: choice.tempo), behind: choice.groupOf(choice.behind))
        }
        _ = actionsHolder.pin(actions(choice.motion == nil ? "Elige una animación" : "", background, choice.motion != nil, nil))
      }
      let choiceView = MotionChoiceView(context: context, motion: choice.motion, tempo: choice.tempo, imageName: choice.behind.first)
      choiceView.onMotion = { motion in
        choice.motion = motion
        motions?.show(motion: motion, tempo: choice.tempo, imageName: choice.behind.first)
        showActions()
      }
      choiceView.onTempo = { tempo in
        choice.tempo = tempo
        motions?.show(motion: choice.motion, tempo: tempo, imageName: choice.behind.first)
        showActions()
      }
      motions = choiceView
      let behind = behindChoice(
        imageCount: choice.behind.count,
        onGeneral: {
          choice.behind = []
          render()
        },
        onImages: {
          choice.isChoosingBehind = true
          render()
        })
      showActions()
      return stretchedColumn([choiceView, behind, actionsHolder], spacing: Spacing.medium)
    }
    render = {
      motions = nil
      shelf = nil
      switchHolder.removeAllSubviews()
      _ = switchHolder.pin(SongBackgroundSwitch(selected: choice.kind) { kind in
        choice.kind = kind
        choice.isChoosingBehind = false
        render()
      })
      bodyHolder.removeAllSubviews()
      let body: NSView
      switch choice.kind {
      case .motion where choice.isChoosingBehind: body = images(true)
      case .motion: body = motionBody()
      case .media: body = images(false)
      case .none:
        body = stretchedColumn([generalBackgroundSample(context), actions("", nil, true, nil)], spacing: Spacing.medium)
      }
      _ = bodyHolder.pin(body)
    }
    work.onChange = { render() }
    render()
    let created = GallerySheet(title: "Fondo de la canción", detail: title, status: work.statusView)
    _ = created.body.pin(stretchedColumn([switchHolder, bodyHolder], spacing: Spacing.medium))
    work.attach(created)
    sheet = created
    created.present(over: window) {
      sheet = nil
      work.onChange = nil
      render = {}
    }
  }
}
