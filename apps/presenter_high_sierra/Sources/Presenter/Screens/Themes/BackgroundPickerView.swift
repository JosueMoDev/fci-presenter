import AppKit
import Core

public final class BackgroundPickerView: LiveView {
  private static let minRowWidth: CGFloat = 540
  private static let minFullTitleWidth: CGFloat = 600
  private static let minIconWidth: CGFloat = 680

  private let screen: Screen
  private let card = BoxView.panelCard()
  private let animationButton: AnimationButton
  private var lastKey = ""

  public init(screen: Screen) {
    self.screen = screen
    animationButton = AnimationButton(screen: screen)
    super.init(frame: .zero)
    _ = pin(card)
    let refresh: () -> Void = { [weak self] in self?.rebuild() }
    onChange(screen.context.background.store, refresh)
    onChange(screen.context.backgroundImage.store, refresh)
    onChange(screen.context.backgroundGroup.store, refresh)
  }

  public required init?(coder: NSCoder) { nil }

  public override func layout() {
    super.layout()
    rebuild()
  }

  private func rebuild() {
    let context = screen.context
    let selected = context.background.state
    let chosen = context.backgroundImage.state
    let group = context.backgroundGroup.state
    let width = bounds.width - Spacing.medium * 2
    guard width > 0 else { return }
    let label: String
    if let chosen = chosen {
      label = chosen.isMissing ? "No se pudo abrir la imagen. Se usa \(selected.label)." : (group.map { "\($0.images.count) imágenes" } ?? "Imagen")
    } else {
      label = selected.label
    }
    let isMissing = chosen?.isMissing ?? false
    let needsTwoRows = width < BackgroundPickerView.minRowWidth || (isMissing && width < BackgroundPickerView.minIconWidth)
    let isShort = width < BackgroundPickerView.minFullTitleWidth
    let hasIcon = width >= BackgroundPickerView.minIconWidth
    let key = "\(selected)|\(label)|\(chosen?.name ?? "")|\(chosen?.image != nil)|\(needsTwoRows)|\(isShort)|\(hasIcon)"
    guard key != lastKey else { return }
    lastKey = key
    card.removeAllSubviews()
    animationButton.removeFromSuperview()
    let swatches = swatchesView(selected, chosen?.image)
    let body: NSView
    if needsTwoRows {
      body = column([row([title(label, isShort: false), spacer(), animationButton], spacing: Spacing.small), swatches], spacing: Spacing.small)
    } else {
      var parts: [NSView] = []
      if hasIcon { parts.append(IconView(.image, size: 24, color: { $0.mutedText })) }
      parts += [title(label, isShort: isShort), spacer(), swatches, animationButton]
      body = row(parts, spacing: Spacing.small)
    }
    _ = card.pin(body, Insets.all(Spacing.medium))
  }

  private func title(_ label: String, isShort: Bool) -> NSView {
    let heading = AppLabel(isShort ? "Fondo" : "Fondo de proyección", font: AppFont.body)
    heading.setAccessibilityLabel("Fondo de proyección")
    let detail = AppLabel(label, font: AppFont.regular(13), color: { $0.mutedText }, lines: 2)
    return column([heading, detail], spacing: 0)
  }

  private func swatchesView(_ selected: OutputBackgroundStyle, _ image: CGImage?) -> NSView {
    let context = screen.context
    var items: [NSView] = OutputBackgroundStyle.allCases.map { style in
      BackgroundSwatch(tooltip: style.label, isSelected: image == nil && style == selected, style: style, image: nil) {
        [weak context] in
        context?.backgroundGroup.end()
        context?.backgroundImage.clear()
        context?.background.select(style)
      }
    }
    items.append(
      BackgroundSwatch(tooltip: "Elegir una imagen", isSelected: image != nil, style: nil, image: image) { [weak screen] in
        screen?.dialogs.showImageGallery()
      })
    return WrapView(spacing: Spacing.small, items: items)
  }
}
