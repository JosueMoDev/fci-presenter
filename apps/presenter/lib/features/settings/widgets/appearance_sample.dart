import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';

class AppearanceSample extends StatelessWidget {
  new(this.appearance)
    : super(key: ValueKey('appearance-sample-${appearance.name}'));

  static const double _size = 14;
  static const double _radius = 4;
  static const _light = Color(0xFFFFFFFF);
  static const _dark = Color(0xFF17181C);

  final Appearance appearance;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: context.palette.mutedText),
        gradient: LinearGradient(
          stops: const [0.5, 0.5],
          colors: switch (appearance) {
            Appearance.system => const [_light, _dark],
            Appearance.light => const [_light, _light],
            Appearance.dark => const [_dark, _dark],
          },
        ),
      ),
    ),
  );
}
