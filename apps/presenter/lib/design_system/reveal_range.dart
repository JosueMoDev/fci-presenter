import 'package:flutter/widgets.dart';

void revealRange(ScrollController controller, double top, double bottom) {
  if (!controller.hasClients) return;
  final position = controller.position;
  final lowest = bottom - position.viewportDimension;
  final target = switch (position.pixels) {
    final pixels when pixels > top => top,
    final pixels when pixels < lowest => lowest,
    final pixels => pixels,
  };
  controller.jumpTo(target.clamp(0, position.maxScrollExtent));
}
