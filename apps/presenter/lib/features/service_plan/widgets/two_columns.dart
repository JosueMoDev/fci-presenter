import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/spacing.dart';

class TwoColumns extends StatelessWidget {
  const new({
    required this.left,
    required this.right,
    this.minWidth = 620,
    this.leftFlex = 1,
    this.rightFlex = 1,
    super.key,
  });

  final Widget left;
  final Widget right;
  final double minWidth;
  final int leftFlex;
  final int rightFlex;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, constraints) => constraints.maxWidth >= minWidth
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Spacing.large,
            children: [
              Expanded(flex: leftFlex, child: left),
              Expanded(flex: rightFlex, child: right),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Spacing.large,
            children: [left, right],
          ),
  );
}
