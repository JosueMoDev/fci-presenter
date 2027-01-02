import AppKit
import Core

public func contentCountLabel(_ content: ProjectableContent) -> String {
  let count = content.fragments.count
  if ServiceFile.isVideo(content) { return "Video" }
  return ServiceFile.isPdf(content)
    ? "\(count) \(count == 1 ? "página" : "páginas")" : "\(count) \(count == 1 ? "imagen" : "imágenes")"
}

public final class VideoStandIn: NSView {
  public init() {
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    wantsLayer = true
    layer?.backgroundColor = OutputStyle.black.cgColor
    let icon = IconView(.film, size: 40, color: { _ in .white })
    addSubview(icon)
    NSLayoutConstraint.activate([
      icon.centerXAnchor.constraint(equalTo: centerXAnchor), icon.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
  }

  public required init?(coder: NSCoder) { nil }
}

public final class VideoSummaryView: LiveView {
  private var control: PlayControl?

  public init(context: AppContext, content: ProjectableContent) {
    super.init(frame: .zero)
    let standIn = VideoStandIn()
    _ = standIn.fixed(width: 320, height: 180)
    let button = AppButton("Reproducir", kind: .filled, icon: .play)
    control = PlayControl(context: context, content: content, label: "Reproducir") { label, icon in
      button.setTitle(label)
      button.icon = icon
    }
    button.onPress = { [weak self] in self?.control?.press() }
    let stack = column([standIn, button], spacing: Spacing.medium, alignment: .centerX)
    addSubview(stack)
    NSLayoutConstraint.activate([
      stack.centerXAnchor.constraint(equalTo: centerXAnchor), stack.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
  }

  public required init?(coder: NSCoder) { nil }
}

public final class ContentActionsButton: AppButton {
  public init(screen: Screen, origin: ContentOrigin) {
    super.init("Editar", kind: .outlined)
    onPress = { [weak screen] in
      guard let screen = screen else { return }
      let ports = screen.context.ports
      if origin.module == Announcement.module {
        ports.announcements.find(origin.id).onValue { [weak screen] found in
          if let found = found { screen?.dialogs.showAnnouncementEditor(found) }
        }
      } else {
        ports.songs.find(origin.id).onValue { [weak screen] found in
          if let found = found { screen?.dialogs.showSongEditor(found) }
        }
      }
    }
  }

  public required init?(coder: NSCoder) { nil }
}

public final class SongBackgroundButton: LiveView {
  private let screen: Screen
  private let songId: String
  private let button: AppButton
  private let sample = OutputBackgroundLayer()
  private let motion = OutputMotionLayer()
  private let sampleView = NSView()

  public init(screen: Screen, song: ProjectableContent) {
    self.screen = screen
    songId = song.origin.id
    let songId = self.songId
    let title = song.title
    button = AppButton("Fondos", kind: .outlined, icon: .image) { [weak screen] in
      screen?.dialogs.showSongBackground(songId: songId, title: title)
    }
    super.init(frame: .zero)
    button.toolTip = "Fondo de la canción"
    sampleView.wantsLayer = true
    sampleView.layer?.cornerRadius = 4
    sampleView.layer?.masksToBounds = true
    sampleView.layer?.addSublayer(sample)
    sampleView.layer?.addSublayer(motion)
    sampleView.frame = NSRect(x: 0, y: 0, width: 28, height: 18)
    sample.frame = sampleView.bounds
    motion.frame = sampleView.bounds
    _ = pin(button)
    let rotations = screen.context.songRotations
    rotations.watch(songId)
    keep(Subscription { [weak rotations] in rotations?.unwatch(songId) })
    let refresh: () -> Void = { [weak self] in self?.refresh() }
    onChange(screen.context.songBackgrounds.store, refresh)
    onChange(rotations.watched, refresh)
    onChange(screen.context.background.store, refresh)
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  private func refresh() {
    let context = screen.context
    guard context.songBackgrounds.state[songId] != nil else {
      button.customImage = nil
      button.icon = .image
      return
    }
    let shown = context.songRotations.watched.value[songId] ?? context.songRotations.shownBackground(songId)
    let style = context.background.state
    withoutAnimation {
      sample.show(style: style, image: shown.image, fades: false)
      if let chosen = shown.motion {
        motion.isHidden = false
        motion.show(motion: chosen.motion, tempo: chosen.tempo, style: style, isOverImage: shown.image != nil, isAnimated: false)
      } else {
        motion.isHidden = true
        motion.stop()
      }
    }
    button.customImage = snapshot()
  }

  private func snapshot() -> NSImage? {
    let size = sampleView.bounds.size
    guard let layer = sampleView.layer else { return nil }
    let image = NSImage(size: size)
    image.lockFocusFlipped(false)
    if let graphics = NSGraphicsContext.current?.cgContext {
      let path = CGPath(roundedRect: CGRect(origin: .zero, size: size), cornerWidth: 4, cornerHeight: 4, transform: nil)
      graphics.addPath(path)
      graphics.clip()
      layer.render(in: graphics)
    }
    image.unlockFocus()
    return image
  }
}

public final class SongBackgroundNotice: LiveView {
  public init(context: AppContext, songId: String) {
    super.init(frame: .zero)
    let label = AppLabel("No se pudo abrir el fondo de esta canción. Se usa el fondo general.", font: AppFont.body, lines: 0)
    _ = pin(label, Insets(top: 0, left: Spacing.medium, bottom: Spacing.medium, right: Spacing.medium))
    let rotations = context.songRotations
    rotations.watch(songId)
    keep(Subscription { [weak rotations] in rotations?.unwatch(songId) })
    watch(rotations.missing) { [weak self] missing in
      let isMissing = missing.contains(songId)
      guard let self = self, self.isHidden == isMissing else { return }
      self.isHidden = !isMissing
      if isMissing {
        NSAccessibility.post(
          element: label, notification: .announcementRequested,
          userInfo: [.announcement: label.stringValue, .priority: NSAccessibilityPriorityLevel.high.rawValue])
      }
    }
  }

  public required init?(coder: NSCoder) { nil }
}
