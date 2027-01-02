import AppKit
import Core

public final class AnimationButton: LiveView {
  private let screen: Screen
  private let toggle: AppButton
  private let chooser: AppButton

  public init(screen: Screen) {
    self.screen = screen
    let context = screen.context
    toggle = AppButton("", kind: .outlined, icon: .party) { [weak context] in context?.animation.toggle() }
    chooser = AppButton("", kind: .outlined, icon: .down) { [weak screen] in screen?.dialogs.showAnimations() }
    super.init(frame: .zero)
    chooser.toolTip = "Elegir animación"
    chooser.setAccessibilityLabel("Elegir animación")
    _ = pin(row([toggle, chooser], spacing: 1))
    toggle.widthAnchor.constraint(lessThanOrEqualToConstant: 124 + 12 * 2 + 18 + Spacing.small).isActive = true
    onChange(context.animation.store) { [weak self] in self?.refresh() }
    onChange(context.settings.store) { [weak self] in self?.refresh() }
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  private func refresh() {
    let context = screen.context
    let isOn = context.animation.isOn
    toggle.setTitle(context.settings.state.animation.label)
    toggle.setAccessibilityLabel("Animación")
    toggle.setAccessibilityValue(isOn ? "Activada" : "Desactivada")
    toggle.toolTip = isOn ? "Quitar la animación" : "Poner la animación"
    let style = { (palette: Palette, isLeft: Bool) -> ButtonLook in
      var look = ButtonLook.of(.outlined, palette)
      look.padding = isLeft ? 12 : 0
      look.minWidth = isLeft ? 0 : 36
      look.iconSize = 18
      look.background = isOn ? palette.accent : palette.raised
      look.foreground = isOn ? palette.onAccent : palette.text
      look.border = isOn ? palette.accent : palette.border
      return look
    }
    toggle.look = { style($0, true) }
    chooser.look = { style($0, false) }
    toggle.wantsLayer = true
    toggle.layer?.maskedCorners = [.layerMinXMinYCorner, .layerMinXMaxYCorner]
    chooser.wantsLayer = true
    chooser.layer?.maskedCorners = [.layerMaxXMinYCorner, .layerMaxXMaxYCorner]
  }
}
