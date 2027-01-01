import 'dart:ui';

abstract class AnimationScene {
  const new();

  void paint(Canvas canvas, Size size, double seconds);
}
