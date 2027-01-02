import AVFoundation
import AppKit
import Core

public final class LivePanelView: LiveView {
  private let screen: Screen
  private let gridHolder = FlippedView()
  private let grid: OutputGridView
  private let noOutputs = NoOutputsView()
  private let summary = AppLabel("", font: AppFont.body, lines: 0)
  private let failure = AppLabel("No se pudo cambiar la salida. Intenta de nuevo.", font: AppFont.body, lines: 0)
  private let videoBar: VideoPlayerBar
  private let controls: ProjectionControlsView
  private var outputsBefore = OutputsState()

  public init(screen: Screen) {
    self.screen = screen
    grid = OutputGridView(screen: screen)
    videoBar = VideoPlayerBar(context: screen.context)
    controls = ProjectionControlsView(screen: screen)
    super.init(frame: .zero)
    let card = BoxView.panelCard()
    gridHolder.translatesAutoresizingMaskIntoConstraints = false
    _ = gridHolder.pin(grid)
    _ = gridHolder.pin(noOutputs)
    let scroll = visibleScroll(gridHolder, padding: Insets.all(Spacing.medium))
    grid.availableHeight = (scroll.contentView, Spacing.medium * 2)
    let summaryBox = FlippedView()
    summaryBox.translatesAutoresizingMaskIntoConstraints = false
    _ = summaryBox.pin(column([summary, failure], spacing: 0), Insets(top: 0, left: Spacing.medium, bottom: 12, right: Spacing.medium))
    let divider = BoxView { BoxLook(fill: $0.border) }.fixed(height: 1)
    let controlsBox = FlippedView()
    controlsBox.translatesAutoresizingMaskIntoConstraints = false
    _ = controlsBox.pin(controls, Insets.all(Spacing.medium))
    let body = stretchedColumn([scroll, summaryBox, videoBar, divider, controlsBox])
    _ = card.pin(body)
    _ = pin(card)
    let height = scroll.heightAnchor.constraint(equalTo: gridHolder.heightAnchor, constant: Spacing.medium * 2)
    height.priority = .defaultLow
    height.isActive = true
    outputsBefore = screen.context.outputs.state
    watch(screen.context.outputs.store) { [weak self] state in self?.showOutputs(state) }
    watch(screen.context.projection.store) { [weak self] _ in self?.showSummary() }
  }

  public required init?(coder: NSCoder) { nil }

  private func showOutputs(_ state: OutputsState) {
    for change in outputChanges(outputsBefore, state) {
      NSAccessibility.post(
        element: self, notification: .announcementRequested,
        userInfo: [.announcement: change, .priority: NSAccessibilityPriorityLevel.high.rawValue])
    }
    outputsBefore = state
    grid.isHidden = state.connected.isEmpty
    noOutputs.isHidden = !state.connected.isEmpty
    showSummary()
  }

  private func showSummary() {
    let outputs = screen.context.outputs.state
    let isProjecting = outputs.connected.contains { outputs.openIds.contains($0.id) }
    if let title = screen.context.projection.state.liveContent?.title {
      summary.setText(isProjecting ? "En vivo: \(title)" : "Preparado: \(title)")
    } else {
      summary.setText("Nada en vivo")
    }
    failure.isHidden = !outputs.hasFailed
  }
}

public final class ProjectionControlsView: LiveView {
  private let screen: Screen
  private let clear: AppButton
  private let onlyBackground: AppButton
  private let slideshowHolder = FlippedView()
  private let pending = AppLabel("", font: AppFont.body)

  public init(screen: Screen) {
    self.screen = screen
    let context = screen.context
    clear = ProjectionControlsView.modeButton(.eraser, "Limpiar", "⌘ ⌫", isActive: { false }) { [weak context] in
      context?.clearScreen()
    }
    onlyBackground = ProjectionControlsView.modeButton(
      .image, "Solo fondo", "⌥ ⌫", isActive: { [weak context] in context?.projection.state.mode == .textHidden }
    ) { [weak context] in context?.projection.toggleMode(.textHidden) }
    super.init(frame: .zero)
    let previous = AppButton("", kind: .icon, icon: .up) { [weak context] in context?.projection.previous() }
    previous.toolTip = "Anterior"
    previous.setAccessibilityLabel("Anterior")
    let next = AppButton("", kind: .icon, icon: .down) { [weak context] in context?.projection.next() }
    next.toolTip = "Siguiente"
    next.setAccessibilityLabel("Siguiente")
    slideshowHolder.translatesAutoresizingMaskIntoConstraints = false
    let line = row([clear, onlyBackground, previous, next, slideshowHolder, pending], spacing: Spacing.small)
    _ = pin(line)
    watch(context.projection.store) { [weak self] _ in self?.refresh() }
    onChange(context.slideshow.store) { [weak self] in self?.refresh() }
    onChange(context.lineNumber.store) { [weak self] in self?.refresh() }
  }

  public required init?(coder: NSCoder) { nil }

  private static func modeButton(
    _ icon: AppIcon, _ label: String, _ shortcut: String, isActive: @escaping () -> Bool, _ action: @escaping () -> Void
  ) -> AppButton {
    let button = AppButton("\(label)  \(shortcut)", kind: .outlined, icon: icon, onPress: action)
    button.setAccessibilityLabel(label)
    button.look = { palette in
      var look = ButtonLook.of(.outlined, palette)
      let active = isActive()
      look.background = active ? palette.accentSurface : palette.raised
      look.border = active ? palette.accent : palette.border
      return look
    }
    return button
  }

  private func refresh() {
    let context = screen.context
    onlyBackground.paletteDidChange()
    slideshowHolder.removeAllSubviews()
    if let running = context.slideshow.general {
      _ = slideshowHolder.pin(
        slideshowButton(isRunning: running, origin: context.projection.state.liveContent?.origin) { [weak context] in
          context?.slideshow.toggle()
        })
    }
    slideshowHolder.isHidden = context.slideshow.general == nil
    if let number = context.lineNumber.state {
      pending.setText("Línea \(number)… Enter para proyectar")
      pending.isHidden = false
    } else {
      pending.isHidden = true
    }
  }
}

public let videoStep: TimeInterval = 10

public final class VideoPlayerBar: LiveView {
  private let context: AppContext
  private var clipSubscription: Subscription?

  public init(context: AppContext) {
    self.context = context
    super.init(frame: .zero)
    watch(context.video.store) { [weak self] state in self?.show(state) }
  }

  public required init?(coder: NSCoder) { nil }

  private func show(_ state: VideoState) {
    removeAllSubviews()
    clipSubscription = nil
    guard let clip = state.clip else {
      isHidden = true
      return
    }
    isHidden = false
    let video = context.video
    let view = VideoPreviewView(player: clip.player)
    view.wantsLayer = true
    view.layer?.cornerRadius = Spacing.small
    view.layer?.masksToBounds = true
    _ = view.fixed(width: 142, height: 80)
    let playPause = iconButton(.play, "Seguir (Espacio)") { [weak video] in video?.toggle() }
    let buttons = row(
      [
        iconButton(.toStart, "Volver al inicio") { [weak video] in video?.restart() },
        iconButton(.rewind, "Atrasar 10 segundos (←)") { [weak video] in video?.seekBy(-videoStep) }, playPause,
        iconButton(.fastForward, "Adelantar 10 segundos (→)") { [weak video] in video?.seekBy(videoStep) }, spacer(),
        iconButton(state.isMuted ? .volumeOff : .volume, state.isMuted ? "Devolver el sonido" : "Quitar el sonido") {
          [weak video] in video?.toggleMute()
        },
        volumeSlider(state.heardVolume),
      ], spacing: 0)
    let seek = VideoSeekBar(clip: clip) { [weak video] position in video?.seekTo(position) }
    clipSubscription = clip.moment.observe { moment in
      playPause.icon = moment.isPlaying ? .pause : .play
      let label = moment.isPlaying ? "Pausar (Espacio)" : "Seguir (Espacio)"
      playPause.toolTip = label
      playPause.setAccessibilityLabel(label)
    }
    let controls = stretchedColumn([buttons, seek])
    _ = pin(row([view, controls], spacing: Spacing.small), Insets(top: 0, left: Spacing.medium, bottom: Spacing.small, right: Spacing.medium))
  }

  private func iconButton(_ icon: AppIcon, _ label: String, _ action: @escaping () -> Void) -> AppButton {
    let button = AppButton("", kind: .icon, icon: icon, onPress: action)
    button.toolTip = label
    button.setAccessibilityLabel(label)
    return button
  }

  private func volumeSlider(_ value: Double) -> NSView {
    let slider = NSSlider(value: value, minValue: 0, maxValue: 1, target: nil, action: nil)
    slider.translatesAutoresizingMaskIntoConstraints = false
    slider.widthAnchor.constraint(equalToConstant: 110).isActive = true
    slider.isContinuous = true
    slider.setAccessibilityLabel("Volumen")
    let target = SliderTarget { [weak context] value in context?.video.changeVolume(value) }
    slider.target = target
    slider.action = #selector(SliderTarget.changed(_:))
    keep(Subscription { _ = target })
    return slider
  }
}

public final class SliderTarget: NSObject {
  private let onChange: (Double) -> Void

  public init(_ onChange: @escaping (Double) -> Void) {
    self.onChange = onChange
  }

  @objc public func changed(_ sender: NSSlider) { onChange(sender.doubleValue) }
}

public final class VideoPreviewView: NSView {
  public init(player: AVPlayer) {
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    let playerLayer = AVPlayerLayer(player: player)
    playerLayer.videoGravity = .resizeAspect
    playerLayer.backgroundColor = OutputStyle.black.cgColor
    layer = playerLayer
    wantsLayer = true
  }

  public required init?(coder: NSCoder) { nil }
}

public final class VideoSeekBar: LiveView {
  private let slider = NSSlider(value: 0, minValue: 0, maxValue: 1, target: nil, action: nil)
  private let elapsed = AppLabel("", font: AppFont.regular(13), color: { $0.mutedText })
  private let remaining = AppLabel("", font: AppFont.regular(13), color: { $0.mutedText })
  private let onSeek: (TimeInterval) -> Void
  private var moment = VideoMoment()
  private var target: SliderTarget?

  public init(clip: VideoClip, onSeek: @escaping (TimeInterval) -> Void) {
    self.onSeek = onSeek
    super.init(frame: .zero)
    for label in [elapsed, remaining] {
      label.alignment = .center
      label.widthAnchor.constraint(equalToConstant: 56).isActive = true
    }
    slider.translatesAutoresizingMaskIntoConstraints = false
    slider.isContinuous = true
    slider.setAccessibilityLabel("Posición del video")
    let target = SliderTarget { [weak self] value in self?.onSeek(value) }
    self.target = target
    slider.target = target
    slider.action = #selector(SliderTarget.changed(_:))
    _ = pin(row([elapsed, slider, remaining], spacing: Spacing.small))
    watch(clip.moment) { [weak self] moment in self?.show(moment) }
  }

  public required init?(coder: NSCoder) { nil }

  private func show(_ next: VideoMoment) {
    moment = next
    let isDragging = NSEvent.pressedMouseButtons != 0 && window?.firstResponder === slider
    let position = min(max(0, next.position), next.duration)
    if !isDragging {
      slider.maxValue = max(next.duration, 0.001)
      slider.doubleValue = position
    }
    elapsed.setText(videoTimeText(position))
    elapsed.setAccessibilityLabel("Lleva \(videoTimeText(position))")
    remaining.setText("-\(videoTimeText(next.duration - position))")
    remaining.setAccessibilityLabel("Falta \(videoTimeText(next.duration - position))")
  }
}
