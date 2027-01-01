import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:presenter/features/songs/song_providers.dart';

const _songsPerTurn = 20;

final StreamProvider<List<ComparableSong>> comparableSongsProvider =
    StreamProvider((ref) async* {
      var known = <String, ComparableSong>{};
      await for (final matches
          in ref.watch(songRepositoryProvider).search('')) {
        final current = <String, ComparableSong>{};
        for (final (index, match) in matches.indexed) {
          await _giveWay(index);
          final before = known[match.song.id];
          current[match.song.id] = before != null && before.song == match.song
              ? before
              : ComparableSong(match.song);
        }
        known = current;
        yield current.values.toList();
      }
    });

final FutureProviderFamily<List<RelatedSong>, String> relatedSongsProvider =
    FutureProvider.autoDispose.family((ref, id) async {
      final songs = await ref.watch(comparableSongsProvider.future);
      final open = songs.where((song) => song.song.id == id).firstOrNull;
      if (open == null) return const [];
      final overlaps = <SongOverlap>[];
      for (final (index, song) in songs.indexed) {
        await _giveWay(index);
        if (!ref.mounted) return const [];
        if (open.overlapWith(song) case final overlap?) overlaps.add(overlap);
      }
      return rankRelated(open, overlaps, songCount: songs.length);
    });

Future<void> _giveWay(int index) async {
  if (index > 0 && index % _songsPerTurn == 0) {
    await Future<void>.delayed(Duration.zero);
  }
}
