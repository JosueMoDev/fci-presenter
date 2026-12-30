import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/output_style.dart';

class LetterSample extends StatelessWidget {
  const new(
    this.letters, {
    required this.fontSize,
    this.theme = const ProjectionTheme(),
    super.key,
  });

  static const _shadowOffset = Offset(1.5, 1.5);

  final String letters;
  final double fontSize;
  final ProjectionTheme theme;

  @override
  Widget build(BuildContext context) {
    final projected = OutputStyle.text(fontSize, theme);
    return Text(
      letters,
      strutStyle: ChoiceButton.strutOf(context),
      style: TextStyle(
        fontSize: fontSize,
        fontFamily: projected.fontFamily,
        fontFamilyFallback: projected.fontFamilyFallback,
        fontWeight: projected.fontWeight,
        shadows: theme.hasShadow
            ? [Shadow(color: context.palette.mutedText, offset: _shadowOffset)]
            : null,
      ),
    );
  }
}
