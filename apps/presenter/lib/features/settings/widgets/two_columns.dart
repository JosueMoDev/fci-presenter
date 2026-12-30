import 'package:material_ui/material_ui.dart';

class TwoColumns extends StatelessWidget {
  const new({required this.left, required this.right, super.key});

  static const double gap = 18;
  static const double rowGap = 11;
  static const double _minWindowWidth = 1200;

  static bool fitIn(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= _minWindowWidth;

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => fitIn(context)
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            Expanded(child: left),
            Expanded(child: right),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: rowGap,
          children: [left, right],
        );
}
