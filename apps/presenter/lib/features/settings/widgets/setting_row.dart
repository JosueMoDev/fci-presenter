import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/filled_wrap.dart';
import 'package:presenter/design_system/spacing.dart';

class SettingRow extends StatelessWidget {
  const new({required this.label, required this.children, super.key});

  static const double _labelGap = 6;
  static const double _labelHeight = 19;

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: _labelGap,
    children: [
      SizedBox(
        height: _labelHeight,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: context.palette.mutedText,
              fontSize: 13,
              letterSpacing: 0,
            ),
          ),
        ),
      ),
      FilledWrap(spacing: Spacing.small, children: children),
    ],
  );
}
