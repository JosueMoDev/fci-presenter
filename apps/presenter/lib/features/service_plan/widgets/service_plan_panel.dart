import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/line_count_label.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

class ServicePlanPanel extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(servicePlanProvider);
    final plan = ref.read(servicePlanProvider.notifier);

    return PanelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(Spacing.medium),
            child: Text(
              'Mi reunión',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(Spacing.medium),
            child: Overline('Orden del culto · ${items.length}'),
          ),
          Expanded(
            child: items.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(Spacing.medium),
                    child: Text(
                      'Agrega canciones o anuncios con el botón + '
                      'de la biblioteca.',
                      style: TextStyle(color: AppColors.mutedText),
                    ),
                  )
                : ReorderableListView.builder(
                    primary: false,
                    buildDefaultDragHandles: false,
                    padding: const EdgeInsets.all(Spacing.small),
                    itemCount: items.length,
                    onReorderItem: plan.move,
                    itemBuilder: (context, index) =>
                        _PlanItem(key: ValueKey('plan-$index'), index: index),
                  ),
          ),
        ],
      ),
    );
  }
}

class _PlanItem extends ConsumerWidget {
  const new({required this.index, super.key});

  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(servicePlanProvider)[index];
    final isLive = ref.watch(
      projectionProvider.select(
        (state) => state.liveContent?.origin == content.origin,
      ),
    );
    final section = LibrarySection.ofModule(content.origin.module);

    return ListTile(
      contentPadding: const EdgeInsets.only(left: Spacing.small),
      horizontalTitleGap: Spacing.small,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
        side: BorderSide(color: isLive ? AppColors.accent : Colors.transparent),
      ),
      selected: isLive,
      selectedColor: AppColors.text,
      selectedTileColor: AppColors.accentSurface,
      leading: isLive
          ? const Icon(Icons.sensors, size: 20, color: AppColors.accent)
          : Text('${index + 1}'),
      title: Text(content.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${section.label} · ${lineCountLabel(content.fragments.length)}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Quitar de la reunión',
            icon: const Icon(Icons.close, size: 18),
            onPressed: () =>
                ref.read(servicePlanProvider.notifier).removeAt(index),
          ),
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.all(Spacing.small),
              child: Icon(Icons.drag_indicator, size: 20),
            ),
          ),
        ],
      ),
      onTap: () => ref.read(openContentProvider.notifier).open(content),
    );
  }
}
