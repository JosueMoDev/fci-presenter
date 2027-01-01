import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/files/slideshow_notifier.dart';
import 'package:presenter/features/files/widgets/slideshow_button.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';

class ApartNotice extends ConsumerWidget {
  const new({required this.output, required this.projection, super.key});

  static const double _controlSize = 30;

  final Output output;
  final ProjectionState projection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = projection.liveContent;
    final fragment = projection.liveFragment;
    if (content == null || fragment == null) return const SizedBox.shrink();
    final apart = ref.read(apartOutputsProvider.notifier);
    final fragments = content.fragments;
    final slideshow = ref.watch(
      slideshowProvider.select((slideshows) => slideshows[output.id]),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.accentSurface,
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.small,
                  vertical: 4,
                ),
                child: Text(
                  'Aparte: ${content.title}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (slideshow != null)
              SizedBox.square(
                dimension: _controlSize,
                child: SlideshowButton(
                  isRunning: slideshow,
                  origin: content.origin,
                  detail: 'en ${output.name}',
                  iconSize: 18,
                  onPressed: () =>
                      ref.read(slideshowProvider.notifier).toggle(output.id),
                ),
              ),
            if (fragments.length > 1) ...[
              _button(
                LineIcons.up,
                'Anterior en ${output.name}',
                fragment == fragments.first
                    ? null
                    : () => apart.previous(output.id),
              ),
              _button(
                LineIcons.down,
                'Siguiente en ${output.name}',
                fragment == fragments.last ? null : () => apart.next(output.id),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _button(LineIcons icon, String tooltip, VoidCallback? onPressed) =>
      SizedBox.square(
        dimension: _controlSize,
        child: IconButton(
          tooltip: tooltip,
          padding: EdgeInsets.zero,
          onPressed: onPressed,
          icon: LineIcon(icon, size: 18),
        ),
      );
}
