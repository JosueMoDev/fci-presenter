import Core
import Foundation
import Presenter

let hall = Output(id: "hall", name: "Salón", width: 1920, height: 1080)

struct BrokenOutput: Error {}

let monitor = Output(id: "monitor", name: "PA278QV", width: 2560, height: 1440)
let tablet = Output(id: "tablet", name: "Sidecar Display", width: 2138, height: 1332)

final class FakeDisplayGateway: DisplayGateway {
  lazy var outputs = Feed<[Output]> { [weak self] feed in
    DispatchQueue.main.async { feed.send(self?.connected ?? []) }
  }
  var calls: [String] = []
  var succeeds = true
  private var connected: [Output]

  init(_ connected: [Output] = [hall]) {
    self.connected = connected
  }

  func connect(_ outputs: [Output]) {
    connected = outputs
    self.outputs.send(outputs)
  }

  var stuck: [String: Deferred<Bool>] = [:]
  var broken: Set<String> = []

  func open(_ outputId: String) -> Deferred<Bool> {
    if let answer = blocked(outputId) { return answer }
    calls.append("open \(outputId)")
    return .value(succeeds)
  }

  func close(_ outputId: String) -> Deferred<Bool> {
    if let answer = blocked(outputId) { return answer }
    calls.append("close \(outputId)")
    return .value(succeeds)
  }

  func stick(_ outputId: String) -> (Bool) -> Void {
    var answer: ((Bool) -> Void)?
    let pending = Deferred<Bool> { finish in answer = { finish(.success($0)) } }
    stuck[outputId] = pending
    return { answer?($0) }
  }

  private func blocked(_ outputId: String) -> Deferred<Bool>? {
    if broken.contains(outputId) { return .failure(BrokenOutput()) }
    return stuck[outputId]
  }
}

final class FakeLocations: LocationAccess {
  var next: AssetLocation?

  func choose() -> Deferred<AssetLocation?> { .value(next) }

  func open(_ location: AssetLocation?) -> Deferred<AssetLocation?> {
    .value(location ?? AssetLocation(path: "/Users/iglesia/dev"))
  }

  func reveal(_ path: String) -> Deferred<Bool> { .value(true) }
}

final class FakeAlarm: Alarm {
  var rings = 0
  var silences = 0

  func ring() { rings += 1 }

  func silence() { silences += 1 }
}
