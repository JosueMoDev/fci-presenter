import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/files/slideshow_notifier.dart';
import 'package:presenter/features/files/widgets/slideshow_button.dart';
import 'package:presenter/features/projection/clear_screen.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

class ProjectionControls extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projection = ref.read(projectionProvider.notifier);
    final isTextHidden = ref.watch(
      projectionProvider.select(
        (state) => state.mode == ProjectionMode.textHidden,
      ),
    );
    final slideshow = ref.watch(slideshowProvider.select(generalSlideshowOf));
    final pendingNumber = ref.watch(pendingLineNumberProvider);

    return Wrap(
      spacing: Spacing.small,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _button(
          context,
          icon: LineIcons.eraser,
          label: 'Limpiar',
          shortcut: '⌘ ⌫',
          onPressed: () => clearScreen(ref),
        ),
        _button(
          context,
          icon: LineIcons.image,
          label: 'Solo fondo',
          shortcut: '⌥ ⌫',
          isActive: isTextHidden,
          onPressed: () => projection.toggleMode(ProjectionMode.textHidden),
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
        if (slideshow != null)
          SlideshowButton(
            isRunning: slideshow,
            origin: ref.watch(
              projectionProvider.select((state) => state.liveContent?.origin),
            ),
            onPressed: ref.read(slideshowProvider.notifier).toggle,
          ),
        if (pendingNumber != null)
          Text(
            'Línea $pendingNumber… Enter para proyectar',
            key: const ValueKey('pending-line-number'),
          ),
      ],
    );
  }

  Widget _button(
    BuildContext context, {
    required LineIcons icon,
    required String label,
    required String shortcut,
    required VoidCallback onPressed,
    bool isActive = false,
  }) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      backgroundColor: isActive
          ? context.palette.accentSurface
          : context.palette.raised,
      side: BorderSide(
        color: isActive ? context.palette.accent : context.palette.border,
      ),
    ),
    onPressed: onPressed,
    icon: LineIcon(icon),
    label: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Spacing.small,
      children: [
        Text(label),
        Text(shortcut, style: TextStyle(color: context.palette.mutedText)),
      ],
    ),
  );
}
