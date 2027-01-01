import 'package:core/src/songs/domain/song.dart';

typedef PhraseSpan = ({int start, int length});

class SongOverlap {
  const new({required this.song, required this.labels, this.phrase});

  final Song song;
  final List<String> labels;
  final PhraseSpan? phrase;
}
