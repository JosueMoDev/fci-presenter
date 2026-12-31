import 'package:core/src/announcements/domain/announcement.dart';
import 'package:core/src/files/domain/service_file.dart';
import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/songs/domain/song.dart';

enum ServiceSection {
  reading,
  music,
  verses,
  announcements,
  files;

  static ServiceSection of(ContentOrigin origin) => switch (origin.module) {
    Song.module => music,
    Announcement.module => announcements,
    ServiceFile.module => files,
    _ => verses,
  };
}
