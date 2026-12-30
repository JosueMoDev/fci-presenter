import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/editor/delete_content.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

class LibraryTile extends ConsumerWidget {
  const new({
    required this.content,
    required this.icon,
    required this.subtitle,
    required this.quickTooltip,
    this.quickFragment,
    super.key,
  });

  final ProjectableContent content;
  final IconData icon;
  final String subtitle;
  final String quickTooltip;
  final Fragment? quickFragment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLive = ref.watch(
      projectionProvider.select(
        (state) => state.liveContent?.origin == content.origin,
      ),
    );
    final quickFragment = this.quickFragment;

    return ListTile(
      horizontalTitleGap: Spacing.small,
      contentPadding: const EdgeInsets.only(left: Spacing.small),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
        side: BorderSide(color: isLive ? AppColors.accent : Colors.transparent),
      ),
      selected: isLive,
      selectedColor: AppColors.text,
      selectedTileColor: AppColors.accentSurface,
      leading: Icon(icon, color: AppColors.accent),
      title: Text(content.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (quickFragment != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: quickTooltip,
              icon: const Icon(Icons.sensors, size: 20),
              onPressed: () {
                ref.read(openContentProvider.notifier).open(content);
                ref
                    .read(projectionProvider.notifier)
                    .project(content, quickFragment);
              },
            ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Borrar',
            color: AppColors.mutedText,
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: () => confirmAndDelete(context, content),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Agregar al servicio',
            icon: const Icon(Icons.add, size: 20),
            onPressed: () =>
                ref.read(servicePlanProvider.notifier).add(content),
          ),
        ],
      ),
      onTap: () => ref.read(openContentProvider.notifier).open(content),
    );
  }
}
