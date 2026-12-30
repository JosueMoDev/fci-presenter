import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';

class BackgroundPicker extends ConsumerWidget {
  const new({super.key});

  static const _swatchSize = Size(56, 38);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(outputBackgroundProvider);
    return PanelCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.medium),
        child: Wrap(
          spacing: Spacing.small,
          runSpacing: Spacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const LineIcon(LineIcons.image, color: AppColors.mutedText),
            const Text('Fondo de proyección'),
            const SizedBox(width: Spacing.medium),
            for (final style in OutputBackgroundStyle.values)
              Tooltip(
                message: style.label,
                child: InkWell(
                  onTap: () =>
                      ref.read(outputBackgroundProvider.notifier).select(style),
                  child: Container(
                    width: _swatchSize.width,
                    height: _swatchSize.height,
                    decoration: BoxDecoration(
                      gradient: style.gradient,
                      borderRadius: BorderRadius.circular(Spacing.small),
                      border: Border.all(
                        width: 2,
                        color: style == selected
                            ? AppColors.accent
                            : AppColors.border,
                      ),
                    ),
                    child: style == selected
                        ? const LineIcon(LineIcons.check, size: 18)
                        : null,
                  ),
                ),
              ),
            Text(
              selected.label,
              style: const TextStyle(color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
