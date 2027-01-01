import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';

class InsetBox extends StatelessWidget {
  const new({required this.child, super.key});

  static const double _padding = 15;

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.palette.background,
      border: Border.all(color: context.palette.border),
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
    ),
    child: Padding(padding: const EdgeInsets.all(_padding), child: child),
  );
}
