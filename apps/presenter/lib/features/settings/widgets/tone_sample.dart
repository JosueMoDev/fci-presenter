import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/output_style.dart';

class ToneSample extends StatelessWidget {
  const new(this.tone, {super.key});

  static const double _size = 14;

  final TextTone tone;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: OutputStyle.colorOf(tone),
        border: Border.all(color: context.palette.mutedText),
      ),
    ),
  );
}
