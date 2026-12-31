import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/service_item_tile.dart';

class ServiceItemList extends ConsumerWidget {
  const new({required this.section, super.key});

  final ServiceSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(servicePlanProvider).plan.itemsIn(section);
    return CustomScrollView(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverReorderableList(
          itemCount: items.length,
          onReorderItem: (from, to) =>
              ref.read(servicePlanProvider.notifier).move(section, from, to),
          itemBuilder: (_, index) => Padding(
            key: ValueKey('drag-${section.name}-$index'),
            padding: const EdgeInsets.only(bottom: Spacing.small),
            child: ReorderableDragStartListener(
              index: index,
              enabled: items.length > 1,
              child: MarkFrame(
                id: items[index].content.origin,
                child: ServiceItemTile(
                  key: ValueKey('plan-${section.name}-$index'),
                  item: items[index],
                  index: index,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
