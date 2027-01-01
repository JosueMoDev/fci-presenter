import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/settings/settings_notifier.dart';

typedef CitableBible = ({BibleVersion version, List<BibleBook> books});

final FutureProvider<CitableBible?> citableBibleProvider =
    FutureProvider.autoDispose((ref) async {
      final source = ref.watch(bibleSourceProvider);
      final wanted = ref.watch(
        settingsProvider.select((settings) => settings.versionId),
      );
      final versions = switch (await source.versions()) {
        Success(:final value) => value,
        Failure() => const <BibleVersion>[],
      };
      final version =
          versions.where((version) => version.id == wanted).firstOrNull ??
          versions.firstOrNull;
      if (version == null) return null;
      return switch (await source.books(version)) {
        Success(value: final books) => (version: version, books: books),
        Failure() => null,
      };
    });

final FutureProviderFamily<ProjectableContent?, WrittenCitation>
citedPassageProvider = FutureProvider.autoDispose.family((ref, citation) async {
  final source = ref.watch(bibleSourceProvider);
  final bible = await ref.watch(citableBibleProvider.future);
  if (bible == null) return null;
  return switch (await source.chapter(
    bible.version,
    citation.book,
    citation.chapter,
  )) {
    Success(value: final chapter) => chapter.passageReference(
      citation.firstVerse,
      citation.lastVerse,
    ),
    Failure() => null,
  };
});

bool isAlreadyIn(ServicePlan plan, WrittenCitation citation) =>
    plan.itemsIn(ServiceSection.verses).any((item) {
      final passage = passageOf(item.content.origin);
      return passage != null &&
          passage.bookId == citation.book.id &&
          passage.chapter == citation.chapter &&
          [
            for (
              var verse = citation.firstVerse;
              verse <= citation.lastVerse;
              verse++
            )
              verse,
          ].every(passage.covers);
    });

String labelOf(WrittenCitation citation) {
  final (:book, :chapter, :firstVerse, :lastVerse) = citation;
  final verses = firstVerse == lastVerse
      ? '$firstVerse'
      : '$firstVerse-$lastVerse';
  return '${book.name} $chapter:$verses';
}
