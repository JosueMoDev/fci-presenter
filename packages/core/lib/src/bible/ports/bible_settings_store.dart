import 'package:core/src/bible/domain/bible_settings.dart';

abstract interface class BibleSettingsStore {
  Future<BibleSettings> load();

  Future<void> save(BibleSettings settings);
}
