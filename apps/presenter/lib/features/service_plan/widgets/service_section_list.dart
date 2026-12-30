import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/service_item_tile.dart';

class ServiceSectionList extends ConsumerWidget {
  const new({required this.section, super.key});

  final ServiceSection section;

  String get _label => switch (section) {
    ServiceSection.welcome => 'Bienvenida',
    ServiceSection.music => 'Música',
    ServiceSection.verses => 'Versículos',
    ServiceSection.announcements => 'Anuncios',
  };

  String get _emptyMessage => switch (section) {
    ServiceSection.welcome =>
      'Agrega un anuncio y márcalo como bienvenida con la mano.',
    ServiceSection.music => 'Sin canciones',
    ServiceSection.verses => 'Sin versículos',
    ServiceSection.announcements => 'Sin anuncios',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(servicePlanProvider).plan.itemsIn(section);
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(Spacing.small),
          sliver: SliverToBoxAdapter(child: Overline(_label)),
        ),
        if (items.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.small),
            sliver: SliverToBoxAdapter(
              child: Text(
                _emptyMessage,
                style: TextStyle(color: context.palette.mutedText),
              ),
            ),
          )
        else
          SliverReorderableList(
            itemCount: items.length,
            onReorderItem: (from, to) =>
                ref.read(servicePlanProvider.notifier).move(section, from, to),
            itemBuilder: (_, index) => ServiceItemTile(
              key: ValueKey('plan-${section.name}-$index'),
              item: items[index],
              index: index,
              canMove: items.length > 1,
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: Spacing.medium)),
      ],
    );
  }
}
