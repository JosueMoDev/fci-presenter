import 'package:core/src/projection/domain/background_group.dart';
import 'package:core/src/projection/domain/projection_state.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'session.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class Session with _$Session {
  const factory({
    required ProjectionState projection,
    required String background,
    BackgroundGroup? backgroundGroup,
  }) = _Session;

  const new _();

  factory fromJson(Map<String, Object?> json) => switch (json) {
    {
      'projection': final Map<String, Object?> projection,
      'background': final String background,
    } =>
      Session(
        projection: ProjectionState.fromJson(projection),
        background: background,
        backgroundGroup: BackgroundGroup.tryFromJson(json['backgroundGroup']),
      ),
    _ => throw const FormatException('Invalid session'),
  };

  Map<String, Object?> toJson() => {
    'projection': projection.toJson(),
    'background': background,
    'backgroundGroup': ?backgroundGroup?.toJson(),
  };
}
