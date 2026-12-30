import 'package:core/core.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/reading_style.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_state.dart';
import 'package:presenter/features/bible/verse_clicks.dart';
import 'package:presenter/features/bible/widgets/verse_area.dart';

class ChapterText extends StatefulWidget {
  const new({
    required this.chapter,
    required this.opening,
    required this.selection,
    required this.liveFragmentId,
    required this.focusedVerse,
    required this.onProject,
    required this.onAdd,
    this.liveRange,
    this.passage,
    super.key,
  });

  final BibleChapter chapter;
  final int opening;
  final VerseSelection? selection;
  final String? liveFragmentId;
  final VerseId? liveRange;
  final VerseId? passage;
  final int? focusedVerse;
  final ValueChanged<int> onProject;
  final ValueChanged<int> onAdd;

  @override
  State<ChapterText> createState() => _ChapterTextState();
}

class _ChapterTextState extends State<ChapterText> {
  static const _superscripts = {
    '0': '⁰',
    '1': '¹',
    '2': '²',
    '3': '³',
    '4': '⁴',
    '5': '⁵',
    '6': '⁶',
    '7': '⁷',
    '8': '⁸',
    '9': '⁹',
    '-': '⁻',
  };
  static const _indent = '\u2003';
  static const _separator = ' ';

  late final _clicks = VerseClicks(
    onClick: (verse) => widget.onProject(verse),
    onDoubleClick: (verse) => widget.onAdd(verse),
  );
  final _taps = <int, TapGestureRecognizer>{};
  final _paragraphs = <int, GlobalKey>{};
  final GlobalKey<State<StatefulWidget>> _title = GlobalKey();
  final GlobalKey<State<StatefulWidget>> _selectedBlock = GlobalKey();

  @override
  void initState() {
    super.initState();
    _showSelected();
    _showMarked();
  }

  @override
  void didUpdateWidget(ChapterText old) {
    super.didUpdateWidget(old);
    if (old.chapter.title != widget.chapter.title) _clicks.cancel();
    if (old.opening != widget.opening) _showSelected();
    if (_markedVerse(old) != _markedVerse(widget) ||
        old.chapter != widget.chapter) {
      _showMarked();
    }
  }

  @override
  void dispose() {
    _clicks.cancel();
    for (final tap in _taps.values) {
      tap.dispose();
    }
    super.dispose();
  }

  bool _isSelected(VerseText part) => switch (widget.selection) {
    (:final first, :final last) =>
      part.lastVerse >= first &&
          part.verse <= last &&
          (widget.passage?.touches(part.verse, part.lastVerse) ?? true),
    null => false,
  };

  void _showSelected() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final block = _selectedBlock.currentContext;
      final title = _title.currentContext;
      if (block != null) {
        Scrollable.ensureVisible(block, alignment: 0.3);
      } else if (title != null) {
        Scrollable.ensureVisible(
          title,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        );
      }
    });
  }

  int? _markedVerse(ChapterText text) => text.focusedVerse ?? _liveVerse(text);

  int? _liveVerse(ChapterText text) => text.chapter.verses
      .where(
        (part) => BibleChapter.fragmentId(part.verse) == text.liveFragmentId,
      )
      .firstOrNull
      ?.verse;

  void _showMarked() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final marked = _markedVerse(widget);
    if (marked == null) return;
    for (final (index, block) in widget.chapter.blocks.indexed) {
      final range = _rangeOf(marked, block);
      final paragraph = _paragraphs[index];
      if (range == null || paragraph == null) continue;
      final area = verseArea(paragraph, range);
      if (area == null) continue;
      paragraph.currentContext?.findRenderObject()?.showOnScreen(
        rect: area.inflate(Spacing.medium),
      );
      return;
    }
  });

  TextRange? _rangeOf(int verse, ChapterBlock block) {
    var start = _indent.length;
    for (final part in block.verses) {
      final end = start + _numberOf(part).length + part.text.length;
      if (part.covers(verse)) return TextRange(start: start, end: end);
      start = end + _separator.length;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = widget.chapter.blocks.indexWhere(
      (block) => block.verses.any(_isSelected),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          key: _title,
          padding: const EdgeInsets.symmetric(vertical: Spacing.medium),
          child: Text(
            widget.chapter.title,
            textAlign: TextAlign.center,
            style: ReadingStyle.title,
          ),
        ),
        for (final (index, block) in widget.chapter.blocks.indexed)
          Padding(
            key: index == selectedIndex ? _selectedBlock : null,
            padding: const EdgeInsets.only(bottom: Spacing.small),
            child: block.heading.isEmpty
                ? Text.rich(
                    key: _paragraphKey(index),
                    TextSpan(
                      style: ReadingStyle.text,
                      children: [
                        const TextSpan(text: _indent),
                        for (final part in block.verses) ..._spansOf(part),
                      ],
                    ),
                  )
                : Text(block.heading, style: ReadingStyle.heading),
          ),
      ],
    );
  }

  GlobalKey _paragraphKey(int index) =>
      _paragraphs.putIfAbsent(index, GlobalKey.new);

  String _numberOf(VerseText part) => '${_superscript(part.label)}\u00A0';

  String _superscript(String label) => label
      .split('')
      .map((character) => _superscripts[character] ?? character)
      .join();

  List<InlineSpan> _spansOf(VerseText part) {
    final focused = widget.focusedVerse;
    final live = _liveVerse(widget);
    final isFocused = focused != null && part.covers(focused);
    final isMarked = part.verse == live || (isFocused && live == null);
    final isNext = isFocused && !isMarked;
    final isInLiveRange =
        widget.liveRange?.touches(part.verse, part.lastVerse) ?? false;
    final isUnderlined = isMarked || (live == null && _isSelected(part));
    final accent = context.palette.accent;
    final tap = _taps.putIfAbsent(
      part.verse,
      () => TapGestureRecognizer()..onTap = (() => _clicks.click(part.verse)),
    );
    return [
      TextSpan(
        text: _numberOf(part),
        recognizer: tap,
        style: ReadingStyle.verseNumber.copyWith(
          color: isNext ? accent : context.palette.mutedText,
        ),
      ),
      TextSpan(
        text: part.text,
        recognizer: tap,
        mouseCursor: SystemMouseCursors.click,
        style: TextStyle(
          color: isNext ? accent : null,
          backgroundColor: isMarked || isInLiveRange
              ? context.palette.accentSurface
              : null,
          decoration: isUnderlined ? TextDecoration.underline : null,
          decorationStyle: TextDecorationStyle.dotted,
          decorationColor: accent,
        ),
      ),
      const TextSpan(text: _separator),
    ];
  }
}
