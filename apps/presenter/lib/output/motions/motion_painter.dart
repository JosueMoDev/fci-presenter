import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:presenter/output/motions/motion_palette.dart';
import 'package:presenter/output/motions/motion_scene.dart';

typedef MotionMoment = ({
  double beat,
  MotionPalette palette,
  MotionScene? leaving,
  double fade,
});

class MotionPainter extends CustomPainter {
  new({required this.scene, required this.moment, this.isOverImage = false})
    : super(repaint: moment);

  final MotionScene scene;
  final ValueListenable<MotionMoment> moment;
  final bool isOverImage;

  @override
  void paint(Canvas canvas, Size size) {
    final (:beat, :palette, :leaving, :fade) = moment.value;
    final area = Offset.zero & size;
    canvas.clipRect(area);
    if (!isOverImage) {
      canvas.drawRect(
        area,
        Paint()..shader = palette.background.createShader(area),
      );
    }
    if (leaving == null) return scene.paint(canvas, size, beat, palette);
    for (final (shown, opacity) in [(leaving, 1 - fade), (scene, fade)]) {
      canvas.saveLayer(area, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
      shown.paint(canvas, size, beat, palette);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(MotionPainter old) =>
      old.scene != scene ||
      old.moment != moment ||
      old.isOverImage != isOverImage;
}
