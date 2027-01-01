import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/song_backgrounds/song_backgrounds_notifier.dart';
import 'package:presenter/features/song_backgrounds/song_rotation_notifier.dart';
import 'package:presenter/features/themes/background_group_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';

enum MoveOutcome { moved, keptPrevious, failed }

final NotifierProvider<AssetFolderNotifier, AssetFolderStatus?>
assetFolderProvider = NotifierProvider(AssetFolderNotifier.new);

class AssetFolderNotifier extends Notifier<AssetFolderStatus?> {
  late Future<void> _ready;

  Future<void> get ready => _ready;

  AssetStore get _store => ref.read(assetStoreProvider);

  @override
  AssetFolderStatus? build() {
    _ready = Future.microtask(_start);
    return null;
  }

  Future<bool> startIn(AppSettings next) async {
    final isSaved = await ref.read(settingsProvider.notifier).apply(next);
    await _open(next.assetLocation);
    await ref.read(backgroundImageProvider.notifier).retry();
    ref.invalidate(songRotationProvider);
    return isSaved;
  }

  Future<MoveOutcome> moveTo(
    AppSettings next,
    void Function(double progress) onProgress,
  ) async {
    final previous = ref.read(settingsProvider);
    final copy = await _store.copy(
      from: previous.assetLocation,
      to: next.assetLocation,
      onProgress: onProgress,
    );
    if (copy == null) return MoveOutcome.failed;

    final settings = ref.read(settingsProvider.notifier);
    if (!await settings.apply(next)) {
      await settings.apply(previous);
      await _store.undo(copy);
      return MoveOutcome.failed;
    }
    await _open(next.assetLocation);
    ref.read(backgroundImageProvider.notifier).rename(copy.newNames);
    ref.read(backgroundGroupProvider.notifier).rename(copy.newNames);
    await ref.read(songBackgroundsProvider.notifier).rename(copy.newNames);
    return await _store.removeOriginals(copy)
        ? MoveOutcome.moved
        : MoveOutcome.keptPrevious;
  }

  Future<void> _start() async {
    await ref.read(settingsProvider.notifier).ready;
    if (ref.mounted) await _open(ref.read(settingsProvider).assetLocation);
  }

  Future<void> _open(AssetLocation? location) async {
    final status = await _store.open(location);
    if (!ref.mounted) return;
    state = status;
    ref.invalidate(assetFolderStatusProvider);
  }
}
