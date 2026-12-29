import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';

final Provider<SessionStore> sessionStoreProvider = Provider(
  (_) => throw UnimplementedError('SessionStore'),
);

Future<void> keepSession(ProviderContainer container) async {
  final store = container.read(sessionStoreProvider);
  await _restore(container, store);

  Future<void> save() async {
    try {
      await store.save(
        Session(
          projection: container.read(projectionProvider),
          background: container.read(outputBackgroundProvider).name,
        ),
      );
    } on Exception {
      return;
    }
  }

  container
    ..listen(projectionProvider, (_, _) => unawaited(save()))
    ..listen(outputBackgroundProvider, (_, _) => unawaited(save()));
}

Future<void> _restore(ProviderContainer container, SessionStore store) async {
  try {
    final session = await store.load();
    if (session == null) return;
    container.read(projectionProvider.notifier).restore(session.projection);
    final background = OutputBackgroundStyle.values
        .asNameMap()[session.background];
    if (background != null) {
      container.read(outputBackgroundProvider.notifier).select(background);
    }
  } on Exception {
    return;
  }
}
