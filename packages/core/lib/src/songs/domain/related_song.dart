import 'dart:math';

import 'package:core/src/shared/search_text.dart';
import 'package:core/src/songs/domain/comparable_song.dart';
import 'package:core/src/songs/domain/song.dart';
import 'package:core/src/songs/domain/song_overlap.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'related_song.freezed.dart';

const _maxRelated = 5;
const _maxShownWords = 8;

@freezed
abstract class RelatedSong with _$RelatedSong {
  const factory({
    required Song song,
    required List<String> labels,
    String? phrase,
  }) = _RelatedSong;
}

List<RelatedSong> rankRelated(
  ComparableSong open,
  List<SongOverlap> overlaps, {
  required int songCount,
}) {
  final counts = <String, int>{};
  for (final label in overlaps.expand((overlap) => overlap.labels)) {
    counts[label] = (counts[label] ?? 0) + 1;
  }
  final phrases = [for (final overlap in overlaps) ?overlap.phrase];
  double rarity(int count) => log(1 + songCount / (count + 1));

  final ranked =
      [
        for (final overlap in overlaps)
          (
            overlap: overlap,
            title: searchWords(overlap.song.title).join(' '),
            score: [
              for (final label in overlap.labels) rarity(counts[label] ?? 0),
              if (overlap.phrase case final phrase?)
                rarity(phrases.where((other) => _touch(phrase, other)).length),
            ].fold<double>(0, (total, weight) => total + weight),
          ),
      ]..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        return byScore != 0 ? byScore : a.title.compareTo(b.title);
      });

  return [
    for (final (:overlap, title: _, score: _) in ranked.take(_maxRelated))
      RelatedSong(
        song: overlap.song,
        labels: _namesOf(open, overlap.labels),
        phrase: _textOf(open.song, overlap.phrase),
      ),
  ];
}

bool _touch(PhraseSpan a, PhraseSpan b) =>
    a.start < b.start + b.length && b.start < a.start + a.length;

List<String> _namesOf(ComparableSong open, List<String> labels) {
  final names = <String, String>{};
  for (final label in labels) {
    final name = open.labels[label];
    if (name != null) {
      names.putIfAbsent(searchWords(name).join(' '), () => name);
    }
  }
  return names.values.toList();
}

String? _textOf(Song song, PhraseSpan? phrase) {
  if (phrase == null) return null;
  final words = writtenWords(song.lyrics)
      .skip(phrase.start)
      .take(min(phrase.length, _maxShownWords))
      .join(' ');
  return phrase.length > _maxShownWords ? '$words…' : words;
}
