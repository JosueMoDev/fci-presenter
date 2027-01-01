import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class SampleCard extends StatelessWidget {
  const new({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.sample,
    this.autofocus = false,
    super.key,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget sample;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = isSelected ? palette.accent : palette.text;
    return Material(
      color: isSelected ? palette.accentSurface : palette.raised,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
        side: BorderSide(
          width: 2,
          color: isSelected ? palette.accent : palette.border,
        ),
      ),
      child: MergeSemantics(
        child: Semantics(
          selected: isSelected,
          inMutuallyExclusiveGroup: true,
          child: InkWell(
            autofocus: autofocus,
            onTap: onTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                sample,
                Padding(
                  padding: const EdgeInsets.all(Spacing.small),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (isSelected)
                        LineIcon(LineIcons.check, size: 18, color: color),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
