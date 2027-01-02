import Core
import XCTest

private let anthem: JSON = [
  "id": "a1", "title": " Cuán grande ", "lyrics": "Señor mi Dios\r\nal contemplar\n\nMi corazón", "artists": ["José", "jose", " "],
  "genres": ["Himno"], "topics": ["Adoración"],
]

private func songFile(_ songs: [JSON], version: JSON = 1) -> Data {
  JSON.object(["format": "fci-songs", "version": version, "songs": .array(songs)]).data
}

private func indexed(_ id: String, _ title: String, _ lyrics: String, _ artist: String = "") -> Song {
  Song(id: id, title: title, lyrics: lyrics, artists: artist.isEmpty ? [] : [artist])
}

private func many(_ count: Int) -> [Song] {
  let syllables = ["ma", "ri", "so", "len", "ta", "vo", "que", "dir"]
  var random = SeededGenerator(seed: 4)
  func word() -> String {
    (0..<(2 + Int.random(in: 0..<3, using: &random))).map { _ in syllables[Int.random(in: 0..<syllables.count, using: &random)] }.joined()
  }
  func words(_ count: Int) -> String { (0..<count).map { _ in word() }.joined(separator: " ") }
  return (0..<count).map { index in
    indexed("\(index)", words(3), (0..<8).map { _ in "\(words(5))\n\(words(5))" }.joined(separator: "\n\n"))
  }
}

private func ids(_ index: SongIndex, _ query: String) -> [String] { index.find(query).map { $0.song.id } }

private func millisecondsOf(_ index: SongIndex, _ query: String) -> Double {
  let started = Date()
  _ = index.find(query)
  return Date().timeIntervalSince(started) * 1000
}

final class SaveSongTests: XCTestCase {
  func testSavesACleanSongWithItsOwnIdentifier() throws {
    let repository = FakeSongRepository()
    let save = SaveSong(repository)

    let songs = try (0..<2).map { _ in try awaited(save(title: " Título ", lyrics: "Uno\n\nDos\n", artists: ["Ana", " ana ", ""])).get() }

    XCTAssertEqual(songs[0].title, "Título")
    XCTAssertEqual(songs[0].artists, ["Ana"])
    XCTAssertTrue(TextPattern("^[0-9a-f]{8}(-[0-9a-f]{4}){3}-").hasMatch(songs[0].id))
    XCTAssertNotEqual(songs[0].id, songs[1].id)
    XCTAssertEqual(repository.saved.filter { $0 == songs[0] }.count, 1)
  }

  func testKeepsTheIdentifierOfAnEditedSong() throws {
    XCTAssertEqual(try awaited(SaveSong(FakeSongRepository())(title: "A", lyrics: "B", id: "song")).get().id, "song")
  }

  func testRejectsASongWithoutTitleOrLyrics() throws {
    let repository = FakeSongRepository()
    let save = SaveSong(repository)
    for (title, lyrics, reason) in [(" ", "Letra", SaveFailure.missingTitle), ("Título", "\n \n", .missingText)] {
      XCTAssertEqual(try awaited(save(title: title, lyrics: lyrics)), .failure(reason))
    }
    XCTAssertTrue(repository.saved.isEmpty)
  }

  func testReportsWhenTheSongCouldNotBeStored() throws {
    let repository = FakeSongRepository()
    repository.failsSaving = true

    XCTAssertEqual(try awaited(SaveSong(repository)(title: "A", lyrics: "B")), .failure(.storage))
  }

  func testBecomesProjectableWithOneFragmentPerLine() {
    let content = Song(id: "song", title: "A", lyrics: "Uno\nDos\n\nTres").toProjectable()

    XCTAssertEqual(content.origin, ContentOrigin(module: "songs", id: "song"))
    XCTAssertEqual(content.fragments, [Fragment(id: "line-1", text: "Uno\nDos"), Fragment(id: "line-2", text: "Tres")])
  }
}

final class SongImportTests: XCTestCase {
  func test044CA01ItReadsEverythingWithAccentsAndLines() throws {
    let file = SongFile.tryRead(Data([0xEF, 0xBB, 0xBF]) + songFile([anthem]))

    let song = try XCTUnwrap(file?.songs.first)
    XCTAssertEqual(file?.songs.count, 1)
    XCTAssertEqual(song.title, "Cuán grande")
    XCTAssertEqual(song.artists, ["José"])
    XCTAssertEqual(song.genres, ["Himno"])
    XCTAssertEqual(song.topics, ["Adoración"])
    XCTAssertEqual(song.toProjectable().fragments.map { $0.text }, ["Señor mi Dios\nal contemplar", "Mi corazón"])
  }

  func test044CA06ABadSongDoesNotStopTheOthers() {
    let file = SongFile.tryRead(
      songFile([
        anthem.removing("id"), anthem.setting("title", " "), anthem.setting("lyrics", "\n \n"), anthem.setting("artists", "José"), 7,
        anthem,
      ]))

    XCTAssertEqual(file?.songs.count, 1)
    XCTAssertEqual(
      file?.unreadable.map { "\($0.name) · \($0.problem)" },
      [
        "Cuán grande · missingId", "Canción 2 · missingTitle", "Cuán grande · missingLyrics", "Cuán grande · invalid",
        "Canción 5 · invalid",
      ])
  }

  func test044CA07AnyOtherFileIsRejected() {
    let files = [
      Data(), Data([0xFF, 0xD8, 0xFF]), Data("Señor mi Dios".utf8), Data("[]".utf8), Data("{\"songs\": []}".utf8),
      songFile([anthem], version: 2),
    ]
    for bytes in files { XCTAssertNil(SongImport.tryRead(bytes, library: [])) }
  }

  func test044CA03CA04WhatIsKnownIsNotRepeatedNorReplaced() {
    let changed = Song(id: "a1", title: "Otro título", lyrics: "Otra letra")
    let typed = Song(id: "x", title: "Cuan Grande", lyrics: "senor mi dios")

    let songs = SongImport.tryRead(
      songFile([
        anthem, anthem.setting("id", "b1").setting("lyrics", "Señor, mi Dios"),
        anthem.setting("id", "c1").setting("lyrics", "Una letra distinta"),
        anthem.setting("id", "d1").setting("lyrics", "una letra distinta."),
        anthem.setting("id", "c1").setting("title", "Repite identificador"),
      ]), library: [changed, typed])

    XCTAssertEqual(songs?.newSongs.map { $0.id }, ["c1"])
    XCTAssertEqual(songs?.knownCount, 4)
  }
}

final class SongIndexTests: XCTestCase {
  func test052CA01ThePhraseGoesBeforeTheLooseWords() {
    let index = SongIndex.of([
      indexed("loose", "Aaa", "Santo\n\nDigno es él\n\nSeñor"), indexed("line", "Bbb", "El Señor es digno y santo"),
      indexed("artist", "Ccc", "Otra letra", "Santo Señor"), indexed("phrase", "Ddd", "Uno\n\nEs santo, Señor"),
      indexed("title", "Mi santo Señor", "Otra letra"), indexed("starts", "Santo Señor mío", "Otra letra"),
      indexed("exact", "Santo Señor", "Otra letra"),
    ])

    XCTAssertEqual(ids(index, "santo señor"), ["exact", "starts", "title", "artist", "phrase", "line", "loose"])
  }

  func test052CA01EveryFragmentOfTheLyricsFindsItsSong() {
    let songs = many(300)
    let index = SongIndex.of(songs)
    for song in songs {
      let words = searchWords(song.lyrics)
      for start in [0, 7, words.count - 4] {
        let phrase = words[start..<(start + 4)].joined(separator: " ")
        let found = index.find(phrase)
        guard let place = found.firstIndex(where: { $0.song.id == song.id }) else {
          XCTFail(phrase)
          continue
        }
        for before in found.prefix(place) {
          XCTAssertTrue(searchWords("\(before.song.title) \(before.song.lyrics)").joined(separator: " ").contains(phrase), phrase)
        }
      }
    }
  }

  func test052CA03TheLineFoundAlsoAcrossTwoLines() {
    let index = SongIndex.of([indexed("one", "Aaa", "Santo\n\nMi corazón\nentrego\n\na ti Señor")])
    let lineOf = { (query: String) -> Int? in
      let found = index.find(query)
      XCTAssertEqual(found.count, 1, query)
      return found.first?.lineIndex
    }

    XCTAssertEqual(lineOf("corazon entrego"), 1)
    XCTAssertEqual(lineOf("entrego a ti"), 1)
    XCTAssertEqual(lineOf("señor ti"), 2)
    XCTAssertNil(lineOf("aaa"))
  }

  func test052CA02OneWrongLetterStillFindsItAndSaysSo() {
    let index = SongIndex.of([indexed("holy", "Santo es el Señor", "Digno de adoración"), indexed("other", "Canto nuevo", "Otra letra")])
    for query in ["snto es el señor", "sannto es el señor", "sento es el señor", "satno es el señor", "digno de adoracon"] {
      let found = index.find(query)
      XCTAssertEqual(found.first?.song.id, "holy", query)
      XCTAssertEqual(found.first?.isSimilar, true, query)
    }
    let exact = index.find("santo")
    XCTAssertEqual(exact.count, 1)
    XCTAssertEqual(exact.first?.isSimilar, false)
    XCTAssertTrue(index.find("sxxto").isEmpty)
    XCTAssertTrue(index.find("zl").isEmpty)
  }

  func test052CA04SearchingTwoThousandSongsIsQuick() {
    let index = SongIndex.of(many(2000))
    _ = index.find("maso")
    for query in ["m", "maso", "maso riso", "mxso rita"] {
      let fastest = (0..<5).map { _ in millisecondsOf(index, query) }.min() ?? .infinity
      XCTAssertLessThan(fastest, 50, "\(query): \(Int(fastest)) ms")
    }
  }

  func test052CA07ItFollowsTheChangesAndKeepsTheRest() {
    let before = SongIndex.of(many(50))
    let songs = Array(many(50).dropFirst()) + [indexed("new", "Nueva", "Letra nueva")]

    let after = before.updated(songs)

    XCTAssertEqual(ids(after, "nueva"), ["new"])
    XCTAssertEqual(after.find("").count, 50)
    XCTAssertFalse(ids(after, "").contains("0"))
  }
}
