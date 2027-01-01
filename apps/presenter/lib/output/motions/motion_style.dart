import 'package:core/core.dart';
import 'package:presenter/output/motions/bars_scene.dart';
import 'package:presenter/output/motions/circle_scene.dart';
import 'package:presenter/output/motions/mirror_scene.dart';
import 'package:presenter/output/motions/motion_scene.dart';
import 'package:presenter/output/motions/wave_scene.dart';

extension MotionStyle on BackgroundMotion {
  String get label => switch (this) {
    BackgroundMotion.bars => 'Barras',
    BackgroundMotion.wave => 'Onda',
    BackgroundMotion.circle => 'Círculo',
    BackgroundMotion.mirror => 'Espejo',
  };

  MotionScene get scene => switch (this) {
    BackgroundMotion.bars => const BarsScene(),
    BackgroundMotion.wave => const WaveScene(),
    BackgroundMotion.circle => const CircleScene(),
    BackgroundMotion.mirror => const MirrorScene(),
  };
}
