import 'package:core/core.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/reading_style.dart';
import 'package:presenter/design_system/spacing.dart';

class ChapterText extends StatefulWidget {
  const new({
    required this.chapter,
    required this.opening,
    required this.selectedVerse,
    required this.liveFragmentId,
    required this.onProject,
    required this.onSelect,
    super.key,
  });

  final BibleChapter chapter;
  final int opening;
  final int? selectedVerse;
  final String? liveFragmentId;
  final ValueChanged<int> onProject;
  final ValueChanged<int> onSelect;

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
    if (old.opening != widget.opening) _showSelected();
  }

  @override
  void dispose() {
    for (final tap in _taps.values) {
      tap.dispose();
    }
    super.dispose();
  }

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
      (block) => block.verses.any((part) => part.verse == widget.selectedVerse),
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
    final isSelected = widget.selectedVerse == part.verse;
    final tap = _taps.putIfAbsent(
      part.verse,
      () => TapGestureRecognizer()
        ..onTap = (() => widget.onProject(part.verse))
        ..onSecondaryTap = (() => widget.onSelect(part.verse)),
    );
    return [
      TextSpan(
        text: '${_superscript(part.label)}\u00A0',
        recognizer: tap,
        style: ReadingStyle.verseNumber,
      ),
      TextSpan(
        text: part.text,
        recognizer: tap,
        mouseCursor: SystemMouseCursors.click,
        style: TextStyle(
          backgroundColor: isLive ? AppColors.accentSurface : null,
          decoration: isSelected ? TextDecoration.underline : null,
          decorationStyle: TextDecorationStyle.dotted,
          decorationColor: AppColors.accent,
        ),
      ),
      const TextSpan(text: ' '),
    ];
  }
}
