import 'package:core/core.dart';
import 'package:infrastructure/src/database/library_database.dart';
import 'package:infrastructure/src/electron/shell_database.dart';
import 'package:infrastructure/src/electron/shell_request.dart';
import 'package:infrastructure/src/repositories/drift_announcement_repository.dart';
import 'package:infrastructure/src/repositories/drift_service_plan_repository.dart';
import 'package:infrastructure/src/repositories/drift_session_store.dart';
import 'package:infrastructure/src/repositories/drift_settings_store.dart';
import 'package:infrastructure/src/repositories/drift_song_repository.dart';

class ElectronLibrary {
  new(ShellRequest request) : this._(LibraryDatabase(ShellDatabase(request)));

  new _(this._database)
    : songs = DriftSongRepository(_database),
      announcements = DriftAnnouncementRepository(_database),
      servicePlan = DriftServicePlanRepository(_database),
      session = DriftSessionStore(_database),
      settings = DriftSettingsStore(_database);

  final LibraryDatabase _database;
  final SongRepository songs;
  final AnnouncementRepository announcements;
  final ServicePlanRepository servicePlan;
  final SessionStore session;
  final SettingsStore settings;

  Future<void> close() => _database.close();
}
