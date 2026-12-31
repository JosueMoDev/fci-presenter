import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/marking/markable_list.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/announcement_kind_style.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/markable_items.dart';
import 'package:presenter/features/service_plan/project_to.dart';
import 'package:presenter/features/service_plan/service_item_actions.dart';
import 'package:presenter/features/service_plan/widgets/announcement_form.dart';
import 'package:presenter/features/service_plan/widgets/kind_icon.dart';
import 'package:presenter/features/service_plan/widgets/service_item_list.dart';
import 'package:presenter/features/service_plan/widgets/service_row.dart';

class AnnouncementsStep extends ConsumerWidget {
  const new({required this.firstFieldFocus, super.key});

  final FocusNode firstFieldFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offering = offeringAnnouncement.toProjectable();
    return MarkableList(
      items: [
        Markable(
          id: offering.origin,
          onProject: () => unawaited(projectItem(context, offering)),
          onProjectTo: () => unawaited(chooseAndProject(context, offering)),
        ),
        ...markableItems(context, ref, ServiceSection.announcements),
      ],
      builder: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnnouncementForm(focusNode: firstFieldFocus),
          const SizedBox(height: 18),
          MarkFrame(
            id: offering.origin,
            child: ServiceRow(
              key: const ValueKey('plan-offering'),
              title: offering.title,
              subtitle: offeringAnnouncement.kind.label,
              note: 'Siempre',
              leading: KindIcon(kind: offeringAnnouncement.kind),
              isLive: ref.watch(
                projectionProvider.select(
                  (state) => isLiveIn(state, offering.origin),
                ),
              ),
              onProject: () => unawaited(projectItem(context, offering)),
              content: offering,
            ),
          ),
          const SizedBox(height: Spacing.small),
          const ServiceItemList(section: ServiceSection.announcements),
        ],
      ),
    );
  }
}
