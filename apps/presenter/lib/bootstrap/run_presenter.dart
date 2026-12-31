import 'dart:io';

import 'package:display/display.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/asset_bible_files.dart';
import 'package:presenter/bootstrap/library_path.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/bootstrap/pdfrx_reader.dart';
import 'package:presenter/bootstrap/player_alarm.dart';
import 'package:presenter/bootstrap/player_clip.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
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
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/features/startup/startup_screen.dart';
import 'package:presenter/features/video/video_notifier.dart';

const _settingsTimeout = Duration(seconds: 1);

ProviderContainer createPresenterContainer({LibraryStorage? storage}) {
  final library =
      storage ??
      LibraryStorage.inFile(
        libraryPath(
          operatingSystem: Platform.operatingSystem,
          environment: Platform.environment,
        ),
      );
  return ProviderContainer(
    overrides: [
      songRepositoryProvider.overrideWithValue(library.songs),
      announcementRepositoryProvider.overrideWithValue(library.announcements),
      servicePlanRepositoryProvider.overrideWithValue(library.servicePlan),
      settingsStoreProvider.overrideWithValue(library.settings),
      bibleSourceProvider.overrideWithValue(
        LocalBibleProvider(AssetBibleFiles(rootBundle)),
      ),
      locationAccessProvider.overrideWithValue(const NativeLocationAccess()),
      assetStoreProvider.overrideWithValue(
        LocalAssetStore(const NativeLocationAccess()),
      ),
      pdfReaderProvider.overrideWithValue(const PdfrxReader()),
      openVideoProvider.overrideWithValue(PlayerClip.open),
      alarmProvider.overrideWithValue(PlayerAlarm()),
      sessionStoreProvider.overrideWithValue(library.session),
      displayGatewayProvider.overrideWith((ref) {
        final gateway = WindowDisplayGateway(
          buildOutput: (outputId) => UncontrolledProviderScope(
            container: ref.container,
            child: LiveOutput(outputId: outputId),
          ),
        );
        ref.onDispose(gateway.dispose);
        return gateway;
      }),
    ],
  );
}

Future<void> runPresenter(ProviderContainer container) async {
  await container
      .read(settingsProvider.notifier)
      .ready
      .timeout(_settingsTimeout, onTimeout: () {});
  container
    ..read(assetFolderProvider)
    ..listen(videoProvider, (_, _) {})
    ..listen(slideshowProvider, (_, _) {});
  final closeGuard = CloseGuard(container);
  runOperatorApp(
    title: PresenterApp.title,
    confirmClose: closeGuard.confirmClose,
    app: UncontrolledProviderScope(
      container: container,
      child: PresenterApp(
        navigatorKey: closeGuard.navigatorKey,
        builder: (context, child) => WindowBrightness(
          brightness: Theme.of(context).brightness,
          child: child ?? const SizedBox(),
        ),
        home: const StartupScreen(child: ProjectionScreen()),
      ),
    ),
  );
}
