import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_count_label.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_failure_text.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

class ServiceItemTile extends ConsumerWidget {
  const new({
    required this.item,
    required this.index,
    required this.canMove,
    super.key,
  });

  final ServiceItem item;
  final int index;
  final bool canMove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = item.content;
    final service = ref.read(servicePlanProvider.notifier);
    final isLive = ref.watch(
      projectionProvider.select((state) => _isLiveIn(state, content.origin)),
    );

    return ReorderableDragStartListener(
      index: index,
      enabled: canMove,
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: Spacing.small),
          horizontalTitleGap: 0,
          mouseCursor: canMove ? SystemMouseCursors.grab : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Spacing.controlRadius),
            side: BorderSide(
              color: isLive ? context.palette.accent : Colors.transparent,
            ),
          ),
          selected: isLive,
          selectedColor: context.palette.text,
          selectedTileColor: context.palette.accentSurface,
          leading: _leading(context, isLive: isLive),
          title: Text(
            content.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            _verses == null
                ? lineCountLabel(content.fragments.length)
                : _verseCountLabel,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.section == ServiceSection.announcements)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Usar como bienvenida',
                  icon: const LineIcon(LineIcons.hand, size: 18),
                  onPressed: () => service.useAsWelcome(index),
                ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Quitar del servicio',
                icon: const LineIcon(LineIcons.close, size: 18),
                onPressed: () => service.removeAt(item.section, index),
              ),
            ],
          ),
          onTap: () => _open(context, ref),
        ),
      ),
    );
  }

  VerseId? get _verses => item.content.origin.module == BibleChapter.module
      ? VerseId.tryParse(item.content.origin.id)
      : null;

  String get _verseCountLabel {
    final verses = _verses;
    final count = verses == null ? 1 : verses.lastVerse - verses.verse + 1;
    return count == 1 ? '1 versículo' : '$count versículos';
  }

  bool _isLiveIn(ProjectionState state, ContentOrigin origin) {
    final live = state.liveContent;
    final fragment = state.liveFragment;
    final verses = _verses;
    if (verses == null) return live?.origin == origin;
    if (live == null || fragment == null) return false;
    final verse = BibleChapter.verseOf(fragment);
    return live.origin.module == origin.module &&
        live.origin.id ==
            '${verses.versionId}/${verses.bookId}.${verses.chapter}' &&
        verse != null &&
        verse >= verses.verse &&
        verse <= verses.lastVerse;
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final verse = _verses;
    if (verse == null) {
      ref.read(openContentProvider.notifier).open(item.content);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(bibleProvider.notifier).openVerse(verse);
    if (!context.mounted) return;
    final failure = ref.read(bibleProvider).failure;
    if (failure == null) return;
    messenger.showSnackBar(SnackBar(content: Text(bibleFailureText(failure))));
  }

  Widget? _leading(BuildContext context, {required bool isLive}) {
    if (isLive) {
      return LineIcon(LineIcons.live, size: 20, color: context.palette.accent);
    }
    return canMove ? const LineIcon(LineIcons.drag, size: 20) : null;
  }
}
