import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/line_count_label.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

class LibraryTile extends ConsumerWidget {
  const new({required this.content, required this.icon, super.key});

  final ProjectableContent content;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOpen = ref.watch(openContentProvider)?.origin == content.origin;
    final firstFragment = content.fragments.firstOrNull;

    return ListTile(
      key: ValueKey('open-${content.origin.id}'),
      horizontalTitleGap: Spacing.small,
      contentPadding: const EdgeInsets.only(left: Spacing.small),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
        side: BorderSide(color: isOpen ? AppColors.accent : Colors.transparent),
      ),
      selected: isOpen,
      selectedColor: AppColors.text,
      selectedTileColor: AppColors.accentSurface,
      leading: Icon(icon, color: AppColors.accent),
      title: Text(content.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(lineCountLabel(content.fragments.length)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (content.origin.module == 'announcements' && firstFragment != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Proyectar',
              icon: const Icon(Icons.sensors, size: 20),
              onPressed: () {
                ref.read(openContentProvider.notifier).open(content);
                ref
                    .read(projectionProvider.notifier)
                    .project(content, firstFragment);
              },
            ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Agregar a la reunión',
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
