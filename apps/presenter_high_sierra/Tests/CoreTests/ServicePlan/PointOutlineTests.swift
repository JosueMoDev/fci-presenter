import Core
import XCTest

private func line(_ id: String, _ text: String, isSubpoint: Bool = false) -> OutlineLine {
  OutlineLine(id: id, text: StyledText(text), isSubpoint: isSubpoint)
}

private let outline = PointOutline([
  line("a", "Uno"), line("a1", "uno a", isSubpoint: true), line("a2", "uno b", isSubpoint: true), line("b", "Dos"), line("c", "Tres"),
  line("c1", "tres a", isSubpoint: true),
])

private func shape(_ outline: PointOutline) -> [String] { outline.lines.map { "\($0.isSubpoint ? "- " : "")\($0.text.text)" } }

private func pasted(_ written: String) -> [String] { pastedLinesIn(written).map { "\($0.isSubpoint ? "- " : "")\($0.text)" } }

final class PointOutlineTests: XCTestCase {
  func test053RF4APastedListLosesItsNumbersAndBullets() {
    XCTAssertEqual(
      pasted("1. Creer\r\n2) Esperar\n\n  3.Actuar\n4 - Amar\nPunto 5: Servir\n6.\n"), ["Creer", "Esperar", "Actuar", "Amar", "Servir"])
    XCTAssertEqual(pasted("- Dar\n• Ir\n* Volver\na) Orar\n– Leer"), ["Dar", "Ir", "Volver", "Orar", "Leer"])
  }

  func test053RF4WhatHangsFromANumberedPointIsASubpoint() {
    XCTAssertEqual(
      pasted("1. Uno\n- a\n•\tb\na) c\n   d\n\te\no\tf\nSuelto\n2. Dos\nb. g"),
      ["Uno", "- a", "- b", "- c", "- d", "- e", "- f", "Suelto", "Dos", "- g"])
  }

  func test053RF4ANumberThatBelongsToTheTextStays() {
    let texts = ["3:16 es la clave", "1 Corintios 13", "2.5 kilos", "10 mandamientos", "2026: un año nuevo", "O todo o nada"]

    XCTAssertEqual(pasted(texts.joined(separator: "\n")), texts)
  }

  func test053RF4ItComesFromThePointsAndGoesBack() {
    let points = outline.points

    XCTAssertEqual(points.map { $0.text }, ["Uno", "Dos", "Tres"])
    XCTAssertEqual(points.first?.subpoints.map { $0.text }, ["uno a", "uno b"])
    XCTAssertEqual(PointOutline.of(points).points, points)
    XCTAssertEqual(PointOutline.of([]).lines.count, 1)
    XCTAssertTrue(PointOutline.of([]).points.isEmpty)
  }

  func test053RF4EmptyLinesAreNotSaved() {
    let gaps = PointOutline([
      line("a", " "), line("b", "suelto", isSubpoint: true), line("c", ""), line("d", "abajo", isSubpoint: true),
      line("e", "", isSubpoint: true),
    ])

    XCTAssertEqual(gaps.points.map { $0.text }, ["suelto"])
    XCTAssertEqual(gaps.points.first?.subpoints.map { $0.text }, ["abajo"])
  }

  func test053RF4APointMovesWithItsSubpoints() {
    XCTAssertEqual(shape(outline.moved("a", 1)), ["Dos", "Uno", "- uno a", "- uno b", "Tres", "- tres a"])
    XCTAssertEqual(outline.moved("a", 1).moved("a", -1), outline)
    XCTAssertEqual(Array(shape(outline.moved("c", -1)).dropFirst(3)), ["Tres", "- tres a", "Dos"])
    XCTAssertEqual(outline.moved("a", -1), outline)
    XCTAssertEqual(outline.moved("c", 1), outline)
  }

  func test053RF4ASubpointMovesInsideItsPoint() {
    XCTAssertEqual(Array(shape(outline.moved("a1", 1)).prefix(3)), ["Uno", "- uno b", "- uno a"])
    XCTAssertEqual(outline.moved("a1", -1), outline)
    XCTAssertEqual(outline.moved("a2", 1), outline)
    XCTAssertEqual(outline.moved("c1", 1), outline)
  }

  func test053RF4TheFirstLineIsAlwaysAPoint() {
    XCTAssertEqual(outline.withLevel("a", isSubpoint: true), outline)
    let sub = outline.withLevel("b", isSubpoint: true)
    XCTAssertEqual(sub.points.count, 2)
    XCTAssertEqual(sub.withLevel("b", isSubpoint: false), outline)
    XCTAssertEqual((0..<6).map(outline.numberOf), [1, 1, 1, 2, 3, 3])
  }

  func test053RF4EnterMakesTheNextOne() {
    let (cut, place) = outline.split("b", 1)
    XCTAssertEqual(Array(shape(cut)[3..<5]), ["D", "os"])
    XCTAssertEqual(place, OutlinePlace(id: cut.lines[4].id, offset: 0))
    let (after, _) = outline.split("a", 3)
    XCTAssertEqual(Array(shape(after)[2..<5]), ["- uno b", "", "Dos"])
    let (sub, added) = outline.split("a2", 5)
    XCTAssertEqual(shape(sub)[3], "- ")
    let (point, _) = sub.split(added.id, 0)
    XCTAssertEqual(shape(point)[3], "")
  }

  func test053RF4ALineJoinsTheOneBefore() {
    let (joined, place) = outline.joinedWithPrevious("b")

    XCTAssertEqual(shape(joined)[2], "- uno bDos")
    XCTAssertEqual(place, OutlinePlace(id: "a2", offset: 5))
    XCTAssertEqual(outline.joinedWithPrevious("a").0, outline)
  }

  func test053RF4SeveralLinesArePastedWhereTheCursorIs() {
    let (list, place) = PointOutline([line("x", "")]).pasted("x", 0, 0, "1. A\n- b\n2. C")
    XCTAssertEqual(shape(list), ["A", "- b", "C"])
    XCTAssertEqual(place, OutlinePlace(id: list.lines.last?.id ?? "", offset: 1))
    let (inside, _) = outline.pasted("b", 2, 2, "X\nY")
    XCTAssertEqual(Array(shape(inside)[3..<7]), ["Do", "X", "Ys", "Tres"])
    XCTAssertEqual(outline.pasted("b", 0, 0, "\n\n").0, outline)
  }

  func test053RF5EachLineKnowsWhichPointItBelongsTo() {
    XCTAssertEqual(outline.pointAt("a2"), 0)
    XCTAssertEqual(outline.pointAt("c1"), 2)
    XCTAssertNil(outline.pointAt("nothing"))
    XCTAssertNil(PointOutline([line("x", "")]).pointAt("x"))
  }
}
