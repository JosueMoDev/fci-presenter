import 'dart:io';

import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:infrastructure/src/database/library_database.dart';
import 'package:infrastructure/src/repositories/drift_announcement_repository.dart';
import 'package:infrastructure/src/repositories/drift_bible_settings_store.dart';
import 'package:infrastructure/src/repositories/drift_service_plan_repository.dart';
import 'package:infrastructure/src/repositories/drift_session_store.dart';
import 'package:infrastructure/src/repositories/drift_song_repository.dart';

class LibraryStorage {
  new _(this._database)
    : songs = DriftSongRepository(_database),
      announcements = DriftAnnouncementRepository(_database),
      servicePlan = DriftServicePlanRepository(_database),
      session = DriftSessionStore(_database),
      bibleSettings = DriftBibleSettingsStore(_database);

  factory inFile(String path) => LibraryStorage._(
    LibraryDatabase(
      LazyDatabase(() async {
        final file = File(path);
        await file.parent.create(recursive: true);
        return NativeDatabase.createInBackground(file);
      }),
    ),
  );

  factory inMemory() =>
      LibraryStorage._(LibraryDatabase(NativeDatabase.memory()));

  final LibraryDatabase _database;
  final SongRepository songs;
  final AnnouncementRepository announcements;
  final ServicePlanRepository servicePlan;
  final SessionStore session;
  final BibleSettingsStore bibleSettings;

  Future<void> close() => _database.close();
}
