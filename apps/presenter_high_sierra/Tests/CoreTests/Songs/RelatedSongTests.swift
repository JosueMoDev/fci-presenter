import Core
import XCTest

private func song(_ title: String, lyrics: String = "", artists: [String] = [], genres: [String] = [], topics: [String] = []) -> Song {
  Song(id: title, title: title, lyrics: lyrics, artists: artists, genres: genres, topics: topics)
}

private func related(to open: Song, _ others: [Song]) -> [RelatedSong] {
  let comparable = ComparableSong(open)
  return rankRelated(comparable, ([open] + others).compactMap { comparable.overlapWith(ComparableSong($0)) }, songCount: others.count + 1)
}

private func titles(_ related: [RelatedSong]) -> [String] { related.map { $0.song.title } }

final class RelatedSongTests: XCTestCase {
  func test035CA01CA04ItSaysWhatEachOneShares() {
    let open = song("Abierta", lyrics: "Grande es tu fidelidad\ncada día", artists: ["Marcos Witt"], genres: ["Adoración"], topics: ["Cruz"])

    let found = related(to: open, [
      song("Artista", artists: ["Marcos Witt", "Coro"]), song("Género", genres: ["Adoración"]), song("Tema", topics: ["Cruz"]),
      song("Letra", lyrics: "Señor, ¡grande es tu fidelidad!"), song("Nada", lyrics: "Fidelidad grande tu día", artists: ["Otro"]),
    ])

    let shared = Dictionary(uniqueKeysWithValues: found.map { ($0.song.title, "\($0.labels) \($0.phrase ?? "nil")") })
    XCTAssertEqual(
      shared,
      ["Artista": "[\"Marcos Witt\"] nil", "Género": "[\"Adoración\"] nil", "Letra": "[] Grande es tu fidelidad", "Tema": "[\"Cruz\"] nil"])
    XCTAssertEqual(titles(found), ["Artista", "Género", "Letra", "Tema"])
  }

  func test035CA02AccentsAndCapitalsDoNotMatter() {
    XCTAssertEqual(titles(related(to: song("Abierta", genres: ["Adoración"]), [song("Otra", genres: ["adoracion"])])), ["Otra"])
  }

  func test035CA03WhatFewSongsShareCountsMore() {
    let open = song("Abierta", genres: ["Alabanza"], topics: ["Pan"])

    let found = related(
      to: open,
      ["Ana", "Bea", "Coro", "Día", "Eco", "Fe"].map { song($0, genres: ["Alabanza"]) } + [
        song("Zeta", topics: ["Pan"]), song("Yugo", genres: ["Alabanza"], topics: ["Pan"]),
      ])

    XCTAssertEqual(titles(found), ["Yugo", "Zeta", "Ana", "Bea", "Coro"])
  }

  func test035CA07WithNothingInCommonThereIsNone() {
    XCTAssertTrue(related(to: song("Abierta"), [song("Otra")]).isEmpty)
  }

  func test035CA11FourWordsInARowCountAndLooseOnesDoNot() {
    let open = song("Abierta", lyrics: "Santo, santo\n\nes el Señor")

    XCTAssertTrue(related(to: open, [song("Tres", lyrics: "santo es el rey")]).isEmpty)
    XCTAssertTrue(related(to: open, [song("Sueltas", lyrics: "Señor el es santo")]).isEmpty)
    let found = related(to: open, [song("Cuatro", lyrics: "Tú, santo es el SENOR")])
    XCTAssertEqual(found.count, 1)
    XCTAssertEqual(found.first?.phrase, "santo es el Señor")
  }

  func test035ALongPhraseIsShortened() {
    let lyrics = "uno dos tres cuatro cinco seis siete ocho nueve diez"

    let found = related(to: song("Abierta", lyrics: lyrics), [song("Otra", lyrics: lyrics)])

    XCTAssertEqual(found.count, 1)
    XCTAssertEqual(found.first?.phrase, "uno dos tres cuatro cinco seis siete ocho…")
  }

  func test035CA10ComparingWith2000SongsIsQuick() {
    let songs = (0..<2000).map { number in
      ComparableSong(
        song(
          "Canto \(number)", lyrics: (0..<250).map { "palabra\((number * 7 + $0 * $0) % 900)" }.joined(separator: " "),
          genres: ["Alabanza"]))
    }
    let started = Date()

    let overlaps = songs.compactMap { songs[0].overlapWith($0) }
    let found = rankRelated(songs[0], overlaps, songCount: songs.count)

    let elapsed = Date().timeIntervalSince(started) * 1000
    XCTAssertEqual(found.count, 5)
    XCTAssertLessThan(elapsed, 1000, "\(Int(elapsed)) ms")
  }
}
