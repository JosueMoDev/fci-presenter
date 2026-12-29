import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

class ProjectionControls extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projection = ref.read(projectionProvider.notifier);
    final mode = ref.watch(projectionProvider.select((state) => state.mode));
    final pendingNumber = ref.watch(pendingLineNumberProvider);

    return Wrap(
      spacing: Spacing.small,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _modeButton(
          projection,
          mode: ProjectionMode.black,
          currentMode: mode,
          icon: Icons.crop_square,
          label: 'Pantalla negra',
        ),
        _modeButton(
          projection,
          mode: ProjectionMode.textHidden,
          currentMode: mode,
          icon: Icons.image_outlined,
          label: 'Solo fondo',
          shortcut: 'T',
        ),
        IconButton(
          tooltip: 'Anterior',
          onPressed: projection.previous,
          icon: const Icon(Icons.keyboard_arrow_up),
        ),
        IconButton(
          tooltip: 'Siguiente',
          onPressed: projection.next,
          icon: const Icon(Icons.keyboard_arrow_down),
        ),
        if (pendingNumber != null)
          Text(
            'Línea $pendingNumber… Enter para proyectar',
            key: const ValueKey('pending-line-number'),
          ),
      ],
    );
  }

  Widget _modeButton(
    ProjectionNotifier projection, {
    required ProjectionMode mode,
    required ProjectionMode currentMode,
    required IconData icon,
    required String label,
    String? shortcut,
  }) {
    final isActive = mode == currentMode;
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        backgroundColor: isActive ? AppColors.accentSurface : AppColors.raised,
        side: BorderSide(color: isActive ? AppColors.accent : AppColors.border),
      ),
      onPressed: () => projection.toggleMode(mode),
      icon: Icon(icon),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Spacing.small,
        children: [
          Text(label),
          if (shortcut != null)
            Text(shortcut, style: const TextStyle(color: AppColors.mutedText)),
        ],
      ),
    );
  }
}
