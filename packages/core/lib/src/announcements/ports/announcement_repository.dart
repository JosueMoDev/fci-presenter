import 'package:core/src/announcements/domain/announcement.dart';

abstract interface class AnnouncementRepository {
  Stream<List<Announcement>> watchAll();

  Future<Announcement?> find(String id);

  Future<void> save(Announcement announcement);

  Future<void> delete(String id);
}
