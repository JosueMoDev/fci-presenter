import 'package:core/src/projection/domain/background_motion.dart';
import 'package:core/src/projection/domain/tempo.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'motion_background.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class MotionBackground with _$MotionBackground {
  const factory({required BackgroundMotion motion, required Tempo tempo}) =
      _MotionBackground;

  const new _();

  static MotionBackground? tryFromJson(Object? json) {
    if (json case {'motion': final String name, 'tempo': final tempo}) {
      final motion = BackgroundMotion.values.asNameMap()[name];
      final read = Tempo.tryFromJson(tempo);
      if (motion == null || read == null) return null;
      return MotionBackground(motion: motion, tempo: read);
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'motion': motion.name,
    'tempo': tempo.toJson(),
  };
}
