import AppKit
import Core

public protocol ServiceStepView: AnyObject {
  var searchTarget: NSView? { get }
}

public final class WelcomeStepView: LiveView, ServiceStepView {
  private static let sampleWidth: CGFloat = 340
  private static let messageLines = 4

  private let context: AppContext
  private let marks: MarkGroupView
  private let field: ServiceTextField
  private let sampleHolder = FlippedView()
  private let buttonHolder = FlippedView()
  private var written: String?
  private var shownText: String?

  public init(context: AppContext) {
    self.context = context
    marks = MarkGroupView(marks: context.marks)
    var write: ((String) -> Void)?
    field = ServiceTextField(
      label: "Mensaje", text: context.servicePlan.state.plan.welcome, lines: WelcomeStepView.messageLines,
      identifier: "welcome-text"
    ) { write?($0) }
    super.init(frame: .zero)
    write = { [weak self] text in self?.write(text) }
    sampleHolder.translatesAutoresizingMaskIntoConstraints = false
    buttonHolder.translatesAutoresizingMaskIntoConstraints = false
    let side = column([field, buttonHolder], spacing: 12)
    field.widthAnchor.constraint(equalTo: side.widthAnchor).isActive = true
    _ = marks.pin(SideBySide(fixedChild: sampleHolder, fixedWidth: WelcomeStepView.sampleWidth, child: side))
    _ = pin(marks)
    watch(context.servicePlan.store) { [weak self] state in
      guard let self = self else { return }
      if self.written == nil { self.field.text = state.plan.welcome }
      self.show()
    }
  }

  public required init?(coder: NSCoder) { nil }

  public var searchTarget: NSView? { field.focusTarget }

  private var text: String { written ?? context.servicePlan.state.plan.welcome }

  private func write(_ next: String) {
    written = next
    show()
    context.servicePlan.writeWelcome(next)
  }

  private func show() {
    let current = text
    let content = welcomeContent(current)
    let isEmpty = current.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    let context = self.context
    marks.group.show(
      isEmpty
        ? []
        : [
          Markable(
            id: content.origin, onProject: { [weak context] in _ = context?.playOrStop(content) },
            onProjectTo: { [weak context] in _ = context?.chooseAndProject(content) })
        ])
    guard current != shownText else { return }
    shownText = current
    sampleHolder.removeAllSubviews()
    let sample = ProjectionSample(context: context, content: content)
    sample.setAccessibilityIdentifier("welcome-sample")
    _ = sampleHolder.pin(MarkFrame(marks: context.marks, id: content.origin, child: sample))
    buttonHolder.removeAllSubviews()
    _ = buttonHolder.pin(ProjectButton(context: context, identifier: "project-welcome", content: isEmpty ? nil : content))
  }
}
