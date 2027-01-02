import AppKit
import Core

public final class FileCardView: LiveView {
  private let frameBox = LiveFrame()
  private var control: PlayControl?

  public init(context: AppContext, content: ProjectableContent, isLive: Bool, identifier: String, onOpen: @escaping () -> Void, onRemove: @escaping () -> Void) {
    super.init(frame: .zero)
    setAccessibilityIdentifier(identifier)
    frameBox.isLive = isLive
    frameBox.onTap = onOpen
    var parts: [NSView] = []
    if let preview = FileCardView.preview(context, content) {
      let clip = TopRoundedView()
      _ = clip.pin(preview)
      parts.append(clip)
    }
    let icon: AppIcon = ServiceFile.isVideo(content) ? .film : ServiceFile.isPdf(content) ? .document : .image
    let title = AppLabel(content.title, font: AppFont.semibold(14))
    title.lineBreakMode = .byTruncatingTail
    title.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    let detail: NSView = isLive ? liveLabel() : AppLabel(contentCountLabel(content), font: AppFont.regular(13), color: { $0.mutedText })
    let heading = row([IconView(icon, size: 20, color: { $0.accent }), stretchedColumn([title, detail], spacing: 0)], spacing: Spacing.small, alignment: .top)
    let play = AppButton("Reproducir", kind: .outlined, icon: .play)
    control = PlayControl(context: context, content: content, label: "Reproducir") { label, icon in
      play.setTitle(label)
      play.icon = icon
    }
    play.onPress = { [weak self] in self?.control?.press() }
    let remove = AppButton("", kind: .icon, icon: .close, onPress: onRemove)
    remove.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.iconSize = 18
      look.foreground = palette.mutedText
      return look
    }
    remove.toolTip = "Quitar del servicio"
    remove.setAccessibilityLabel("Quitar del servicio")
    let playHolder = FlippedView()
    playHolder.translatesAutoresizingMaskIntoConstraints = false
    _ = playHolder.pin(row([play, spacer()], spacing: 0))
    let actions = row([playHolder, ProjectToButton(context: context, content: content), remove], spacing: 0)
    let bottom = FlippedView()
    bottom.translatesAutoresizingMaskIntoConstraints = false
    _ = bottom.pin(stretchedColumn([heading, actions], spacing: 12), Insets.all(12))
    parts.append(bottom)
    _ = frameBox.pin(stretchedColumn(parts))
    _ = pin(frameBox)
  }

  public required init?(coder: NSCoder) { nil }

  private static func preview(_ context: AppContext, _ content: ProjectableContent) -> NSView? {
    guard let first = content.fragments.first else { return nil }
    if let picture = first.picture {
      let view = PictureThumbnailView(cache: context.pictures.thumbnails)
      view.show(picture)
      return view
    }
    guard first.video != nil else { return nil }
    let standIn = VideoStandIn()
    standIn.translatesAutoresizingMaskIntoConstraints = false
    standIn.heightAnchor.constraint(equalTo: standIn.widthAnchor, multiplier: 9.0 / 16.0).isActive = true
    return standIn
  }
}

private final class TopRoundedView: FlippedView {
  override init(frame: NSRect) {
    super.init(frame: frame)
    translatesAutoresizingMaskIntoConstraints = false
    wantsLayer = true
  }

  required init?(coder: NSCoder) { nil }

  override func layout() {
    super.layout()
    guard let layer = layer else { return }
    layer.cornerRadius = Spacing.controlRadius
    layer.masksToBounds = true
    layer.maskedCorners = layer.contentsAreFlipped()
      ? [.layerMinXMinYCorner, .layerMaxXMinYCorner] : [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
  }
}
