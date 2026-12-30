import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/service_item_list.dart';
import 'package:presenter/features/service_plan/widgets/song_search.dart';

class MusicStep extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasSongs = ref.watch(
      servicePlanProvider.select(
        (state) => state.plan.isReady(ServiceStep.music),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SongSearch(),
        if (hasSongs) ...[
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: Spacing.small),
            child: Text(
              'En este servicio',
              style: TextStyle(fontSize: 13, color: context.palette.mutedText),
            ),
          ),
          const ServiceItemList(section: ServiceSection.music),
        ],
      ],
    );
  }
}
