import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
