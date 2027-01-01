import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/chapter_reader.dart';
import 'package:presenter/features/editor/content_actions.dart';
import 'package:presenter/features/files/content_count_label.dart';
import 'package:presenter/features/files/widgets/picture_grid.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/widgets/fragment_list.dart';
import 'package:presenter/features/song_backgrounds/widgets/song_background_button.dart';
import 'package:presenter/features/song_backgrounds/widgets/song_background_notice.dart';
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/features/songs/widgets/related_songs.dart';
import 'package:presenter/features/video/widgets/video_summary.dart';

class ContentPanel extends ConsumerWidget {
  const new({required this.content, super.key});

  final ProjectableContent content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapter = content.origin.module == BibleChapter.module
        ? ref.watch(bibleProvider.select((state) => state.chapter))
        : null;
    final isFile = content.origin.module == ServiceFile.module;
    final isSong = content.origin.module == Song.module;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: Row(
            spacing: Spacing.medium,
            children: [
              OutlinedButton.icon(
                onPressed: ref.read(openContentProvider.notifier).close,
                icon: const LineIcon(LineIcons.left, size: 18),
                label: const Text('Volver'),
              ),
              Expanded(
                child: _heading(context, ref, isChapter: chapter != null),
              ),
              if (isSong) SongBackgroundButton(song: content),
              if (chapter == null && !isFile)
                ContentActions(origin: content.origin),
            ],
          ),
        ),
        if (isSong) SongBackgroundNotice(songId: content.origin.id),
        const Divider(),
        Expanded(
          child: ServiceFile.isVideo(content)
              ? VideoSummary(content: content)
              : isFile
              ? PictureGrid(key: ValueKey(content.origin), content: content)
              : chapter == null
              ? SingleChildScrollView(
                  key: ValueKey(content.origin),
                  primary: false,
                  padding: const EdgeInsets.all(Spacing.medium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const FragmentList(),
                      if (isSong) RelatedSongs(songId: content.origin.id),
                    ],
                  ),
                )
              : ChapterReader(chapter: chapter),
        ),
      ],
    );
  }

  Widget _heading(
    BuildContext context,
    WidgetRef ref, {
    required bool isChapter,
  }) => isChapter
      ? const SizedBox.shrink()
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (content.origin.module == ServiceFile.module)
              Overline(contentCountLabel(content)),
            Text(
              content.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (_artists(ref) case final artists when artists.isNotEmpty)
              Text(
                artists,
                key: const ValueKey('open-song-artists'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.palette.mutedText),
              ),
          ],
        );

  String _artists(WidgetRef ref) => content.origin.module == Song.module
      ? ref.watch(songProvider(content.origin.id)).value?.artists.join(', ') ??
            ''
      : '';
}
