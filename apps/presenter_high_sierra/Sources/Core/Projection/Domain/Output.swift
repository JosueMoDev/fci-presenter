public struct Output: Hashable {
  public let id: String
  public let name: String
  public let width: Int
  public let height: Int
  public let hasOperator: Bool
  public let brand: String?
  public let connection: OutputConnection?
  public let device: OutputDevice

  public init(
    id: String,
    name: String,
    width: Int,
    height: Int,
    hasOperator: Bool = false,
    brand: String? = nil,
    connection: OutputConnection? = nil,
    device: OutputDevice = .monitor
  ) {
    self.id = id
    self.name = name
    self.width = width
    self.height = height
    self.hasOperator = hasOperator
    self.brand = brand
    self.connection = connection
    self.device = device
  }
}
