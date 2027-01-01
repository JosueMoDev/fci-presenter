import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/features/files/slideshow_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/song_backgrounds/shown_background.dart';
import 'package:presenter/features/themes/background_group_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';

final Provider<SessionStore> sessionStoreProvider = Provider(
  (_) => throw UnimplementedError('SessionStore'),
);

const _imagePrefix = 'image:';

ProjectionState _lasting(ProjectionState projection) =>
    projection.liveContent?.origin == ServiceClock.origin
    ? const ProjectionState()
    : projection;

Future<void> keepSession(ProviderContainer container) async {
  final store = container.read(sessionStoreProvider);
  await _restore(container, store);

  void save() => unawaited(saveSession(container));

  container
    ..listen(projectionProvider.select(_lasting), (_, _) => save())
    ..listen(outputBackgroundProvider, (_, _) => save())
    ..listen(backgroundGroupProvider, (_, _) => save())
    ..listen(liveSongBackgroundsProvider, (_, _) {})
    ..listen(backgroundImageProvider, (_, _) => save());
}

Future<void> saveSession(ProviderContainer container) async {
  try {
    await container
        .read(sessionStoreProvider)
        .save(
          Session(
            projection: _lasting(container.read(projectionProvider)),
            background: _backgroundOf(container),
            backgroundGroup: container.read(backgroundGroupProvider),
          ),
        );
  } on Exception {
    return;
  }
}

String _backgroundOf(ProviderContainer container) {
  final image = container.read(backgroundImageProvider);
  return image == null
      ? container.read(outputBackgroundProvider).name
      : '$_imagePrefix${image.name}';
}

Future<void> _restore(ProviderContainer container, SessionStore store) async {
  try {
    final session = await store.load();
    if (session == null) return;
    if (session.projection.liveFragment?.video == null) {
      container.read(projectionProvider.notifier).restore(session.projection);
      container.read(slideshowProvider.notifier).hold();
    }
    if (session.background.startsWith(_imagePrefix)) {
      final name = session.background.substring(_imagePrefix.length);
      final group = session.backgroundGroup;
      unawaited(
        group == null
            ? container.read(backgroundImageProvider.notifier).restore(name)
            : container
                  .read(backgroundGroupProvider.notifier)
                  .restore(group, name),
      );
    }
    final background = OutputBackgroundStyle.values
        .asNameMap()[session.background];
    if (background != null) {
      container.read(outputBackgroundProvider.notifier).select(background);
    }
  } on Exception {
    return;
  }
}
