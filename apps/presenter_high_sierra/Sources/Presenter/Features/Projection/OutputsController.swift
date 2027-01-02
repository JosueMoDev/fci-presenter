import Foundation
import Core

public struct OutputsState: Equatable {
  public var connected: [Output] = []
  public var openIds: Set<String> = []
  public var busyIds: Set<String> = []
  public var hasFailed = false

  public init() {}

  public var projecting: [Output] { connected.filter { openIds.contains($0.id) } }
}

public func outputChanges(_ before: OutputsState, _ after: OutputsState) -> [String] {
  let isIn = { (outputs: [Output], output: Output) in outputs.contains { $0.id == output.id } }
  var changes: [String] = []
  for output in before.connected where !isIn(after.connected, output) { changes.append("\(output.name), desconectada") }
  for output in after.connected where !isIn(before.connected, output) { changes.append("\(output.name), conectada") }
  for output in after.connected where after.openIds.contains(output.id) != before.openIds.contains(output.id) {
    changes.append(after.openIds.contains(output.id) ? "\(output.name), proyectando" : "\(output.name), sin proyectar")
  }
  return changes
}

public final class OutputsController {
  public let store = Store(OutputsState())
  private let gateway: DisplayGateway
  private var subscription: Subscription?

  public init(gateway: DisplayGateway) {
    self.gateway = gateway
    subscription = gateway.outputs.listen { [weak self] connected in
      self?.store.update { $0.connected = connected }
    }
  }

  public var state: OutputsState { store.value }

  public func toggle(_ output: Output) {
    let id = output.id
    guard !state.busyIds.contains(id) else { return }
    store.update {
      $0.busyIds.insert(id)
      $0.hasFailed = false
    }
    let isOpen = state.openIds.contains(id)
    let change = isOpen ? gateway.close(id) : gateway.open(id)
    change.recover { _ in false }.onValue { [weak self] hasSucceeded in
      self?.store.update { state in
        if !isOpen && hasSucceeded { state.openIds.insert(id) } else { state.openIds.remove(id) }
        state.busyIds.remove(id)
        state.hasFailed = state.hasFailed || !hasSucceeded
      }
    }
  }
}
