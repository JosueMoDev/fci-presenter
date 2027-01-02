import AppKit
import Core

public struct ChapterMarks: Equatable {
  public var opening = 0
  public var selection: VerseSelection?
  public var liveFragmentId: String?
  public var liveRange: VerseId?
  public var passage: VerseId?
  public var focusedVerse: Int?
}

public final class ChapterTextView: NSTextView, PaletteObserver {
  private static let superscripts: [Character: String] = [
    "0": "⁰", "1": "¹", "2": "²", "3": "³", "4": "⁴", "5": "⁵", "6": "⁶", "7": "⁷", "8": "⁸", "9": "⁹", "-": "⁻",
  ]
  private static let indent = "\u{2003}"
  private static let separator = " "
  private static let verseKey = NSAttributedString.Key("fci.verse")
  private static let blockKey = NSAttributedString.Key("fci.block")
  private static let textWidth: CGFloat = 720
  private static let arrowSpace: CGFloat = 64

  private let clicks: VerseClicks
  private var chapter: BibleChapter?
  private var marks = ChapterMarks()
  private var verseRanges: [Int: NSRange] = [:]
  private var blockRanges: [Int: NSRange] = [:]
  private var titleRange = NSRange(location: 0, length: 0)

  public init(onProject: @escaping (Int) -> Void, onAdd: @escaping (Int) -> Void) {
    clicks = VerseClicks(onClick: onProject, onDoubleClick: onAdd)
    let storage = NSTextStorage()
    let manager = NSLayoutManager()
    storage.addLayoutManager(manager)
    let container = NSTextContainer(size: NSSize(width: 100, height: CGFloat.greatestFiniteMagnitude))
    container.widthTracksTextView = true
    manager.addTextContainer(container)
    super.init(frame: .zero, textContainer: container)
    isEditable = false
    isSelectable = false
    drawsBackground = false
    isVerticallyResizable = true
    isHorizontallyResizable = false
    autoresizingMask = [.width]
    textContainerInset = NSSize(width: ChapterTextView.arrowSpace, height: 0)
  }

  public required init?(coder: NSCoder) { nil }

  deinit { clicks.cancel() }

  public override func setFrameSize(_ newSize: NSSize) {
    let side = max(ChapterTextView.arrowSpace, (newSize.width - ChapterTextView.textWidth) / 2)
    if textContainerInset.width != side { textContainerInset = NSSize(width: side, height: 0) }
    super.setFrameSize(newSize)
  }

  public func paletteDidChange() { render() }

  public func show(_ next: BibleChapter, _ nextMarks: ChapterMarks) {
    let before = chapter
    let beforeMarks = marks
    if before?.title != next.title { clicks.cancel() }
    chapter = next
    marks = nextMarks
    guard before != next || beforeMarks != nextMarks else { return }
    render()
    let isNewOpening = before == nil || beforeMarks.opening != nextMarks.opening
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      if isNewOpening { self.showSelected() }
      if before == nil || self.markedVerse(beforeMarks, before) != self.markedVerse(nextMarks, next) || before != next {
        self.showMarked()
      }
    }
  }

  private func isSelected(_ part: VerseText) -> Bool {
    guard let selection = marks.selection else { return false }
    return part.lastVerse >= selection.first && part.verse <= selection.last
      && (marks.passage?.touches(part.verse, part.lastVerse) ?? true)
  }

  private func liveVerse(_ marks: ChapterMarks, _ chapter: BibleChapter?) -> Int? {
    chapter?.verses.first { BibleChapter.fragmentId($0.verse) == marks.liveFragmentId }?.verse
  }

  private func markedVerse(_ marks: ChapterMarks, _ chapter: BibleChapter?) -> Int? {
    marks.focusedVerse ?? liveVerse(marks, chapter)
  }

  private func numberOf(_ part: VerseText) -> String {
    part.label.map { ChapterTextView.superscripts[$0] ?? String($0) }.joined() + "\u{00A0}"
  }

  private func render() {
    guard let chapter = chapter, let storage = textStorage else { return }
    let palette = self.palette
    let text = NSMutableAttributedString()
    verseRanges = [:]
    blockRanges = [:]
    let title = NSMutableParagraphStyle()
    title.alignment = .center
    title.paragraphSpacingBefore = Spacing.medium
    title.paragraphSpacing = Spacing.medium
    text.append(
      NSAttributedString(
        string: chapter.title + "\n",
        attributes: [.font: ReadingStyle.font(ReadingStyle.titleSize), .foregroundColor: palette.text, .paragraphStyle: title]))
    titleRange = NSRange(location: 0, length: text.length)
    let body = NSMutableParagraphStyle()
    let lineHeight = ReadingStyle.textSize * ReadingStyle.textLineHeight
    body.minimumLineHeight = lineHeight
    body.maximumLineHeight = lineHeight
    body.paragraphSpacing = Spacing.small
    let bodyFont = ReadingStyle.font(ReadingStyle.textSize)
    let baseline = (lineHeight - bodyFont.ascender + bodyFont.descender) / 4
    let live = liveVerse(marks, chapter)
    for (index, block) in chapter.blocks.enumerated() {
      let start = text.length
      let isLast = index == chapter.blocks.count - 1
      if !block.heading.isEmpty {
        let heading = NSMutableParagraphStyle()
        heading.paragraphSpacing = Spacing.small
        text.append(
          NSAttributedString(
            string: block.heading + (isLast ? "" : "\n"),
            attributes: [
              .font: ReadingStyle.font(ReadingStyle.headingSize, bold: true), .foregroundColor: palette.text, .paragraphStyle: heading,
            ]))
      } else {
        text.append(
          NSAttributedString(
            string: ChapterTextView.indent,
            attributes: [.font: bodyFont, .paragraphStyle: body, .baselineOffset: baseline]))
        for part in block.verses { append(part, to: text, live: live, body: body, font: bodyFont, baseline: baseline) }
        if !isLast { text.append(NSAttributedString(string: "\n", attributes: [.font: bodyFont, .paragraphStyle: body])) }
      }
      blockRanges[index] = NSRange(location: start, length: text.length - start)
    }
    if !chapter.version.copyright.isEmpty {
      let centered = NSMutableParagraphStyle()
      centered.alignment = .center
      centered.paragraphSpacingBefore = Spacing.small
      text.append(
        NSAttributedString(
          string: "\n" + chapter.version.copyright,
          attributes: [.font: AppFont.regular(12), .foregroundColor: palette.mutedText, .paragraphStyle: centered]))
    }
    storage.setAttributedString(text)
    setAccessibilityLabel(chapter.title)
  }

  private func append(
    _ part: VerseText, to text: NSMutableAttributedString, live: Int?, body: NSParagraphStyle, font: NSFont, baseline: CGFloat
  ) {
    let palette = self.palette
    let focused = marks.focusedVerse
    let isFocused = focused.map { part.covers($0) } ?? false
    let isMarked = part.verse == live || (isFocused && live == nil)
    let isNext = isFocused && !isMarked
    let isInLiveRange = marks.liveRange?.touches(part.verse, part.lastVerse) ?? false
    let isUnderlined = isMarked || (live == nil && isSelected(part))
    let start = text.length
    let number: [NSAttributedString.Key: Any] = [
      .font: AppFont.regular(ReadingStyle.verseNumberSize), .foregroundColor: isNext ? palette.accent : palette.mutedText,
      .paragraphStyle: body, ChapterTextView.verseKey: part.verse, .cursor: NSCursor.pointingHand, .baselineOffset: baseline,
    ]
    text.append(NSAttributedString(string: numberOf(part), attributes: number))
    var words: [NSAttributedString.Key: Any] = [
      .font: font, .foregroundColor: isNext ? palette.accent : palette.text, .paragraphStyle: body,
      ChapterTextView.verseKey: part.verse, .cursor: NSCursor.pointingHand, .baselineOffset: baseline,
    ]
    if isMarked || isInLiveRange { words[.backgroundColor] = palette.accentSurface }
    if isUnderlined {
      words[.underlineStyle] = NSUnderlineStyle.single.rawValue | NSUnderlineStyle.patternDot.rawValue
      words[.underlineColor] = palette.accent
    }
    text.append(NSAttributedString(string: part.text, attributes: words))
    verseRanges[part.verse] = NSRange(location: start, length: text.length - start)
    text.append(NSAttributedString(string: ChapterTextView.separator, attributes: [.font: font, .paragraphStyle: body]))
  }

  private func rectOf(_ range: NSRange) -> NSRect? {
    guard let manager = layoutManager, let container = textContainer, range.length > 0 else { return nil }
    manager.ensureLayout(for: container)
    let glyphs = manager.glyphRange(forCharacterRange: range, actualCharacterRange: nil)
    var rect = manager.boundingRect(forGlyphRange: glyphs, in: container)
    rect.origin.x += textContainerOrigin.x
    rect.origin.y += textContainerOrigin.y
    return rect
  }

  private func showSelected() {
    guard let chapter = chapter, let clip = enclosingScrollView?.contentView else { return }
    let selectedIndex = chapter.blocks.firstIndex { block in block.verses.contains { isSelected($0) } }
    if let index = selectedIndex, let range = blockRanges[index], let rect = rectOf(range) {
      let top = max(0, rect.minY - (clip.bounds.height - rect.height) * 0.3)
      let limit = max(0, frame.height - clip.bounds.height)
      clip.scroll(to: NSPoint(x: 0, y: min(top, limit)))
      enclosingScrollView?.reflectScrolledClipView(clip)
    } else if let rect = rectOf(titleRange), rect.minY < clip.bounds.minY {
      clip.scroll(to: NSPoint(x: 0, y: rect.minY))
      enclosingScrollView?.reflectScrolledClipView(clip)
    }
  }

  private func showMarked() {
    guard let marked = markedVerse(marks, chapter) else { return }
    guard let part = chapter?.verses.first(where: { $0.covers(marked) }) ?? chapter?.verses.first(where: { $0.verse == marked }),
      let range = verseRanges[part.verse], let rect = rectOf(range)
    else { return }
    _ = scrollToVisible(rect.insetBy(dx: -Spacing.medium, dy: -Spacing.medium))
  }

  public override func mouseDown(with event: NSEvent) {
    let point = convert(event.locationInWindow, from: nil)
    guard let manager = layoutManager, let container = textContainer, let storage = textStorage else { return }
    let inContainer = NSPoint(x: point.x - textContainerOrigin.x, y: point.y - textContainerOrigin.y)
    var fraction: CGFloat = 0
    let glyph = manager.glyphIndex(for: inContainer, in: container, fractionOfDistanceThroughGlyph: &fraction)
    let glyphRect = manager.boundingRect(forGlyphRange: NSRange(location: glyph, length: 1), in: container)
    guard glyphRect.contains(inContainer) else { return }
    let index = manager.characterIndexForGlyph(at: glyph)
    guard index < storage.length, let verse = storage.attribute(ChapterTextView.verseKey, at: index, effectiveRange: nil) as? Int
    else { return }
    clicks.click(verse)
  }

  public override var acceptsFirstResponder: Bool { false }
}
