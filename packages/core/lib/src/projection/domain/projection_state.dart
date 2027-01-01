import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/projection/domain/projection_mode.dart';
import 'package:core/src/projection/domain/projection_state_json.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'projection_state.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class ProjectionState with _$ProjectionState {
  const factory({
    ProjectableContent? liveContent,
    Fragment? liveFragment,
    @Default(ProjectionMode.normal) ProjectionMode mode,
  }) = _ProjectionState;

  const new _();

  factory fromJson(Map<String, Object?> json) {
    return projectionStateFromJson(json);
  }

  bool get coversBackground =>
      mode == ProjectionMode.normal &&
      (liveFragment?.picture != null || liveFragment?.video != null);

  Map<String, Object?> toJson() => projectionStateToJson(this);
}
