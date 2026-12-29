import 'package:core/src/announcements/domain/announcement.dart';
import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/songs/domain/song.dart';

enum ServiceSection {
  welcome,
  music,
  verses,
  announcements;

  static ServiceSection of(ContentOrigin origin) => switch (origin.module) {
    Song.module => music,
    Announcement.module => announcements,
    _ => verses,
  };
}
