import 'package:core/src/projection/domain/background_pace.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'background_group.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class BackgroundGroup with _$BackgroundGroup {
  const factory({
    required List<String> images,
    @Default(BackgroundPace.oneMinute) BackgroundPace pace,
  }) = _BackgroundGroup;

  const new _();

  static const minImages = 2;

  static BackgroundGroup? tryFromJson(Object? json, {int atLeast = minImages}) {
    if (json case {'images': final List<Object?> names, 'pace': final pace}) {
      final images = names.whereType<String>().toList();
      if (images.length < atLeast) return null;
      return BackgroundGroup(
        images: images,
        pace:
            BackgroundPace.values.asNameMap()[pace] ?? BackgroundPace.oneMinute,
      );
    }
    return null;
  }

  BackgroundGroup renamed(Map<String, String> newNames) =>
      copyWith(images: [for (final name in images) newNames[name] ?? name]);

  Map<String, Object?> toJson() => {'images': images, 'pace': pace.name};
}
