import 'package:core/src/announcements/domain/announcement_kind.dart';
import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/shared/projectable_lines.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'announcement.freezed.dart';

@freezed
abstract class Announcement with _$Announcement {
  const factory({
    required String id,
    required String title,
    required String text,
    DateTime? expiresOn,
    @Default(AnnouncementKind.notice) AnnouncementKind kind,
  }) = _Announcement;

  const new _();

  static const module = 'announcements';

  bool isExpired(DateTime now) {
    final lastDay = expiresOn;
    if (lastDay == null) return false;
    return DateTime(now.year, now.month, now.day).isAfter(lastDay);
  }

  ProjectableContent toProjectable() => ProjectableContent(
    origin: ContentOrigin(module: module, id: id),
    title: title,
    fragments: lineFragments(text),
    animation: kind.animation,
  );
}
