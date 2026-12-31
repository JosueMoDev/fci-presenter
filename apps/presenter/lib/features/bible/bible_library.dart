import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_failure_text.dart';
import 'package:presenter/features/bible/bible_matches_provider.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/bible_state.dart';
import 'package:presenter/features/bible/widgets/bible_search_field.dart';
import 'package:presenter/features/bible/widgets/book_picker.dart';
import 'package:presenter/features/bible/widgets/chapter_reader.dart';
import 'package:presenter/features/bible/widgets/verse_match_tile.dart';
import 'package:presenter/features/bible/widgets/version_buttons.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/marking/markable_list.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';

class BibleLibrary extends ConsumerWidget {
  const new({required this.searchFocus, super.key});

  final FocusNode searchFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bibleProvider);
    final chapter = ref.watch(openContentProvider) == null
        ? null
        : state.chapter;
    final canReturn = chapter != null && ref.watch(bibleWordsProvider) != null;
    final failure = state.failure;

    return MarkableList(
      items: chapter == null ? _items(ref) : const [],
      query: ref.watch(bibleWordsProvider) ?? '',
      searchFocus: searchFocus,
      builder: (scroll, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.version != null)
            Padding(
              padding: const EdgeInsets.all(Spacing.medium),
              child: Row(
                spacing: Spacing.small,
                children: [
                  Expanded(child: BibleSearchField(focusNode: searchFocus)),
                  if (canReturn)
                    OutlinedButton.icon(
                      onPressed: ref.read(openContentProvider.notifier).close,
                      icon: const LineIcon(LineIcons.left, size: 18),
                      label: const Text('Resultados'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => showBookPicker(context),
                    icon: const LineIcon(LineIcons.book, size: 18),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: Spacing.small,
                      children: [
                        Text(state.chapter?.title ?? 'Libros y capítulos'),
                        Text(
                          '⌘ L',
                          style: TextStyle(color: context.palette.mutedText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (failure != null)
            Padding(
              padding: const EdgeInsets.all(Spacing.medium),
              child: _failure(context, ref, failure),
            ),
          const Divider(),
          Expanded(
            child: chapter == null
                ? _results(ref, state, scroll)
                : ChapterReader(chapter: chapter),
          ),
        ],
      ),
    );
  }

  List<Markable> _items(WidgetRef ref) {
    final matches = ref.watch(bibleMatchesProvider).value;
    final bible = ref.read(bibleProvider.notifier);
    return [
      for (final match in matches?.shown ?? const <VerseMatch>[])
        Markable(
          id: match.citation,
          onOpen: () {
            searchFocus.unfocus();
            unawaited(bible.openMatch(match));
          },
        ),
    ];
  }

  Widget _results(WidgetRef ref, BibleState state, ScrollController scroll) {
    final matches = ref.watch(bibleMatchesProvider).value;
    final isEmpty =
        !state.isLoading && state.failure == null && state.versions.isEmpty;
    return ListView(
      key: const PageStorageKey('bible-matches'),
      controller: scroll,
      padding: const EdgeInsets.all(Spacing.medium),
      children: [
        const VersionButtons(),
        if (state.isLoading)
          const Padding(
            padding: EdgeInsets.all(Spacing.medium),
            child: LinearProgressIndicator(),
          ),
        if (matches != null) ..._matches(matches),
        if (isEmpty) const Text('No hay versiones de la Biblia disponibles.'),
      ],
    );
  }

  List<Widget> _matches(BibleMatches matches) => [
    Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.medium),
      child: Overline(switch (matches) {
        BibleMatches(total: 0) => 'Sin resultados',
        BibleMatches(:final total, :final shown) when total > shown.length =>
          'Primeros ${shown.length} de $total versículos',
        BibleMatches(total: 1) => '1 versículo',
        BibleMatches(:final total) => '$total versículos',
      }),
    ),
    for (final match in matches.shown)
      MarkFrame(
        key: ValueKey('mark-${match.citation}'),
        id: match.citation,
        child: VerseMatchTile(
          key: ValueKey('match-${match.citation}'),
          match: match,
        ),
      ),
  ];

  Widget _failure(BuildContext context, WidgetRef ref, BibleFailure failure) =>
      Row(
        spacing: Spacing.medium,
        children: [
          Expanded(
            child: Text(
              bibleFailureText(failure),
              style: TextStyle(color: context.palette.mutedText),
            ),
          ),
          OutlinedButton(
            onPressed: ref.read(bibleProvider.notifier).reload,
            child: const Text('Reintentar'),
          ),
        ],
      );
}
