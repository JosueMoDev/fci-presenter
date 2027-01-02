import Foundation

public struct Markable {
  public let id: AnyHashable
  public var onOpen: (() -> Void)?
  public var onProject: (() -> Void)?
  public var onProjectTo: (() -> Void)?
  public var onAdd: (() -> Void)?
  public var onRemove: (() -> Void)?
  public var onMove: ((Int) -> Void)?

  public init(
    id: AnyHashable, onOpen: (() -> Void)? = nil, onProject: (() -> Void)? = nil, onProjectTo: (() -> Void)? = nil,
    onAdd: (() -> Void)? = nil, onRemove: (() -> Void)? = nil, onMove: ((Int) -> Void)? = nil
  ) {
    self.id = id
    self.onOpen = onOpen
    self.onProject = onProject
    self.onProjectTo = onProjectTo
    self.onAdd = onAdd
    self.onRemove = onRemove
    self.onMove = onMove
  }
}
