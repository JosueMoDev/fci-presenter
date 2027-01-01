import 'package:core/src/projection/domain/command_origin.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/projection/domain/projection_mode.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'projection_command.freezed.dart';

@freezed
sealed class ProjectionCommand with _$ProjectionCommand {
  const factory project({
    required ProjectableContent content,
    required String fragmentId,
    @Default(CommandOrigin.operator) CommandOrigin origin,
  }) = Project;

  const factory replace({
    required ProjectableContent content,
    required String fragmentId,
    @Default(CommandOrigin.operator) CommandOrigin origin,
  }) = Replace;

  const factory next({@Default(CommandOrigin.operator) CommandOrigin origin}) =
      Next;

  const factory previous({
    @Default(CommandOrigin.operator) CommandOrigin origin,
  }) = Previous;

  const factory setMode(
    ProjectionMode mode, {
    @Default(CommandOrigin.operator) CommandOrigin origin,
  }) = SetMode;

  const factory clear({@Default(CommandOrigin.operator) CommandOrigin origin}) =
      Clear;
}
