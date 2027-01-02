import Core

struct ScreenDetails {
  let id: String
  let number: UInt32
  let registryName: String?
  let width: Int
  let height: Int
  let isBuiltIn: Bool
  let hasOperator: Bool
  let vendor: Int
  let isWired: Bool

  var output: Output? {
    if isBuiltIn { return nil }
    let name = registryName ?? "Pantalla \(number)"
    let isTablet = name.contains(literal: "Sidecar")
    return Output(
      id: id, name: name, width: width, height: height, hasOperator: hasOperator, brand: brandOf(vendor),
      connection: connection(name), device: isTablet ? .tablet : .monitor)
  }

  private func connection(_ name: String) -> OutputConnection? {
    if name.contains(literal: "Sidecar") { return .sidecar }
    if isWired { return .cable }
    if name.contains(literal: "AirPlay") { return .airPlay }
    return nil
  }
}
