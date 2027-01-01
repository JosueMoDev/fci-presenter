import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/bible/bible_words.dart';
import 'package:presenter/features/library/library_query_notifier.dart';
import 'package:presenter/features/library/library_section.dart';

final Provider<String?> bibleWordsProvider = Provider((ref) {
  final query = ref.watch(libraryQueryProvider(LibrarySection.bible));
  final books = ref.watch(bibleProvider.select((state) => state.books));
  return bibleWordsOf(query, books);
});

final FutureProvider<BibleMatches?> bibleMatchesProvider = FutureProvider((
  ref,
) async {
  final query = ref.watch(bibleWordsProvider);
  final version = ref.watch(bibleProvider.select((state) => state.version));
  if (version == null || query == null) return null;

  final result = await ref.watch(bibleSourceProvider).search(version, query);
  return switch (result) {
    Success(:final value) => value,
    Failure() => const BibleMatches(),
  };
});
