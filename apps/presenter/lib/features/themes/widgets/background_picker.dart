import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/animations/widgets/animation_button.dart';
import 'package:presenter/features/assets/widgets/image_gallery_dialog.dart';
import 'package:presenter/features/themes/background_group_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/features/themes/widgets/background_swatch.dart';

class BackgroundPicker extends ConsumerWidget {
  const new({super.key});

  static const double _minRowWidth = 540;
  static const double _minFullTitleWidth = 600;
  static const double _minIconWidth = 680;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(outputBackgroundProvider);
    final chosen = ref.watch(backgroundImageProvider);
    final image = chosen?.image;
    final group = ref.watch(backgroundGroupProvider);
    final label = switch (chosen) {
      (name: _, image: _, isMissing: true) =>
        'No se pudo abrir la imagen. Se usa ${selected.label}.',
      (name: _, image: _, isMissing: false) =>
        group == null ? 'Imagen' : '${group.images.length} imágenes',
      null => selected.label,
    };
    return PanelCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.medium),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final swatches = _swatches(context, ref, selected, image);
            final width = constraints.maxWidth;
            final isMissing = chosen?.isMissing ?? false;
            final needsTwoRows =
                width < _minRowWidth || (isMissing && width < _minIconWidth);
            return needsTwoRows
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Spacing.small,
                    children: [
                      Row(
                        spacing: Spacing.small,
                        children: [
                          Expanded(child: _title(context, label)),
                          const AnimationButton(),
                        ],
                      ),
                      swatches,
                    ],
                  )
                : Row(
                    spacing: Spacing.small,
                    children: [
                      if (width >= _minIconWidth)
                        LineIcon(
                          LineIcons.image,
                          color: context.palette.mutedText,
                        ),
                      Expanded(
                        child: _title(
                          context,
                          label,
                          isShort: width < _minFullTitleWidth,
                        ),
                      ),
                      swatches,
                      const AnimationButton(),
                    ],
                  );
          },
        ),
      ),
    );
  }

  Widget _title(BuildContext context, String label, {bool isShort = false}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isShort ? 'Fondo' : 'Fondo de proyección',
            semanticsLabel: 'Fondo de proyección',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: context.palette.mutedText),
          ),
        ],
      );

  Widget _swatches(
    BuildContext context,
    WidgetRef ref,
    OutputBackgroundStyle selected,
    ui.Image? image,
  ) => Wrap(
    spacing: Spacing.small,
    runSpacing: Spacing.small,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final style in OutputBackgroundStyle.values)
        BackgroundSwatch(
          tooltip: style.label,
          isSelected: image == null && style == selected,
          onTap: () {
            ref.read(backgroundGroupProvider.notifier).end();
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
    ],
  );
}
