import 'package:flutter/widgets.dart';

class SideBySide extends StatelessWidget {
  const new({
    required this.fixedChild,
    required this.fixedWidth,
    required this.child,
    this.isFixedFirst = true,
    this.spacing = 20,
    super.key,
  });

  static const double _minWidth = 620;

  final Widget fixedChild;
  final double fixedWidth;
  final Widget child;
  final bool isFixedFirst;
  final double spacing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, constraints) {
      final isWide = constraints.maxWidth >= _minWidth;
      final fixed = SizedBox(width: fixedWidth, child: fixedChild);
      final flexible = isWide ? Expanded(child: child) : child;
      return Flex(
        direction: isWide ? Axis.horizontal : Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing,
        children: isFixedFirst ? [fixed, flexible] : [flexible, fixed],
      );
    },
  );
}
