import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:presenter/features/library/library_query_notifier.dart';
import 'package:presenter/features/library/library_section.dart';

final Provider<SongRepository> songRepositoryProvider = Provider(
  (_) => throw UnimplementedError('SongRepository'),
);

final StreamProvider<List<SongMatch>> songMatchesProvider = StreamProvider(
  (ref) => ref
      .watch(songRepositoryProvider)
      .search(ref.watch(libraryQueryProvider(LibrarySection.songs))),
);

final StreamProviderFamily<List<SongMatch>, String> songSearchProvider =
    StreamProvider.autoDispose.family(
      (ref, query) => ref.watch(songRepositoryProvider).search(query),
    );

final FutureProviderFamily<Song?, String> songProvider = FutureProvider
    .autoDispose
    .family((ref, id) => ref.watch(songRepositoryProvider).find(id));
