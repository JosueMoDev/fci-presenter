import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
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
          context,
          projection,
          mode: ProjectionMode.black,
          currentMode: mode,
          icon: LineIcons.square,
          label: 'Pantalla negra',
        ),
        _modeButton(
          context,
          projection,
          mode: ProjectionMode.textHidden,
          currentMode: mode,
          icon: LineIcons.image,
          label: 'Solo fondo',
          shortcut: 'T',
        ),
        IconButton(
          tooltip: 'Anterior',
          onPressed: projection.previous,
          icon: const LineIcon(LineIcons.up),
        ),
        IconButton(
          tooltip: 'Siguiente',
          onPressed: projection.next,
          icon: const LineIcon(LineIcons.down),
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
    BuildContext context,
    ProjectionNotifier projection, {
    required ProjectionMode mode,
    required ProjectionMode currentMode,
    required LineIcons icon,
    required String label,
    String? shortcut,
  }) {
    final isActive = mode == currentMode;
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        backgroundColor: isActive
            ? context.palette.accentSurface
            : context.palette.raised,
        side: BorderSide(
          color: isActive ? context.palette.accent : context.palette.border,
        ),
      ),
      onPressed: () => projection.toggleMode(mode),
      icon: LineIcon(icon),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Spacing.small,
        children: [
          Text(label),
          if (shortcut != null)
            Text(shortcut, style: TextStyle(color: context.palette.mutedText)),
        ],
      ),
    );
  }
}
