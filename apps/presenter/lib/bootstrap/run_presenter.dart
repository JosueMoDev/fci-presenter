import 'dart:io';

import 'package:display/display.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:presenter/bootstrap/asset_bible_files.dart';
import 'package:presenter/bootstrap/library_path.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_screen.dart';
import 'package:presenter/features/projection/session_keeper.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/features/startup/startup_screen.dart';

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
      sessionStoreProvider.overrideWithValue(library.session),
      displayGatewayProvider.overrideWith((ref) {
        final gateway = WindowDisplayGateway(
          buildOutput: () => UncontrolledProviderScope(
            container: ref.container,
            child: const LiveOutput(),
          ),
        );
        ref.onDispose(gateway.dispose);
        return gateway;
      }),
    ],
  );
}

void runPresenter(ProviderContainer container) {
  container.read(assetFolderProvider);
  runOperatorApp(
    title: PresenterApp.title,
    app: UncontrolledProviderScope(
      container: container,
      child: const PresenterApp(home: StartupScreen(child: ProjectionScreen())),
    ),
  );
}
