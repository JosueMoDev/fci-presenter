import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/dashed_box.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class NoOutputs extends StatelessWidget {
  const new({super.key});

  static const double _radius = 16;
  static const double _iconSize = 44;
  static const double _hintWidth = 300;

  @override
  Widget build(BuildContext context) => DashedBox(
    color: context.palette.fieldBorder,
    radius: _radius,
    child: Padding(
      padding: const EdgeInsets.all(Spacing.large),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Spacing.small,
        children: [
          LineIcon(
            LineIcons.screen,
            size: _iconSize,
            color: context.palette.mutedText,
          ),
          const Text(
            'No hay pantallas conectadas',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _hintWidth),
            child: Text(
              'Conecta la TV por cable o por AirPlay y aparecerá aquí sola.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.palette.mutedText),
            ),
          ),
        ],
      ),
    ),
  );
}
