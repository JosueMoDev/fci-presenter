import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_backgrounds.dart';

class OutputBackground extends StatelessWidget {
  const new({this.style = OutputBackgroundStyle.purple, super.key});

  final OutputBackgroundStyle style;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: DecoratedBox(
      decoration: BoxDecoration(gradient: style.gradient),
      child: const SizedBox.expand(),
    ),
  );
}
