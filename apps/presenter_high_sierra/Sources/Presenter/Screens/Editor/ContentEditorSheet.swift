import AppKit
import Core

public func saveFailureMessage(_ failure: SaveFailure, missingText: String) -> String {
  switch failure {
  case .missingTitle: return "Escribe el título."
  case .missingText: return missingText
  case .storage: return "No se pudo guardar. Intenta de nuevo."
  }
}

public final class EditorField {
  public let view: NSView
  public let focusTarget: NSView
  public let text: () -> String

  public init(label: String, text: String, hint: String = "", identifier: String? = nil) {
    let field = AppTextField(placeholder: hint, text: text)
    if let identifier = identifier { field.setAccessibilityIdentifier(identifier) }
    field.setAccessibilityLabel(label)
    let box = FieldBox(field)
    view = stretchedColumn([AppLabel(label, font: AppFont.regular(13), color: { $0.mutedText }), box], spacing: 4)
    focusTarget = field
    self.text = { field.text }
  }
}

public final class LinePreviewView: LiveView {
  private let heading = AppLabel.overline("")
  private let stack = NSStackView()

  public override init(frame: NSRect) {
    super.init(frame: frame)
    stack.orientation = .vertical
    stack.alignment = .leading
    stack.spacing = Spacing.small
    stack.translatesAutoresizingMaskIntoConstraints = false
    let scroll = hiddenScroll(stack)
    _ = pin(stretchedColumn([heading, scroll], spacing: Spacing.small))
  }

  public required init?(coder: NSCoder) { nil }

  public func show(_ text: String) {
    let lines = projectableLines(text)
    heading.setText("Así se proyectará · \(lineCountLabel(lines.count))".uppercased())
    stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
    for (index, line) in lines.enumerated() {
      let box = BoxView { BoxLook(fill: $0.background, border: $0.border, radius: Spacing.controlRadius) }
      box.setAccessibilityIdentifier("preview-line-\(index + 1)")
      let number = AppLabel("\(index + 1)", font: AppFont.body, color: { $0.accent })
      let text = AppLabel(line, font: AppFont.body, lines: 0)
      text.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
      _ = box.pin(row([number, text], spacing: Spacing.medium, alignment: .top), Insets.all(Spacing.medium))
      stack.addArrangedSubview(box)
      box.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
    }
  }
}

public final class ContentEditorSheet: PaletteWindow {
  private static let size = NSSize(width: 960, height: 680)
  private let fieldTexts: [() -> String]
  private let textArea: TextArea
  private let onSave: () -> Deferred<String?>
  private let preview = LinePreviewView()
  private let message = AppLabel("", font: AppFont.body, color: { $0.accent }, lines: 0)
  private let buttons = FlippedView()
  private let firstFocus: NSView
  private var initialTexts: [String] = []
  private var error: String?
  private var isSaving = false
  private var isAskingToDiscard = false
  private var isClosed = false
  private var onClose: (() -> Void)?

  public init(
    heading: String, details: [EditorField], layout: [NSView]? = nil, textLabel: String, text: String,
    onSave: @escaping () -> Deferred<String?>
  ) {
    textArea = TextArea(placeholder: "Deja un espacio en blanco para separar cada línea", text: text, minLines: 3, maxLines: 3, expands: true)
    let area = textArea
    fieldTexts = details.map { $0.text } + [{ area.text }]
    self.onSave = onSave
    firstFocus = details.first?.focusTarget ?? textArea.textView
    super.init(
      contentRect: NSRect(origin: .zero, size: ContentEditorSheet.size), styleMask: [.titled], backing: .buffered, defer: true)
    setAccessibilityTitle(heading)
    textArea.textView.setAccessibilityIdentifier("editor-text")
    textArea.textView.setAccessibilityLabel(textLabel)
    textArea.onChange = { [weak self] written in self?.preview.show(written) }
    initialTexts = fieldTexts.map { $0() }
    let root = QuestionRoot()
    let textColumn = stretchedColumn([AppLabel(textLabel, font: AppFont.regular(13), color: { $0.mutedText }), textArea], spacing: 4)
    let form = stretchedColumn((layout ?? details.map { $0.view }) + [textColumn], spacing: Spacing.medium)
    let body = NSStackView(views: [form, preview])
    body.orientation = .horizontal
    body.alignment = .top
    body.spacing = Spacing.medium
    body.distribution = .fill
    body.translatesAutoresizingMaskIntoConstraints = false
    form.widthAnchor.constraint(equalTo: preview.widthAnchor, multiplier: 1.5).isActive = true
    form.heightAnchor.constraint(equalTo: body.heightAnchor).isActive = true
    preview.heightAnchor.constraint(equalTo: body.heightAnchor).isActive = true
    buttons.translatesAutoresizingMaskIntoConstraints = false
    message.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    let footer = row([message, spacer(), buttons], spacing: Spacing.small)
    let title = AppLabel(heading, font: AppFont.title)
    root.pin(stretchedColumn([title, body, footer], spacing: Spacing.medium), Insets.all(Spacing.medium))
    root.widthAnchor.constraint(equalToConstant: ContentEditorSheet.size.width).isActive = true
    root.heightAnchor.constraint(equalToConstant: ContentEditorSheet.size.height).isActive = true
    contentView = root
    preview.show(text)
    refreshFooter()
  }

  public func present(over parent: NSWindow?, onClose: (() -> Void)? = nil) {
    self.onClose = onClose
    usePalette((parent as? PaletteHost)?.palette ?? .dark)
    if let parent = parent {
      let fitting = NSSize(
        width: min(ContentEditorSheet.size.width, parent.frame.width - 80), height: min(ContentEditorSheet.size.height, parent.frame.height - 48))
      setContentSize(fitting)
      parent.beginSheet(self) { _ in }
    } else {
      center()
      makeKeyAndOrderFront(nil)
    }
    _ = makeFirstResponder(firstFocus)
  }

  public override func sendEvent(_ event: NSEvent) {
    if event.type == .keyDown, KeyboardState.hasOnlyCommand(event), event.charactersIgnoringModifiers?.lowercased() == "s" {
      if !event.isARepeat { saveOnce() }
      return
    }
    if event.type == .keyDown, event.keyCode == KeyCode.escape, KeyboardState.hasNoModifier(event) {
      if !event.isARepeat { escape() }
      return
    }
    super.sendEvent(event)
  }

  public override func cancelOperation(_ sender: Any?) { escape() }

  public var editedText: String { textArea.text }

  private var hasChanges: Bool { initialTexts.joined(separator: "\u{0}") != fieldTexts.map { $0() }.joined(separator: "\u{0}") }

  private func refreshFooter() {
    message.setText(isAskingToDiscard ? "Hay cambios sin guardar." : error ?? "")
    buttons.removeAllSubviews()
    let parts: [NSView]
    if isAskingToDiscard {
      parts = [
        AppButton("Descartar cambios", kind: .outlined) { [weak self] in self?.close() },
        AppButton("Seguir editando", kind: .filled) { [weak self] in
          self?.isAskingToDiscard = false
          self?.refreshFooter()
        },
      ]
    } else {
      let cancel = AppButton("Cancelar", kind: .outlined) { [weak self] in self?.cancel() }
      let save = AppButton("Guardar", kind: .filled) { [weak self] in self?.save() }
      cancel.isEnabled = !isSaving
      save.isEnabled = !isSaving
      parts = [cancel, save]
    }
    _ = buttons.pin(row(parts, spacing: Spacing.small))
  }

  private func saveOnce() { if !isSaving { save() } }

  private func escape() {
    if isSaving { return }
    if !isAskingToDiscard { return cancel() }
    isAskingToDiscard = false
    refreshFooter()
  }

  private func cancel() {
    if hasChanges {
      isAskingToDiscard = true
      refreshFooter()
      return
    }
    close()
  }

  private func save() {
    isSaving = true
    isAskingToDiscard = false
    error = nil
    refreshFooter()
    onSave().onValue { [weak self] failure in
      guard let self = self, !self.isClosed else { return }
      guard let failure = failure else { return self.close() }
      self.isSaving = false
      self.error = failure
      self.refreshFooter()
    }
  }

  public override func close() {
    guard !isClosed else { return }
    isClosed = true
    if let parent = sheetParent { parent.endSheet(self) } else { orderOut(nil) }
    onClose?()
    onClose = nil
  }
}
