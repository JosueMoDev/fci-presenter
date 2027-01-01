import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/marking/markable_list.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/markable_items.dart';
import 'package:presenter/features/service_plan/play_item.dart';
import 'package:presenter/features/service_plan/project_to.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/visitors_open_notifier.dart';
import 'package:presenter/features/service_plan/widgets/announcement_form.dart';
import 'package:presenter/features/service_plan/widgets/announcement_icon.dart';
import 'package:presenter/features/service_plan/widgets/service_item_list.dart';
import 'package:presenter/features/service_plan/widgets/service_row.dart';
import 'package:presenter/features/service_plan/widgets/visitors_card.dart';

class AnnouncementsStep extends ConsumerWidget {
  const new({required this.firstFieldFocus, super.key});

  final FocusNode firstFieldFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offering = offeringAnnouncement.toProjectable();
    final visitors = ref
        .watch(servicePlanProvider.select((state) => state.plan.visitors))
        .toProjectable();
    final details = ref.read(visitorsOpenProvider.notifier);
    final hasNames = visitors.fragments.isNotEmpty;
    return MarkableList(
      items: [
        Markable(
          id: offering.origin,
          onProject: () =>
              unawaited(playOrStop(context, offering, stopsWhenLive: true)),
          onProjectTo: () => unawaited(chooseAndProject(context, offering)),
        ),
        Markable(
          id: visitors.origin,
          onOpen: details.toggle,
          onProject: hasNames
              ? () => unawaited(
                  playOrStop(context, visitors, stopsWhenLive: true),
                )
              : details.open,
          onProjectTo: hasNames
              ? () => unawaited(chooseAndProject(context, visitors))
              : details.open,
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
              note: 'Siempre',
              leading: const AnnouncementIcon.offering(),
              isLive: ref.watch(
                projectionProvider.select(
                  (state) => isLiveIn(state, offering.origin),
                ),
              ),
              content: offering,
            ),
          ),
          const SizedBox(height: Spacing.small),
          MarkFrame(id: visitors.origin, child: const VisitorsCard()),
          const SizedBox(height: Spacing.small),
          const ServiceItemList(section: ServiceSection.announcements),
        ],
      ),
    );
  }
}
