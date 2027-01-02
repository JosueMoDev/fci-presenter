import Core
import Foundation

public final class LineNumberController {
  private static let expiration: TimeInterval = 3

  public let store = Store<Int?>(nil)
  private let workspace: WorkspaceController
  private let timer = Later()
  private var subscription: Subscription?
  public var onProject: ((ProjectableContent, Fragment) -> Void)?

  public init(workspace: WorkspaceController) {
    self.workspace = workspace
    var opened = workspace.state.content
    subscription = workspace.store.observeChanges { [weak self] state in
      guard state.content != opened else { return }
      opened = state.content
      self?.discard()
    }
  }

  public var state: Int? { store.value }

  public func addDigit(_ digit: Int) {
    guard let content = workspace.state.content else { return }
    let number = (state ?? 0) * 10 + digit
    let lastNumber = numberOf(content, content.fragments.count - 1)
    guard number >= 1, number <= lastNumber else { return }
    if number * 10 <= lastNumber { wait(number) } else { project(content, number) }
  }

  public func confirm() {
    guard let content = workspace.state.content, let number = state else { return }
    project(content, number)
  }

  public func discard() {
    timer.cancel()
    if state != nil { store.set(nil) }
  }

  private func wait(_ number: Int) {
    timer.cancel()
    store.set(number)
    timer.run(after: LineNumberController.expiration) { [weak self] in self?.discard() }
  }

  private func project(_ content: ProjectableContent, _ number: Int) {
    discard()
    let indices = content.fragments.indices.filter { numberOf(content, $0) <= number }
    guard let index = indices.last else { return }
    onProject?(content, content.fragments[index])
  }

  private func numberOf(_ content: ProjectableContent, _ index: Int) -> Int {
    guard index >= 0 else { return 0 }
    return BibleChapter.verseOf(content.fragments[index]) ?? index + 1
  }
}
