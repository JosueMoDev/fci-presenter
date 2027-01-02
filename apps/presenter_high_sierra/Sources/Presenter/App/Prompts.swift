import Core
import Foundation

public struct ProjectionTarget: Equatable {
  public let outputId: String?

  public init(outputId: String?) {
    self.outputId = outputId
  }
}

public enum CloseChoice {
  case cancel, close, finishAndClose
}

public protocol Prompts: AnyObject {
  func notify(_ text: String)
  func askWhereToProject(title: String) -> Deferred<ProjectionTarget?>
  func askWhereToTurnOn(title: String) -> Deferred<ProjectionTarget?>
  func askConfirmation(icon: AppIcon, title: String, message: String, confirmLabel: String) -> Deferred<Bool>
  func askToFinish(hasOutputs: Bool) -> Deferred<CloseChoice>
  func showPoints(at pointId: String?)
  func showBookPicker()
  func showPassagePicker(confirmLabel: String) -> Deferred<ProjectableContent?>
}
