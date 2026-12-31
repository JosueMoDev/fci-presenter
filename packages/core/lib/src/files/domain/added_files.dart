import 'package:core/src/files/domain/file_failure.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'added_files.freezed.dart';

@freezed
abstract class RejectedFile with _$RejectedFile {
  const factory({required String name, required FileFailure reason}) =
      _RejectedFile;
}

@freezed
abstract class UnplayableVideo with _$UnplayableVideo {
  const factory({
    required String name,
    required String file,
    required bool canConvert,
  }) = _UnplayableVideo;
}

@freezed
abstract class AddedFiles with _$AddedFiles {
  const factory({
    @Default(<ProjectableContent>[]) List<ProjectableContent> contents,
    @Default(<RejectedFile>[]) List<RejectedFile> rejected,
    @Default(<UnplayableVideo>[]) List<UnplayableVideo> unplayable,
  }) = _AddedFiles;
}
