import 'package:core/src/announcements/domain/announcement.dart';
import 'package:core/src/announcements/domain/announcement_kind.dart';
import 'package:core/src/announcements/ports/announcement_repository.dart';
import 'package:core/src/shared/new_id.dart';
import 'package:core/src/shared/projectable_lines.dart';
import 'package:core/src/shared/result.dart';
import 'package:core/src/shared/save_failure.dart';

class SaveAnnouncement {
  const new(this._repository);

  final AnnouncementRepository _repository;

  Future<Result<Announcement, SaveFailure>> call({
    required String title,
    required String text,
    String? id,
    DateTime? expiresOn,
    AnnouncementKind kind = AnnouncementKind.notice,
  }) async {
    if (title.trim().isEmpty) return const Failure(SaveFailure.missingTitle);
    if (projectableLines(text).isEmpty) {
      return const Failure(SaveFailure.missingText);
    }
    final announcement = Announcement(
      id: id ?? newId(),
      title: title.trim(),
      text: text.trim(),
      expiresOn: expiresOn,
      kind: kind,
    );
    try {
      await _repository.save(announcement);
    } on Exception {
      return const Failure(SaveFailure.storage);
    }
    return Success(announcement);
  }
}
