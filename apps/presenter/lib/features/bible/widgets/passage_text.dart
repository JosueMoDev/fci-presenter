import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/design_system/reading_style.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/passage_selection.dart';
import 'package:presenter/features/bible/verse_clicks.dart';

class PassageText extends StatefulWidget {
  const new({
    required this.selection,
    required this.focusNode,
    required this.onChange,
    required this.onConfirm,
    super.key,
  });

  final PassageSelection selection;
  final FocusNode focusNode;
  final ValueChanged<PassageSelection> onChange;
  final VoidCallback onConfirm;

  @override
  State<PassageText> createState() => _PassageTextState();
}

class _PassageTextState extends State<PassageText> {
  static const double _fontSize = 18;
  static const double _lineHeight = 1.6;
  static const double _minDragDistance = 8;
  static const double _edgeScrollHeight = 80;
  static const double _edgeScrollSpeed = 20;

  final _verses = <int, GlobalKey>{};
  final _scroll = ScrollController();
  Timer? _waitForSecondClick;
  int? _clicked;
  late PassageSelection _beforeClick = widget.selection;
  late PassageSelection _beforeDrag = widget.selection;
  Offset _pressedAt = Offset.zero;
  Offset _pointer = Offset.zero;
  bool _isAdding = false;
  int? _dragStart;
  int? _dragEnd;
  EdgeDraggingAutoScroller? _edgeScroller;

  @override
  void initState() {
    super.initState();
    _showMarked();
  }

  @override
  void didUpdateWidget(PassageText old) {
    super.didUpdateWidget(old);
    if (old.selection.markedVerse != widget.selection.markedVerse) {
      _showMarked();
    }
  }

  @override
  void dispose() {
    _waitForSecondClick?.cancel();
    _edgeScroller?.stopAutoScroll();
    _scroll.dispose();
    super.dispose();
  }

  void _showMarked() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || _dragStart != null) return;
    final marked = _verses[widget.selection.markedVerse]?.currentContext;
    if (marked == null || !marked.mounted) return;
    final verse = marked.findRenderObject();
    if (verse == null) return;
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    ]) {
      Scrollable.of(marked).position
          .ensureVisible(verse, alignmentPolicy: policy);
    }
  });

  void _click(int verse) {
    if (_dragEnd != null) return;
    final isSecond =
        _clicked == verse && (_waitForSecondClick?.isActive ?? false);
    _waitForSecondClick?.cancel();
    if (isSecond) {
      if (_beforeClick.includes(verse)) widget.onChange(_beforeClick);
      widget.onConfirm();
      return;
    }
    _clicked = verse;
    _beforeClick = widget.selection;
    _waitForSecondClick = Timer(VerseClicks.wait, () => _clicked = null);
    widget.onChange(
      KeyboardState.hasOnlyCommand
          ? widget.selection.toggling(verse)
          : widget.selection.choosing(verse),
    );
  }

  void _startDrag(PointerDownEvent event) {
    final isPrimary =
        event.kind == PointerDeviceKind.mouse &&
        event.buttons == kPrimaryButton;
    _dragEnd = null;
    _dragStart = isPrimary ? _verseAt(event.position) : null;
    _pressedAt = event.position;
    _beforeDrag = widget.selection;
    _isAdding = KeyboardState.hasOnlyCommand;
  }

  void _drag(PointerMoveEvent event) {
    if (_dragStart == null) return;
    _pointer = event.position;
    final hasMoved = (event.position - _pressedAt).distance >= _minDragDistance;
    if (hasMoved || _dragEnd != null) _spanTo(event.position);
    if (_dragEnd == null) return;
    _scrollNear(event.position);
  }

  void _scrollNear(Offset position) {
    final scrollable = _scroll.position.context;
    if (scrollable is! ScrollableState) return;
    final scroller = _edgeScroller ??= EdgeDraggingAutoScroller(
      scrollable,
      velocityScalar: _edgeScrollSpeed,
      onScrollViewScrolled: () => _spanTo(_pointer),
    );
    final area = Rect.fromCenter(
      center: position,
      width: 1,
      height: _edgeScrollHeight,
    );
    scroller.startAutoScrollIfNecessary(area);
  }

  void _spanTo(Offset position) {
    final start = _dragStart;
    final end = _verseAt(position);
    if (start == null || end == null || end == (_dragEnd ?? start)) return;
    _dragEnd = end;
    widget.onChange(_beforeDrag.spanning(start, end, isAdding: _isAdding));
  }

  void _endDrag(PointerEvent _) {
    _dragStart = null;
    _edgeScroller?.stopAutoScroll();
  }

  int? _verseAt(Offset position) {
    int? closest;
    for (final MapEntry(key: verse, value: key) in _verses.entries) {
      final box = key.currentContext?.findRenderObject();
      if (box is! RenderBox) continue;
      if (box.globalToLocal(position).dy >= 0) closest = verse;
    }
    return closest;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: widget.focusNode,
    child: ListenableBuilder(
      listenable: widget.focusNode,
      builder: (context, _) => Listener(
        onPointerDown: _startDrag,
        onPointerMove: _drag,
        onPointerUp: _endDrag,
        onPointerCancel: _endDrag,
        child: SingleChildScrollView(
          controller: _scroll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _paragraphs(context),
          ),
        ),
      ),
    ),
  );

  List<Widget> _paragraphs(BuildContext context) {
    final shown = <int>{};
    return [
      for (final block in widget.selection.chapter.blocks) ...[
        if (block.heading.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(Spacing.small),
            child: Text(block.heading, style: ReadingStyle.heading),
          ),
        for (final part in block.verses)
          _verse(context, part, isFirstPart: shown.add(part.verse)),
      ],
    ];
  }

  Widget _verse(
    BuildContext context,
    VerseText part, {
    required bool isFirstPart,
  }) {
    final palette = context.palette;
    final isCovered = widget.selection.covers(part);
    final isMarked = part.verse == widget.selection.markedVerse;
    return Semantics(
      key: isFirstPart ? _verses.putIfAbsent(part.verse, GlobalKey.new) : null,
      selected: isCovered,
      child: Material(
        color: isCovered ? palette.accentSurface : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Spacing.controlRadius),
          side: BorderSide(
            color: isMarked && widget.focusNode.hasFocus
                ? palette.accent
                : Colors.transparent,
          ),
        ),
        child: InkWell(
          key: isFirstPart ? ValueKey('passage-verse-${part.verse}') : null,
          canRequestFocus: false,
          borderRadius: BorderRadius.circular(Spacing.controlRadius),
          onTap: () => _click(part.verse),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.small,
              vertical: 4,
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${part.label}  ',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: palette.accent,
                    ),
                  ),
                  TextSpan(
                    text: part.text,
                    style: ReadingStyle.text.copyWith(
                      fontSize: _fontSize,
                      height: _lineHeight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
