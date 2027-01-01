import 'package:core/src/projection/domain/background_group.dart';
import 'package:core/src/projection/domain/motion_background.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'song_background.freezed.dart';

@Freezed(fromJson: false, toJson: false)
sealed class SongBackground with _$SongBackground {
  const factory motion(MotionBackground motion) = SongMotion;

  const factory images(BackgroundGroup group) = SongImages;

  const new _();

  static SongBackground? tryFromJson(Object? json) {
    if (json case {'motion': final motion}) {
      final read = MotionBackground.tryFromJson(motion);
      return read == null ? null : SongBackground.motion(read);
    }
    if (json case {'images': final images}) {
      final read = BackgroundGroup.tryFromJson(images, atLeast: 1);
      return read == null ? null : SongBackground.images(read);
    }
    return null;
  }

  List<String> get imageNames => switch (this) {
    SongMotion() => const [],
    SongImages(:final group) => group.images,
  };

  SongBackground renamed(Map<String, String> newNames) => switch (this) {
    SongMotion() => this,
    SongImages(:final group) => SongBackground.images(group.renamed(newNames)),
  };

  Map<String, Object?> toJson() => switch (this) {
    SongMotion(:final motion) => {'motion': motion.toJson()},
    SongImages(:final group) => {'images': group.toJson()},
  };
}
