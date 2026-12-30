import 'package:core/core.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/reading_style.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_state.dart';
import 'package:presenter/features/bible/verse_clicks.dart';

class ChapterText extends StatefulWidget {
  const new({
    required this.chapter,
    required this.opening,
    required this.selection,
    required this.liveFragmentId,
    required this.onProject,
    required this.onAdd,
    super.key,
  });

  final BibleChapter chapter;
  final int opening;
  final VerseSelection? selection;
  final String? liveFragmentId;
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

  late final _clicks = VerseClicks(
    onClick: (verse) => widget.onProject(verse),
    onDoubleClick: (verse) => widget.onAdd(verse),
  );
  final _taps = <int, TapGestureRecognizer>{};
  final GlobalKey<State<StatefulWidget>> _title = GlobalKey();
  final GlobalKey<State<StatefulWidget>> _selectedBlock = GlobalKey();

  @override
  void initState() {
    super.initState();
    _showSelected();
  }

  @override
  void didUpdateWidget(ChapterText old) {
    super.didUpdateWidget(old);
    if (old.chapter.title != widget.chapter.title) _clicks.cancel();
    if (old.opening != widget.opening) _showSelected();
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
      part.lastVerse >= first && part.verse <= last,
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

  String _superscript(String label) => label
      .split('')
      .map((character) => _superscripts[character] ?? character)
      .join();

  List<InlineSpan> _spansOf(VerseText part) {
    final isLive = widget.liveFragmentId == BibleChapter.fragmentId(part.verse);
    final isSelected = _isSelected(part);
    final tap = _taps.putIfAbsent(
      part.verse,
      () => TapGestureRecognizer()..onTap = (() => _clicks.click(part.verse)),
    );
    return [
      TextSpan(
        text: '${_superscript(part.label)}\u00A0',
        recognizer: tap,
        style: ReadingStyle.verseNumber.copyWith(
          color: context.palette.mutedText,
        ),
      ),
      TextSpan(
        text: part.text,
        recognizer: tap,
        mouseCursor: SystemMouseCursors.click,
        style: TextStyle(
          backgroundColor: isLive ? context.palette.accentSurface : null,
          decoration: isSelected ? TextDecoration.underline : null,
          decorationStyle: TextDecorationStyle.dotted,
          decorationColor: context.palette.accent,
        ),
      ),
      const TextSpan(text: ' '),
    ];
  }
}
