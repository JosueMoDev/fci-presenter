import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';

class ChoiceButton extends StatelessWidget {
  const new({
    required this.label,
    required this.isSelected,
    required this.onPressed,
    this.sample,
    this.height = Spacing.controlHeight,
    super.key,
  });

  static const double _horizontalPadding = 12;
  static const double _fontSize = 13;
  static const double _selectedBorderWidth = 2;

  static StrutStyle strutOf(BuildContext context) => StrutStyle(
    fontFamily: Theme.of(context).textTheme.labelLarge?.fontFamily,
    fontSize: _fontSize,
    height: 1.2,
    forceStrutHeight: true,
  );

  final String label;
  final bool isSelected;
  final VoidCallback onPressed;
  final Widget? sample;
  final double height;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      selected: isSelected,
      child: OutlinedButton(
        style: _styleFor(context),
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Spacing.small,
          children: [
            if (sample case final sample?) ExcludeSemantics(child: sample),
            Flexible(
              child: Text(
                label,
                strutStyle: strutOf(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  ButtonStyle _styleFor(BuildContext context) => OutlinedButton.styleFrom(
    minimumSize: Size(0, height),
    padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
    textStyle: Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontSize: _fontSize, fontWeight: FontWeight.w500),
    backgroundColor: isSelected
        ? context.palette.accentSurface
        : context.palette.raised,
    foregroundColor: context.palette.text,
    side: BorderSide(
      color: isSelected ? context.palette.accent : context.palette.border,
      width: isSelected ? _selectedBorderWidth : 1,
    ),
  );
}
