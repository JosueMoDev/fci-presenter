import 'package:flutter/widgets.dart';

class TextShade extends StatelessWidget {
  const new({
    required this.isShown,
    required this.screenHeight,
    required this.child,
    super.key,
  });

  static const _color = Color(0x80000000);
  static const double _blurFactor = 0.06;
  static const double _spreadFactor = 0.07;

  final bool isShown;
  final double screenHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) => isShown
      ? DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(screenHeight * _blurFactor),
            boxShadow: [
              BoxShadow(
                color: _color,
                blurRadius: screenHeight * _blurFactor,
                spreadRadius: screenHeight * _spreadFactor,
              ),
            ],
          ),
          child: child,
        )
      : child;
}
