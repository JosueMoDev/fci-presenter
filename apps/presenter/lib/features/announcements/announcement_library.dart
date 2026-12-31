import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_count_label.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/announcements/announcement_editor.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/library/content_library.dart';
import 'package:presenter/features/library/library_actions.dart';
import 'package:presenter/features/library/library_query_notifier.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/library/library_tile.dart';

class AnnouncementLibrary extends ConsumerWidget {
  const new({required this.searchFocus, super.key});

  final FocusNode searchFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = searchWords(
      ref.watch(libraryQueryProvider(LibrarySection.announcements)),
    );
    final now = ref.watch(clockProvider)();
    final found = ref
        .watch(announcementsProvider)
        .whenData(
          (all) => [
            for (final announcement in all)
              if (matchesWords(
                '${announcement.title} ${announcement.text}',
                words,
              ))
                announcement,
          ],
        );

    final announcements = found.value ?? const <Announcement>[];
    final current = [
      for (final announcement in announcements)
        if (!announcement.isExpired(now)) announcement,
    ];
    final archived = [
      for (final announcement in announcements)
        if (announcement.isExpired(now)) announcement,
    ];
    return ContentLibrary(
      section: LibrarySection.announcements,
      searchFocus: searchFocus,
      searchHint: 'Buscar un anuncio…',
      heading: 'Anuncios · ${found.value?.length ?? 0}',
      emptyMessage: 'Aún no hay anuncios. Agrega el primero.',
      createLabel: 'Nuevo anuncio',
      onCreate: () => showAnnouncementEditor(context),
      items: [
        for (final announcement in [...current, ...archived])
          markableContent(context, announcement.toProjectable()),
      ],
      tiles: found.whenData(
        (_) => [
          for (final announcement in current) _tile(announcement),
          if (archived.isNotEmpty)
            const Padding(
              padding: EdgeInsets.all(Spacing.small),
              child: Overline('Archivados'),
            ),
          for (final announcement in archived) _tile(announcement),
        ],
      ),
    );
  }

  Widget _tile(Announcement announcement) {
    final content = announcement.toProjectable();
    return LibraryTile(
      key: ValueKey('open-${announcement.id}'),
      content: content,
      icon: LibrarySection.announcements.icon,
      subtitle: lineCountLabel(content.fragments.length),
      quickFragment: content.fragments.firstOrNull,
      quickTooltip: 'Proyectar',
    );
  }
}
