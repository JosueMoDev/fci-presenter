import AppKit
import Core

public final class ServiceTextField: LiveView {
  public let field: AppTextField?
  public let area: TextArea?
  public var onSubmit: (() -> Void)?
  private let onChange: (String) -> Void

  public init(
    label: String, text: String, lines: Int = 1, hint: String? = nil, prefix: NSView? = nil, identifier: String,
    onChange: @escaping (String) -> Void
  ) {
    self.onChange = onChange
    let title = AppLabel(label, font: AppFont.regular(13), color: { $0.mutedText })
    title.setAccessibilityElement(false)
    let input: NSView
    if lines > 1 {
      let made = TextArea(placeholder: hint ?? "", text: text, minLines: lines, maxLines: lines)
      made.textView.setAccessibilityLabel(label)
      made.textView.setAccessibilityIdentifier(identifier)
      area = made
      field = nil
      input = made
    } else {
      let made = AppTextField(placeholder: hint ?? "", text: text)
      made.setAccessibilityLabel(label)
      made.setAccessibilityIdentifier(identifier)
      let box = FieldBox(made, isTall: true, leading: prefix)
      box.look = { BoxLook(fill: $0.raised, border: $0.fieldBorder, radius: Spacing.controlRadius) }
      field = made
      area = nil
      input = box
    }
    super.init(frame: .zero)
    field?.onChange = { [weak self] written in self?.onChange(written) }
    field?.onSubmit = { [weak self] _ in self?.onSubmit?() }
    area?.onChange = { [weak self] written in self?.onChange(written) }
    _ = pin(stretchedColumn([title, input], spacing: 6))
  }

  public required init?(coder: NSCoder) { nil }

  public var text: String {
    get { field?.text ?? area?.text ?? "" }
    set {
      guard newValue != text else { return }
      field?.text = newValue
      area?.text = newValue
    }
  }

  public var focusTarget: NSView? { field ?? area?.textView }

  public func focus() {
    guard let target = focusTarget else { return }
    window?.makeFirstResponder(target)
  }
}

public final class ProjectionSample: LiveView {
  public init(context: AppContext, content: ProjectableContent, fragment: Fragment? = nil, radius: CGFloat = Spacing.controlRadius) {
    super.init(frame: .zero)
    let live = LiveOutputView(context: context, outputId: nil, isPreview: true)
    live.showsAnimation = false
    live.isAnimated = false
    live.fixedState = ProjectionState(liveContent: content, liveFragment: fragment ?? content.fragments.first)
    live.wantsLayer = true
    live.layer?.cornerRadius = radius
    live.layer?.masksToBounds = true
    _ = pin(live)
    heightAnchor.constraint(equalTo: widthAnchor, multiplier: 9.0 / 16.0).isActive = true
    let songId = content.origin.module == Song.module ? content.origin.id : nil
    if let songId = songId {
      let rotations = context.songRotations
      rotations.watch(songId)
      keep(Subscription { [weak rotations] in rotations?.unwatch(songId) })
      onChange(rotations.watched) { [weak live] in live?.render() }
    }
  }

  public required init?(coder: NSCoder) { nil }
}

public final class ProjectToButton: LiveView {
  public init(context: AppContext, content: ProjectableContent?, fragment: Fragment? = nil) {
    super.init(frame: .zero)
    let button = AppButton("", kind: .icon, icon: .screenPlay) { [weak context] in
      guard let content = content else { return }
      _ = context?.chooseAndProject(content, fragment: fragment)
    }
    button.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.height = 36
      look.minWidth = 36
      look.iconSize = 20
      look.foreground = palette.mutedText
      return look
    }
    button.toolTip = "Proyectar en…"
    button.setAccessibilityLabel("Proyectar en…")
    let holder = FlippedView()
    holder.translatesAutoresizingMaskIntoConstraints = false
    holder.addSubview(button)
    NSLayoutConstraint.activate([
      holder.widthAnchor.constraint(equalToConstant: Spacing.tallControlHeight),
      holder.heightAnchor.constraint(equalToConstant: Spacing.tallControlHeight),
      button.centerXAnchor.constraint(equalTo: holder.centerXAnchor), button.centerYAnchor.constraint(equalTo: holder.centerYAnchor),
    ])
    _ = pin(holder)
    watch(context.outputs.store) { [weak self, weak context] _ in
      self?.isHidden = content == nil || !(context?.canChooseOutput ?? false)
    }
  }

  public required init?(coder: NSCoder) { nil }
}

public final class ProjectButton: LiveView {
  private var control: PlayControl?

  public init(context: AppContext, identifier: String, content: ProjectableContent?, label: String = "Proyectar") {
    super.init(frame: .zero)
    let button = AppButton(label, kind: .outlined, icon: .play)
    button.isTall = true
    button.setAccessibilityIdentifier(identifier)
    if let content = content {
      control = PlayControl(context: context, content: content, label: label) { title, icon in
        button.setTitle(title)
        button.icon = icon
      }
      button.onPress = { [weak self] in self?.control?.press() }
    } else {
      button.isEnabled = false
    }
    _ = pin(row([button, ProjectToButton(context: context, content: content)], spacing: Spacing.small))
  }

  public required init?(coder: NSCoder) { nil }
}

public final class LiveFrame: BoxView {
  public var onTap: (() -> Void)?
  public var isLive = false { didSet { if isLive != oldValue { refreshLook() } } }

  public init() {
    super.init { _ in BoxLook() }
    refreshLook()
  }

  public required init?(coder: NSCoder) { nil }

  private func refreshLook() {
    let live = isLive
    look = { BoxLook(fill: $0.raised, border: live ? $0.positive : $0.border, radius: Spacing.controlRadius) }
  }

  public override func mouseDown(with event: NSEvent) {}

  public override func mouseUp(with event: NSEvent) {
    if bounds.contains(convert(event.locationInWindow, from: nil)) { onTap?() }
  }
}

public func liveLabel() -> AppLabel { AppLabel("En vivo", font: AppFont.regular(13), color: { $0.positive }) }

public final class ServiceRowView: LiveView {
  private static let noteWidth: CGFloat = 180

  private let frameBox = LiveFrame()
  private var control: PlayControl?

  public init(
    context: AppContext, title: String, isLive: Bool, content: ProjectableContent, fragment: Fragment? = nil,
    canProject: Bool = true, hasLiveButton: Bool = false, leading: NSView? = nil, subtitle: String? = nil, note: String? = nil,
    identifier: String? = nil, onEdit: (() -> Void)? = nil, onRemove: (() -> Void)? = nil, onOpen: (() -> Void)? = nil
  ) {
    super.init(frame: .zero)
    frameBox.isLive = isLive
    frameBox.onTap = onOpen
    let heading = AppLabel(title, font: AppFont.body, lines: 2)
    var texts: [NSView] = [heading]
    if let subtitle = subtitle { texts.append(AppLabel(subtitle, font: AppFont.regular(13), color: { $0.mutedText })) }
    let titles = column(texts, spacing: 0)
    let titlesBox = FlippedView()
    titlesBox.translatesAutoresizingMaskIntoConstraints = false
    _ = titlesBox.pin(titles, Insets.symmetric(horizontal: 0, vertical: Spacing.small))
    titlesBox.setContentHuggingPriority(.defaultLow, for: .horizontal)
    var parts: [NSView] = []
    if let leading = leading { parts.append(leading) }
    parts.append(titlesBox)
    if isLive {
      parts.append(liveLabel())
    } else if let note = note {
      let label = AppLabel(note, font: AppFont.regular(13), color: { $0.mutedText })
      label.widthAnchor.constraint(lessThanOrEqualToConstant: ServiceRowView.noteWidth).isActive = true
      parts.append(label)
    }
    var buttons: [NSView] = []
    if canProject {
      let play = ServiceRowView.button(.play, "Proyectar", isOn: hasLiveButton && isLive)
      control = PlayControl(context: context, content: content, fragment: fragment, stopsWhenLive: true, label: "Proyectar") {
        label, icon in
        play.icon = icon
        play.toolTip = label
        play.setAccessibilityLabel(label)
      }
      play.onPress = { [weak self] in self?.control?.press() }
      buttons.append(play)
      buttons.append(ProjectToButton(context: context, content: content, fragment: fragment))
    }
    if let onEdit = onEdit {
      let edit = ServiceRowView.button(.pencil, "Corregir")
      edit.onPress = onEdit
      buttons.append(edit)
    }
    if let onRemove = onRemove {
      let remove = ServiceRowView.button(.close, "Quitar del servicio")
      remove.onPress = onRemove
      buttons.append(remove)
    }
    parts.append(row(buttons, spacing: 0))
    _ = frameBox.pin(row(parts, spacing: Spacing.small), Insets(top: 0, left: 14, bottom: 0, right: 4))
    _ = pin(frameBox)
    frameBox.heightAnchor.constraint(greaterThanOrEqualToConstant: Spacing.tallControlHeight).isActive = true
    if let identifier = identifier { setAccessibilityIdentifier(identifier) }
  }

  public required init?(coder: NSCoder) { nil }

  public static func button(_ icon: AppIcon, _ tooltip: String, isOn: Bool = false) -> AppButton {
    let button = AppButton("", kind: .icon, icon: icon)
    button.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.height = Spacing.tallControlHeight
      look.minWidth = Spacing.tallControlHeight
      look.iconSize = 18
      look.foreground = isOn ? palette.positive : palette.mutedText
      return look
    }
    button.toolTip = tooltip
    button.setAccessibilityLabel(tooltip)
    return button
  }
}

public final class EntryForm: LiveView {
  private static let maxLines = 4

  private let area: TextArea
  private let problem = AppLabel("", font: AppFont.regular(12), color: { $0.danger }, lines: 0)
  private let onAdd: (String) -> String?

  public init(fieldIdentifier: String, buttonIdentifier: String, hint: String, onAdd: @escaping (String) -> String?) {
    self.onAdd = onAdd
    area = TextArea(placeholder: hint, minLines: 1, maxLines: EntryForm.maxLines)
    super.init(frame: .zero)
    area.textView.setAccessibilityIdentifier(fieldIdentifier)
    area.onChange = { [weak self] written in self?.follow(written) }
    area.textView.onKey = { [weak self] event in
      let isEnter = event.keyCode == KeyCode.enter || event.keyCode == KeyCode.numpadEnter
      guard isEnter, KeyboardState.hasNoModifier(event) else { return false }
      self?.add()
      return true
    }
    let button = AppButton("Agregar", kind: .outlined) { [weak self] in self?.add() }
    button.isTall = true
    button.setAccessibilityIdentifier(buttonIdentifier)
    problem.isHidden = true
    _ = pin(row([stretchedColumn([area, problem], spacing: 4), button], spacing: Spacing.small, alignment: .top))
  }

  public required init?(coder: NSCoder) { nil }

  public var focusTarget: NSView { area.textView }

  private func follow(_ written: String) {
    if written.rangeOfCharacter(from: CharacterSet(charactersIn: "\r\n")) != nil { return add() }
    if !problem.isHidden { problem.isHidden = true }
  }

  private func add() {
    let written = area.text
    area.text = ""
    guard !written.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
    let found = onAdd(written)
    problem.setText(found ?? "")
    problem.isHidden = found == nil
    area.hasErrorBorder = found != nil
  }
}

public final class SideBySide: LiveView {
  private static let minWidth: CGFloat = 620

  private let fixedChild: NSView
  private let fixedWidth: CGFloat
  private let child: NSView
  private let isFixedFirst: Bool
  private let spacing: CGFloat
  private var isWide: Bool?

  public init(fixedChild: NSView, fixedWidth: CGFloat, child: NSView, isFixedFirst: Bool = true, spacing: CGFloat = 20) {
    self.fixedChild = fixedChild
    self.fixedWidth = fixedWidth
    self.child = child
    self.isFixedFirst = isFixedFirst
    self.spacing = spacing
    super.init(frame: .zero)
    fixedChild.translatesAutoresizingMaskIntoConstraints = false
    child.translatesAutoresizingMaskIntoConstraints = false
    arrange(wide: false)
  }

  public required init?(coder: NSCoder) { nil }

  public override func layout() {
    super.layout()
    let wide = bounds.width >= SideBySide.minWidth
    if wide != isWide { arrange(wide: wide) }
  }

  private func arrange(wide: Bool) {
    isWide = wide
    removeAllSubviews()
    let fixed = FlippedView()
    fixed.translatesAutoresizingMaskIntoConstraints = false
    fixed.addSubview(fixedChild)
    NSLayoutConstraint.activate([
      fixedChild.topAnchor.constraint(equalTo: fixed.topAnchor), fixedChild.leadingAnchor.constraint(equalTo: fixed.leadingAnchor),
      fixedChild.widthAnchor.constraint(equalToConstant: fixedWidth),
      fixedChild.bottomAnchor.constraint(lessThanOrEqualTo: fixed.bottomAnchor),
      fixedChild.trailingAnchor.constraint(lessThanOrEqualTo: fixed.trailingAnchor),
    ])
    if wide { fixed.widthAnchor.constraint(equalToConstant: fixedWidth).isActive = true }
    let views = isFixedFirst ? [fixed, child] : [child, fixed]
    if wide {
      _ = pin(row(views, spacing: spacing, alignment: .top))
    } else {
      _ = pin(stretchedColumn(views, spacing: spacing))
    }
  }
}

public final class TwoColumns: LiveView {
  private let left: NSView
  private let right: NSView
  private let minWidth: CGFloat
  private let leftShare: CGFloat
  private var isWide: Bool?

  public init(left: NSView, right: NSView, minWidth: CGFloat = 620, leftFlex: Int = 1, rightFlex: Int = 1) {
    self.left = left
    self.right = right
    self.minWidth = minWidth
    leftShare = CGFloat(leftFlex) / CGFloat(leftFlex + rightFlex)
    super.init(frame: .zero)
    left.translatesAutoresizingMaskIntoConstraints = false
    right.translatesAutoresizingMaskIntoConstraints = false
    arrange(wide: false)
  }

  public required init?(coder: NSCoder) { nil }

  public override func layout() {
    super.layout()
    let wide = bounds.width >= minWidth
    if wide != isWide { arrange(wide: wide) }
  }

  private func arrange(wide: Bool) {
    isWide = wide
    removeAllSubviews()
    guard wide else {
      _ = pin(stretchedColumn([left, right], spacing: Spacing.large))
      return
    }
    addSubview(left)
    addSubview(right)
    NSLayoutConstraint.activate([
      left.topAnchor.constraint(equalTo: topAnchor), left.leadingAnchor.constraint(equalTo: leadingAnchor),
      left.widthAnchor.constraint(equalTo: widthAnchor, multiplier: leftShare, constant: -Spacing.large * leftShare),
      right.topAnchor.constraint(equalTo: topAnchor), right.trailingAnchor.constraint(equalTo: trailingAnchor),
      right.leadingAnchor.constraint(equalTo: left.trailingAnchor, constant: Spacing.large),
      left.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor), right.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor),
      bottomAnchor.constraint(equalTo: left.bottomAnchor).withPriority(.defaultLow),
      bottomAnchor.constraint(equalTo: right.bottomAnchor).withPriority(.defaultLow),
    ])
  }
}

extension NSLayoutConstraint {
  public func withPriority(_ value: NSLayoutConstraint.Priority) -> NSLayoutConstraint {
    priority = value
    return self
  }
}
