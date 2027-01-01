import 'dart:math';

import 'package:core/core.dart';

class PassageSelection {
  const new(this.chapter) : _mark = 0, _chosen = const {}, _start = null;

  const new _(this.chapter, this._mark, this._chosen, [this._start]);

  final BibleChapter chapter;
  final int _mark;
  final Set<int> _chosen;
  final int? _start;

  int get markedVerse => _verseAt(_mark);

  ProjectableContent? get reference => chapter.referenceTo([
    for (final part in chapter.verses)
      if (covers(part)) ..._numbersOf(part),
  ]);

  String? get label {
    final passage = VerseId.tryParse(reference?.origin.id ?? '');
    return passage == null ? null : '${chapter.title}:${passage.label}';
  }

  bool covers(VerseText part) => _chosen.contains(part.verse);

  PassageSelection choosing(int number) {
    final index = _indexOf(number);
    if (index < 0) return this;
    final start = _start;
    return start == null || start == index
        ? PassageSelection._(chapter, index, {_verseAt(index)}, index)
        : _ranging(start, index, const {});
  }

  PassageSelection spanning(int from, int to, {bool isAdding = false}) {
    final start = _indexOf(from);
    final end = _indexOf(to);
    return start < 0 || end < 0
        ? this
        : _ranging(start, end, isAdding ? _chosen : const {});
  }

  PassageSelection toggling(int number) {
    final index = _indexOf(number);
    if (index < 0) return this;
    final verse = _verseAt(index);
    return PassageSelection._(chapter, index, {
      ..._chosen.where((chosen) => chosen != verse),
      if (!_chosen.contains(verse)) verse,
    });
  }

  PassageSelection movedTo(BibleChapter other) {
    final numbers = {
      for (final part in chapter.verses)
        if (covers(part)) ..._numbersOf(part),
    };
    final moved = PassageSelection(other);
    final start = _start;
    final newStart = start == null ? -1 : moved._indexOf(_verseAt(start));
    return PassageSelection._(other, max(0, moved._indexOf(markedVerse)), {
      for (final part in other.verses)
        if (numbers.any(part.covers)) part.verse,
    }, newStart < 0 ? null : newStart);
  }

  bool includes(int number) =>
      chapter.verses.any((part) => part.covers(number) && covers(part));

  PassageSelection movingMark(int step) {
    final next = _mark + step;
    return next < 0 || next >= chapter.verses.length
        ? this
        : PassageSelection._(chapter, next, _chosen, _start);
  }

  PassageSelection _ranging(int from, int to, Set<int> kept) =>
      PassageSelection._(chapter, to, {
        ...kept,
        for (var index = min(from, to); index <= max(from, to); index++)
          _verseAt(index),
      });

  int _verseAt(int index) => chapter.verses[index].verse;

  int _indexOf(int number) =>
      chapter.verses.indexWhere((part) => part.covers(number));

  Iterable<int> _numbersOf(VerseText part) => [
    for (var verse = part.verse; verse <= part.lastVerse; verse++) verse,
  ];
}
