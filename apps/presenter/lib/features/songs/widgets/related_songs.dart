import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/service_plan/add_to_service.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/songs/related_songs_providers.dart';
import 'package:presenter/features/songs/widgets/related_song_tile.dart';

class RelatedSongs extends ConsumerWidget {
  const new({required this.songId, super.key});

  final String songId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final related = ref.watch(relatedSongsProvider(songId)).value ?? const [];
    if (related.isEmpty) return const SizedBox.shrink();
    final planned = {
      for (final item in ref.watch(servicePlanProvider).items)
        item.content.origin,
    };
    return Padding(
      key: const ValueKey('related-songs'),
      padding: const EdgeInsets.only(top: Spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.small,
        children: [
          Semantics(header: true, child: const Overline('Relacionadas')),
          for (final item in related)
            _tile(context, ref, item, item.song.toProjectable(), planned),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    WidgetRef ref,
    RelatedSong related,
    ProjectableContent content,
    Set<ContentOrigin> planned,
  ) => RelatedSongTile(
    key: ValueKey('related-${related.song.id}'),
    related: related,
    isInService: planned.contains(content.origin),
    onOpen: () => ref.read(openContentProvider.notifier).open(content),
    onAdd: () => addToService(context, content),
  );
}
