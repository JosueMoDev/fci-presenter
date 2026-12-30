import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/assets/widgets/image_gallery_dialog.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/features/themes/widgets/background_swatch.dart';

class BackgroundPicker extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(outputBackgroundProvider);
    final chosen = ref.watch(backgroundImageProvider);
    final image = chosen?.image;
    final label = switch (chosen) {
      (name: _, image: _, isMissing: true) =>
        'No se pudo abrir la imagen. Se usa ${selected.label}.',
      (name: _, image: _, isMissing: false) => 'Imagen',
      null => selected.label,
    };
    return PanelCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.medium),
        child: Wrap(
          spacing: Spacing.small,
          runSpacing: Spacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            LineIcon(LineIcons.image, color: context.palette.mutedText),
            const Text('Fondo de proyección'),
            const SizedBox(width: Spacing.medium),
            for (final style in OutputBackgroundStyle.values)
              BackgroundSwatch(
                tooltip: style.label,
                isSelected: image == null && style == selected,
                onTap: () {
                  ref.read(backgroundImageProvider.notifier).clear();
                  ref.read(outputBackgroundProvider.notifier).select(style);
                },
                gradient: style.gradient,
              ),
            BackgroundSwatch(
              key: const ValueKey('background-image'),
              tooltip: 'Elegir una imagen',
              isSelected: image != null,
              onTap: () => unawaited(showImageGallery(context)),
              child: image == null
                  ? const LineIcon(LineIcons.add, size: 18)
                  : RawImage(image: image, fit: BoxFit.cover),
            ),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.palette.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
