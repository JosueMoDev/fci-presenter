import 'dart:async';

import 'package:display/electron.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infrastructure/bible.dart';
import 'package:infrastructure/electron.dart';
import 'package:presenter/bootstrap/asset_bible_files.dart';
import 'package:presenter/bootstrap/electron/bundle_files.dart';
import 'package:presenter/bootstrap/electron/output_content.dart';
import 'package:presenter/bootstrap/pdfrx_reader.dart';
import 'package:presenter/bootstrap/player_alarm.dart';
import 'package:presenter/bootstrap/player_clip.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/clock/alarm.dart';
import 'package:presenter/features/files/picture_providers.dart';
import 'package:presenter/features/files/slideshow_notifier.dart';
import 'package:presenter/features/projection/close_guard.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_screen.dart';
import 'package:presenter/features/projection/session_keeper.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/songs/song_import_providers.dart';
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/features/startup/startup_screen.dart';
import 'package:presenter/features/video/video_notifier.dart';
import 'package:presenter/features/video/video_preview.dart';

const _settingsTimeout = Duration(seconds: 1);
const _previewSize = Size(1280, 720);

Future<void> runElectronOperator(Shell shell) async {
  final container = _createContainer(shell);
  await loadSerifFont();
  await container
      .read(settingsProvider.notifier)
      .ready
      .timeout(_settingsTimeout, onTimeout: () {});
  container
    ..read(assetFolderProvider)
    ..listen(slideshowProvider, (_, _) {});
  _followAppearance(container, shell);
  final closeGuard = CloseGuard(container);
  shell.messages.listen((message) {
    if (message.name == 'confirmClose') unawaited(_close(shell, closeGuard));
  });
  if (await shell.request('window.hasScreenReader') == true) {
    SemanticsBinding.instance.ensureSemantics();
  }
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: PresenterApp(
        navigatorKey: closeGuard.navigatorKey,
        home: const StartupScreen(child: ProjectionScreen()),
      ),
    ),
  );
}

ProviderContainer _createContainer(Shell shell) {
  final library = ElectronLibrary(shell.request);
  final access = ElectronLocationAccess(shell);
  return ProviderContainer(
    overrides: [
      songRepositoryProvider.overrideWithValue(library.songs),
      announcementRepositoryProvider.overrideWithValue(library.announcements),
      servicePlanRepositoryProvider.overrideWithValue(library.servicePlan),
      settingsStoreProvider.overrideWithValue(library.settings),
      sessionStoreProvider.overrideWithValue(library.session),
      bibleSourceProvider.overrideWithValue(
        LocalBibleProvider(AssetBibleFiles(rootBundle)),
      ),
      locationAccessProvider.overrideWithValue(access),
      assetStoreProvider.overrideWithValue(
        ElectronAssetStore(
          request: shell.request,
          access: access,
          readImage: readStoredImage,
          copyProgress: _copyProgressOf(shell),
        ),
      ),
      pickImagesProvider.overrideWithValue(() => _pick(shell, 'images.pick')),
      pickFilesProvider.overrideWithValue(() => _pick(shell, 'files.pick')),
      pickSongFileProvider.overrideWithValue(() => _pick(shell, 'songs.pick')),
      pdfReaderProvider.overrideWithValue(const PdfrxReader()),
      openVideoProvider.overrideWithValue(PlayerClip.open),
      alarmProvider.overrideWithValue(PlayerAlarm()),
      videoConverterProvider.overrideWithValue(
        ElectronVideoConverter(shell.request),
      ),
      canRepeatVideoProvider.overrideWithValue(false),
      movesPreviewsProvider.overrideWithValue(false),
      pictureSizeProvider.overrideWithValue(_previewSize),
      displayGatewayProvider.overrideWith((ref) {
        final gateway = ElectronDisplayGateway(
          shell: shell,
          contentOf: (outputId) =>
              OutputContent.of(ref.container, outputId).toJson(),
        );
        scheduleMicrotask(
          () => listenOutputContents(ref.container, gateway.refresh),
        );
        ref.onDispose(gateway.dispose);
        return gateway;
      }),
    ],
  );
}

Stream<double> _copyProgressOf(Shell shell) => shell.messages
    .where((message) => message.name == 'images.progress')
    .map((message) => message.argument)
    .where((progress) => progress is num)
    .cast<num>()
    .map((progress) => progress.toDouble());

Future<List<XFile>> _pick(Shell shell, String request) async {
  final picked = await shell.request(request);
  return [
    if (picked is List<Object?>)
      for (final file in picked)
        if (file case {'id': final String id, 'name': final String name})
          XFile(pickedFileUrl(id), name: name),
  ];
}

void _followAppearance(ProviderContainer container, Shell shell) =>
    container.listen(
      settingsProvider.select((settings) => settings.appearance.name),
      (_, name) => unawaited(shell.request('window.appearance', name)),
      fireImmediately: true,
    );

Future<void> _close(Shell shell, CloseGuard closeGuard) async {
  shell.send('closeAsked');
  final canClose = await closeGuard.confirmClose();
  shell.send('closeAnswer', canClose);
}
