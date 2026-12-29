import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/line_count_label.dart';
import 'package:presenter/design_system/spacing.dart';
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
      projectionProvider.select(
        (state) => state.liveContent?.origin == content.origin,
      ),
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
              color: isLive ? AppColors.accent : Colors.transparent,
            ),
          ),
          selected: isLive,
          selectedColor: AppColors.text,
          selectedTileColor: AppColors.accentSurface,
          leading: _leading(isLive: isLive),
          title: Text(
            content.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(lineCountLabel(content.fragments.length)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.section == ServiceSection.announcements)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Usar como bienvenida',
                  icon: const Icon(Icons.waving_hand_outlined, size: 18),
                  onPressed: () => service.useAsWelcome(index),
                ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Quitar del servicio',
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => service.removeAt(item.section, index),
              ),
            ],
          ),
          onTap: () => ref.read(openContentProvider.notifier).open(content),
        ),
      ),
    );
  }

  Widget? _leading({required bool isLive}) {
    if (isLive) {
      return const Icon(Icons.sensors, size: 20, color: AppColors.accent);
    }
    return canMove ? const Icon(Icons.drag_indicator, size: 20) : null;
  }
}
