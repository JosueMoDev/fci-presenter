import 'package:core/core.dart';

ContentOrigin? liveSongIn(ProjectionState projection) {
  final origin = projection.liveContent?.origin;
  return origin?.module == Song.module ? origin : null;
}
