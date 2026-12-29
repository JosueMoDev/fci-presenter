import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';

class Overline extends StatelessWidget {
  const new(this.text, {this.color = AppColors.mutedText, super.key});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(color: color, fontSize: 11, letterSpacing: 1.4),
  );
}
