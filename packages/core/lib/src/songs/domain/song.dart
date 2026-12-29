import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/shared/projectable_lines.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'song.freezed.dart';

@freezed
abstract class Song with _$Song {
  const factory({
    required String id,
    required String title,
    required String lyrics,
    @Default(<String>[]) List<String> artists,
    @Default(<String>[]) List<String> genres,
    @Default(<String>[]) List<String> topics,
  }) = _Song;

  const new _();

  static const module = 'songs';

  ProjectableContent toProjectable() => ProjectableContent(
    origin: ContentOrigin(module: module, id: id),
    title: title,
    fragments: lineFragments(lyrics),
  );
}
