import Core
import Foundation

private let tag = TextPattern("<[^>]*>")
private let spaces = TextPattern(#"\s+"#)

public struct BookText {
  public let order: [Int]
  public let chapters: [Int: [ChapterBlock]]
}

public typealias BibleText = [String: BookText]

public func bibleTextFrom(_ bytes: Data) throws -> BibleText {
  guard let json = JSON.parse(bytes), json.object != nil else { throw FormatError("Unknown Bible format") }
  let books = maps(json["books"])
  if books.isEmpty { throw FormatError("Unknown Bible format") }
  var text: BibleText = [:]
  for book in books {
    guard let id = (book["id"] ?? book["usfm"])?.string else { continue }
    var order: [Int] = []
    var chapters: [Int: [ChapterBlock]] = [:]
    for chapter in maps(book["chapters"]) {
      guard let number = chapterNumber(chapter) else { continue }
      if chapters[number] == nil { order.append(number) }
      chapters[number] =
        chapter["items"] != nil ? blocksFromItems(maps(chapter["items"])) : blocksFromVerses(maps(chapter["verses"]))
    }
    text[id] = BookText(order: order, chapters: chapters)
  }
  return text
}

private func chapterNumber(_ chapter: JSON) -> Int? {
  if let number = chapter["number"]?.int { return number }
  if let usfm = chapter["usfm"]?.string { return Int(usfm.components(separatedBy: ".").last ?? "") }
  return nil
}

private func blocksFromVerses(_ verses: [JSON]) -> [ChapterBlock] {
  verses.compactMap { verse in
    guard let number = verse["number"]?.int, let text = verse["text"]?.string else { return nil }
    return ChapterBlock(verses: [VerseText(verse: number, label: "\(number)", text: text.trimmed())])
  }
}

private func blocksFromItems(_ items: [JSON]) -> [ChapterBlock] {
  var blocks: [ChapterBlock] = []
  for item in items {
    let text = plainText(item["lines"]?.strings ?? [])
    if text.isEmpty { continue }
    let numbers = item["verse_numbers"]?.array?.compactMap { $0.int } ?? []
    guard item["type"] == .string("verse"), let first = numbers.first, let last = numbers.last else {
      blocks.append(ChapterBlock(heading: text))
      continue
    }
    let verse = VerseText(verse: first, label: numbers.count == 1 ? "\(first)" : "\(first)-\(last)", text: text)
    let startsParagraph = item["np"] == .bool(true)
    if let previous = blocks.last, !startsParagraph, !previous.verses.isEmpty {
      blocks[blocks.count - 1] = ChapterBlock(heading: previous.heading, verses: previous.verses + [verse])
    } else {
      blocks.append(ChapterBlock(verses: [verse]))
    }
  }
  return blocks
}

private func plainText(_ lines: [String]) -> String {
  spaces.replacingAll(in: tag.replacingAll(in: lines.joined(separator: " "), with: ""), with: " ").trimmed()
}

private func maps(_ value: JSON?) -> [JSON] {
  value?.array?.filter { $0.object != nil } ?? []
}
