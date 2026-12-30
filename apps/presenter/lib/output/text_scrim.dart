import 'package:flutter/widgets.dart';

class TextScrim extends StatelessWidget {
  const new({super.key});

  static const _edge = Color(0xA6000000);
  static const _center = Color(0xC2000000);

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_edge, _center, _edge],
      ),
    ),
    child: SizedBox.expand(),
  );
}
