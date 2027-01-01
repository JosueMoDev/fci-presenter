import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

class TextScrim extends StatelessWidget {
  const new({this.shade = ImageShade.full, super.key});

  static const _edge = Color(0xA6000000);
  static const _center = Color(0xC2000000);

  final ImageShade shade;

  @override
  Widget build(BuildContext context) {
    final edge = _faded(_edge);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [edge, _faded(_center), edge],
        ),
      ),
      child: const SizedBox.expand(),
    );
  }

  Color _faded(Color color) => color.withValues(alpha: color.a * shade.factor);
}
