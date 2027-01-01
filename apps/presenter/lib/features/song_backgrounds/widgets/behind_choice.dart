import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/spacing.dart';

class BehindChoice extends StatelessWidget {
  const new({
    required this.imageCount,
    required this.onGeneral,
    required this.onImages,
    super.key,
  });

  final int imageCount;
  final VoidCallback onGeneral;
  final VoidCallback onImages;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Spacing.small,
    runSpacing: Spacing.small,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const Text('Detrás'),
      ChoiceButton(
        key: const ValueKey('behind-general'),
        label: 'Fondo general',
        isSelected: imageCount == 0,
        onPressed: onGeneral,
      ),
      ChoiceButton(
        key: const ValueKey('behind-images'),
        label: switch (imageCount) {
          0 => 'Elegir imágenes',
          1 => '1 imagen',
          final count => '$count imágenes',
        },
        isSelected: imageCount > 0,
        onPressed: onImages,
      ),
    ],
  );
}
