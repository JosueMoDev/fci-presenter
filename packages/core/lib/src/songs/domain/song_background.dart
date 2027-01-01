import 'package:core/src/projection/domain/background_group.dart';
import 'package:core/src/projection/domain/motion_background.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'song_background.freezed.dart';

@Freezed(fromJson: false, toJson: false)
sealed class SongBackground with _$SongBackground {
  const factory motion(MotionBackground motion, {BackgroundGroup? behind}) =
      SongMotion;

  const factory images(BackgroundGroup group) = SongImages;

  const new _();

  static SongBackground? tryFromJson(Object? json) {
    if (json case {'motion': final motion}) {
      final read = MotionBackground.tryFromJson(motion);
      return read == null
          ? null
          : SongBackground.motion(read, behind: _groupIn(json));
    }
    final images = _groupIn(json);
    return images == null ? null : SongBackground.images(images);
  }

  static BackgroundGroup? _groupIn(Object? json) => switch (json) {
    {'images': final images} => BackgroundGroup.tryFromJson(images, atLeast: 1),
    _ => null,
  };

  BackgroundGroup? get group => switch (this) {
    SongMotion(:final behind) => behind,
    SongImages(:final group) => group,
  };

  List<String> get imageNames => group?.images ?? const [];

  SongBackground renamed(Map<String, String> newNames) => switch (this) {
    SongMotion(:final motion, :final behind) => SongBackground.motion(
      motion,
      behind: behind?.renamed(newNames),
    ),
    SongImages(:final group) => SongBackground.images(group.renamed(newNames)),
  };

  Map<String, Object?> toJson() => {
    if (this case SongMotion(:final motion)) 'motion': motion.toJson(),
    'images': ?group?.toJson(),
  };
}
