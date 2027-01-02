import Core
import XCTest

private let start = Date(timeIntervalSince1970: 1_798_966_800)

private func after(_ milliseconds: Double) -> Date { start.addingTimeInterval(milliseconds / 1000) }

private let timer = ServiceClock().start(start, minutes: 5)
private let stopwatch = ServiceClock(kind: .stopwatch).start(start, minutes: 5)

final class ExactTimerTests: XCTestCase {
  func test039CA01DuraExactamenteLoElegido() {
    for seconds in [1, 330, 86399] {
      let clock = ServiceClock().start(start, seconds: seconds)
      XCTAssertEqual(clock.secondsAt(start), seconds)
      XCTAssertFalse(clock.isFinishedAt(start.addingTimeInterval(TimeInterval(seconds - 1))))
      XCTAssertTrue(clock.isFinishedAt(start.addingTimeInterval(TimeInterval(seconds))))
    }
    XCTAssertEqual(ServiceClock.textOf(86399), "23:59:59")
  }

  func test039CA05SeGuardanElTiempoExactoYLaCampana() {
    let settings = AppSettings(exactTimer: 5430, isAlarmOn: false)

    XCTAssertEqual(AppSettings(json: settings.toJson()), settings)
    XCTAssertEqual(settings.timerSeconds, 5430)
  }

  func test039CA05LoGuardadoAntesSeConserva() {
    let settings = AppSettings(json: ["timerMinutes": 12])

    XCTAssertEqual(settings.timerSeconds, 720)
    XCTAssertTrue(settings.isAlarmOn)
  }

  func test039UnTiempoGuardadoQueNoEsValidoSeIgnora() {
    for wrong: JSON in [0, 86400, "x"] { XCTAssertEqual(AppSettings(json: ["exactTimer": wrong]).timerSeconds, 300) }
  }
}

final class ServiceClockTests: XCTestCase {
  func test038CA01ElTemporizadorBajaYElCronometroSube() {
    XCTAssertEqual(timer.secondsAt(start), 300)
    XCTAssertEqual(timer.secondsAt(after(999)), 300)
    XCTAssertEqual(timer.secondsAt(after(1000)), 299)
    XCTAssertEqual(timer.secondsAt(after(299_999)), 1)
    XCTAssertEqual(stopwatch.secondsAt(after(999)), 0)
    XCTAssertEqual(stopwatch.secondsAt(after(1000)), 1)
    XCTAssertEqual(stopwatch.secondsAt(after(3_600_000)), 3600)
  }

  func test038CA01SabeCuantoFaltaParaElProximoSegundo() {
    XCTAssertEqual(timer.untilNextSecond(start), 1, accuracy: 0.000_001)
    XCTAssertEqual(timer.untilNextSecond(after(1700)), 0.3, accuracy: 0.000_001)
  }

  func test038CA05PausarYSeguirContinuanDesdeElMismoSegundo() {
    let paused = timer.pause(after(10400))

    XCTAssertFalse(paused.isRunning)
    XCTAssertEqual(paused.secondsAt(after(900_000)), 290)
    let resumed = paused.resume(after(900_000))
    XCTAssertEqual(resumed.secondsAt(after(900_000)), 290)
    XCTAssertEqual(resumed.secondsAt(after(900_600)), 289)
  }

  func test038CA09SeQuedaEnCero() {
    XCTAssertFalse(timer.isFinishedAt(after(299_999)))
    XCTAssertTrue(timer.isFinishedAt(after(300_000)))
    XCTAssertEqual(timer.secondsAt(after(500_000)), 0)
    XCTAssertFalse(stopwatch.isFinishedAt(after(9_000_000)))
  }

  func test038CA01UnRelojQueSeAtrasaNoDaNumerosNegativos() {
    XCTAssertEqual(timer.secondsAt(after(-60000)), 300)
    XCTAssertEqual(stopwatch.secondsAt(after(-60000)), 0)
  }

  func test038CA08TerminarConservaElSelector() {
    XCTAssertEqual(stopwatch.stop(), ServiceClock(kind: .stopwatch))
  }

  func test038ElTextoLlevaHorasSoloDesdeUnaHora() {
    XCTAssertEqual(ServiceClock.textOf(0), "00:00")
    XCTAssertEqual(ServiceClock.textOf(503), "08:23")
    XCTAssertEqual(ServiceClock.textOf(3600), "1:00:00")
  }

  func test038CA15ViajaALasSalidas() throws {
    let content = ServiceClock.contentOf(.timer, 503)
    XCTAssertEqual(content.fragments.count, 1)
    let state = ProjectionState(liveContent: content, liveFragment: content.fragments.first)

    XCTAssertEqual(try ProjectionState(json: state.toJson()), state)
  }

  func test038CA02LosMinutosElegidosSeGuardan() {
    XCTAssertEqual(AppSettings().timerMinutes, 5)
    let settings = AppSettings(timerMinutes: 12)
    XCTAssertEqual(AppSettings(json: settings.toJson()), settings)
    for wrong: JSON in [0, 61, "x", nil] { XCTAssertEqual(AppSettings(json: ["timerMinutes": wrong]).timerMinutes, 5) }
  }
}
