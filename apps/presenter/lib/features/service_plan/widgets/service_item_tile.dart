import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/announcement_kind_style.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/service_item_actions.dart';
import 'package:presenter/features/service_plan/widgets/kind_icon.dart';
import 'package:presenter/features/service_plan/widgets/service_row.dart';
import 'package:presenter/features/songs/song_providers.dart';

class ServiceItemTile extends ConsumerWidget {
  const new({required this.item, required this.index, super.key});

  static const double _numberWidth = 20;

  final ServiceItem item;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = item.content;
    final isLive = ref.watch(
      projectionProvider.select((state) => isLiveIn(state, content.origin)),
    );
    final kind = item.section == ServiceSection.announcements
        ? ref.watch(announcementKindProvider(content.origin.id))
        : null;
    return ServiceRow(
      title: content.title,
      isLive: isLive,
      leading: switch (item.section) {
        ServiceSection.music => SizedBox(
          width: _numberWidth,
          child: Text(
            '${index + 1}',
            style: TextStyle(color: context.palette.mutedText),
          ),
        ),
        _ when kind != null => KindIcon(kind: kind),
        _ => null,
      },
      subtitle: kind?.label,
      note: switch (item.section) {
        ServiceSection.music =>
          ref.watch(songProvider(content.origin.id)).value?.artists.join(', '),
        ServiceSection.announcements => 'Solo este culto',
        ServiceSection.reading ||
        ServiceSection.verses ||
        ServiceSection.files => null,
      },
      content: content,
      onProject: () => unawaited(projectItem(context, content)),
      onRemove: () => removeItem(ref, item, index),
      onOpen: () => unawaited(openItem(context, content)),
    );
  }
}
