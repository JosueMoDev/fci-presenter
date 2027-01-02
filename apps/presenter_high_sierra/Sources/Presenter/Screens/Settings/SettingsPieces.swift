import AppKit
import Core

private let tallButton: CGFloat = 49
private let letterSize: CGFloat = 16
private let families: [(TextFamily, String)] = [(.sans, "Sencilla"), (.serif, "Con serifa")]
private let thicknesses: [(TextThickness, String)] = [(.regular, "Delgada"), (.bold, "Gruesa")]
private let scales: [(TextScale, String, CGFloat)] = [(.large, "Grande", 20), (.medium, "Mediano", 16), (.small, "Pequeño", 12)]
private let tones: [(TextTone, String)] = [(.white, "Blanco"), (.cream, "Crema"), (.lilac, "Lila")]
private let placements: [(TextPlacement, String, AppIcon)] = [(.center, "Centro", .alignCenter), (.justified, "Justificado", .alignJustify)]
private let shadows: [(Bool, String)] = [(false, "Sin sombra"), (true, "Con sombra")]
private let appearances: [(Appearance, String)] = [(.system, "Sistema"), (.light, "Claro"), (.dark, "Oscuro")]

public func themeSample(_ context: AppContext, _ theme: ProjectionTheme) -> NSView {
  let live = LiveOutputView(context: context, outputId: nil, isPreview: true)
  live.fixedState = sampleVerse
  live.isAnimated = false
  live.showsAnimation = false
  live.theme = theme
  live.wantsLayer = true
  live.layer?.cornerRadius = Spacing.small
  live.layer?.masksToBounds = true
  live.translatesAutoresizingMaskIntoConstraints = false
  live.heightAnchor.constraint(equalTo: live.widthAnchor, multiplier: 9.0 / 16.0).isActive = true
  return live
}

public func themeOptions(_ context: AppContext, theme: ProjectionTheme, fits: Bool, onChanged: @escaping (ProjectionTheme) -> Void) -> NSView {
  let family = settingRow(
    "Letra",
    families.map { value, label in
      ChoiceButton(label, isSelected: value == theme.family, height: tallButton, sample: letterSample("Aa", fontSize: letterSize, theme: ProjectionTheme(family: value))) {
        onChanged(theme.with(family: value))
      }
    })
  let thickness = settingRow(
    "Grosor",
    thicknesses.map { value, label in
      ChoiceButton(label, isSelected: value == theme.thickness, height: tallButton, sample: letterSample("Aa", fontSize: letterSize, theme: ProjectionTheme(thickness: value))) {
        onChanged(theme.with(thickness: value))
      }
    })
  let scale = settingRow(
    "Tamaño máximo",
    scales.map { value, label, size in
      ChoiceButton(label, isSelected: value == theme.scale, sample: letterSample("A", fontSize: size, theme: ProjectionTheme(thickness: .bold))) {
        onChanged(theme.with(scale: value))
      }
    })
  let tone = settingRow(
    "Color del texto",
    tones.map { value, label in
      ChoiceButton(label, isSelected: value == theme.tone, sample: toneSample(value)) { onChanged(theme.with(tone: value)) }
    })
  let placement = settingRow(
    "Alineación",
    placements.map { value, label, icon in
      ChoiceButton(label, isSelected: value == theme.placement, sample: iconSample(icon, size: 16)) { onChanged(theme.with(placement: value)) }
    })
  let shadow = settingRow(
    "Sombra",
    shadows.map { value, label in
      ChoiceButton(label, isSelected: value == theme.hasShadow, sample: letterSample("A", fontSize: letterSize, theme: ProjectionTheme(thickness: .bold, hasShadow: value))) {
        onChanged(theme.with(hasShadow: value))
      }
    })
  let sample = themeSample(context, theme)
  let top: NSView
  if fits {
    let right = stretchedColumn([family, spacer(), thickness])
    top = SettingsColumns.make(sample, right, fits: true)
    right.heightAnchor.constraint(greaterThanOrEqualTo: sample.heightAnchor).isActive = true
  } else {
    sample.widthAnchor.constraint(lessThanOrEqualToConstant: 420).isActive = true
    let wide = sample.widthAnchor.constraint(equalToConstant: 420)
    wide.priority = .defaultHigh
    wide.isActive = true
    let holder = FlippedView()
    holder.translatesAutoresizingMaskIntoConstraints = false
    holder.addSubview(sample)
    NSLayoutConstraint.activate([
      sample.leadingAnchor.constraint(equalTo: holder.leadingAnchor), sample.topAnchor.constraint(equalTo: holder.topAnchor),
      sample.bottomAnchor.constraint(equalTo: holder.bottomAnchor), sample.trailingAnchor.constraint(lessThanOrEqualTo: holder.trailingAnchor),
    ])
    top = stretchedColumn([holder, family, thickness], spacing: SettingsColumns.rowGap)
  }
  return stretchedColumn(
    [top, SettingsColumns.make(scale, tone, fits: fits), SettingsColumns.make(placement, shadow, fits: fits)],
    spacing: SettingsColumns.rowGap)
}

public func defaultVersionPicker(_ context: AppContext, chosenId: String, onChoose: @escaping (String) -> Void) -> NSView {
  let versions = context.bible.state.versions
  let isPresent = versions.contains { $0.id == chosenId }
  let buttons: [NSView] = versions.map { version in
    let button = ChoiceButton(version.abbreviation, isSelected: version.id == chosenId) { onChoose(version.id) }
    button.setAccessibilityIdentifier("default-version-\(version.id)")
    return button
  }
  let note = AppLabel(
    isPresent
      ? "La Biblia abre siempre en esta versión. Lo que está en vivo no cambia."
      : "La versión \(chosenId) no está en esta computadora. Se usa la siguiente disponible.",
    font: AppFont.regular(12), color: { $0.mutedText }, lines: 0)
  return stretchedColumn([settingRow("Versión por defecto", buttons), note], spacing: Spacing.small)
}

public func appearancePicker(chosen: Appearance, onChoose: @escaping (Appearance) -> Void) -> NSView {
  settingRow(
    "Solo cambia este panel. Lo que se proyecta queda igual.",
    appearances.map { value, label in
      let button = ChoiceButton(label, isSelected: value == chosen, sample: appearanceSample(value)) { onChoose(value) }
      button.setAccessibilityIdentifier("appearance-\(value)")
      return button
    })
}

public final class AssetFolderPicker: LiveView {
  private static let padding: CGFloat = 11
  private static let minWidthInOneRow: CGFloat = 480
  private static let folderIconSize: CGFloat = 43
  private let context: AppContext
  private let location: AssetLocation?
  private let isApplied: Bool
  private let onChoose: (AssetLocation) -> Void
  private let box = BoxView { BoxLook(fill: $0.background, border: $0.border, radius: Spacing.controlRadius) }
  private var status: AssetFolderStatus?
  private var isOneRow: Bool?

  public init(context: AppContext, location: AssetLocation?, isApplied: Bool, onChoose: @escaping (AssetLocation) -> Void) {
    self.context = context
    self.location = location
    self.isApplied = isApplied
    self.onChoose = onChoose
    super.init(frame: .zero)
    _ = pin(box)
    onChange(context.gallery.store) { [weak self] in self?.inspect() }
    inspect()
    build()
  }

  public required init?(coder: NSCoder) { nil }

  public override func layout() {
    super.layout()
    let oneRow = bounds.width >= AssetFolderPicker.minWidthInOneRow
    if oneRow != isOneRow { build() }
  }

  private func inspect() {
    context.ports.assets.inspect(location).onValue { [weak self] found in
      self?.status = found
      self?.build()
    }
  }

  private func build() {
    let oneRow = bounds.width >= AssetFolderPicker.minWidthInOneRow
    isOneRow = oneRow
    box.removeAllSubviews()
    let padding = AssetFolderPicker.padding
    let content: NSView
    if oneRow {
      let actionsHolder = FlippedView()
      actionsHolder.translatesAutoresizingMaskIntoConstraints = false
      let shown = actions()
      actionsHolder.addSubview(shown)
      NSLayoutConstraint.activate([
        actionsHolder.heightAnchor.constraint(equalToConstant: AssetFolderPicker.folderIconSize),
        shown.centerYAnchor.constraint(equalTo: actionsHolder.centerYAnchor), shown.leadingAnchor.constraint(equalTo: actionsHolder.leadingAnchor),
        shown.trailingAnchor.constraint(equalTo: actionsHolder.trailingAnchor),
      ])
      content = row([folder(), actionsHolder], spacing: padding, alignment: .top)
    } else {
      content = stretchedColumn([folder(), actions()], spacing: padding)
    }
    _ = box.pin(content, Insets.all(padding))
  }

  private func folder() -> NSView {
    let path = status?.path ?? location?.folder ?? ""
    let title = AppLabel("Carpeta de recursos", font: AppFont.semibold(14))
    let shown = AppLabel(path, font: AppFont.regular(12), color: { $0.mutedText })
    shown.lineBreakMode = .byTruncatingMiddle
    shown.toolTip = path
    var lines: [NSView] = [title, shown]
    if let status = status, !status.isAvailable {
      lines.append(AppLabel("No se puede usar esta ubicación. Elígela de nuevo o elige otra.", font: AppFont.regular(12), color: { $0.mutedText }, lines: 0))
    }
    for line in lines { line.setContentCompressionResistancePriority(.defaultLow, for: .horizontal) }
    let texts = stretchedColumn(lines, spacing: 0)
    let holder = FlippedView()
    holder.translatesAutoresizingMaskIntoConstraints = false
    holder.addSubview(texts)
    NSLayoutConstraint.activate([
      holder.heightAnchor.constraint(greaterThanOrEqualToConstant: AssetFolderPicker.folderIconSize),
      texts.leadingAnchor.constraint(equalTo: holder.leadingAnchor), texts.trailingAnchor.constraint(equalTo: holder.trailingAnchor),
      texts.centerYAnchor.constraint(equalTo: holder.centerYAnchor), texts.topAnchor.constraint(greaterThanOrEqualTo: holder.topAnchor),
    ])
    return row([iconTile(.folder, size: AssetFolderPicker.folderIconSize), holder], spacing: AssetFolderPicker.padding, alignment: .top)
  }

  private func actions() -> NSView {
    let style: (Palette) -> ButtonLook = { palette in
      var look = ButtonLook.of(.outlined, palette)
      look.padding = AssetFolderPicker.padding
      look.iconSize = 16
      look.font = AppFont.medium(13)
      return look
    }
    let change = AppButton("Cambiar ubicación", kind: .outlined, icon: .pencil) { [weak self] in self?.choose() }
    change.look = style
    let open = AppButton("Abrir carpeta", kind: .outlined, icon: .openOutside) { [weak self] in self?.reveal() }
    open.look = style
    open.isEnabled = isApplied && (status?.isAvailable ?? false)
    return WrapView(spacing: Spacing.small, items: [change, open])
  }

  private func choose() {
    context.ports.locations.choose().onValue { [weak self] chosen in
      guard let self = self, let chosen = chosen, self.window != nil else { return }
      self.onChoose(chosen)
    }
  }

  private func reveal() {
    guard let path = status?.path else { return }
    context.ports.locations.reveal(path).onValue { [weak self] isShown in
      if !isShown { self?.context.notify("No se pudo abrir la carpeta.") }
    }
  }
}
