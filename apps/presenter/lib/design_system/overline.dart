import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';

class Overline extends StatelessWidget {
  const new(this.text, {this.color, super.key});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      color: color ?? context.palette.mutedText,
      fontSize: 11,
      letterSpacing: 1.4,
    ),
  );
}
