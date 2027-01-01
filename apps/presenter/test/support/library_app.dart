import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/songs/song_providers.dart';

import 'fake_assets.dart';
import 'fake_bible.dart';
import 'fake_display_gateway.dart';
import 'fake_repositories.dart';
import 'operator_panel.dart';

Future<void> pumpLibraryApp(
  WidgetTester tester, {
  FakeSongRepository? songs,
  FakeAnnouncementRepository? announcements,
  FakeServicePlanRepository? service,
  FakeBible? bible,
  FakeAssets? assets,
  DateTime? now,
  FakeDisplayGateway? gateway,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1400, 1400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        displayGatewayProvider.overrideWithValue(
          gateway ?? (FakeDisplayGateway()..connect([hall])),
        ),
        servicePlanRepositoryProvider.overrideWithValue(
          service ?? FakeServicePlanRepository(),
        ),
        songRepositoryProvider.overrideWithValue(songs ?? FakeSongRepository()),
        announcementRepositoryProvider.overrideWithValue(
          announcements ?? FakeAnnouncementRepository(),
        ),
        ...(assets ?? FakeAssets()).overrides,
        ...(bible ?? FakeBible()).overrides,
        if (now != null) clockProvider.overrideWithValue(() => now),
      ],
      child: const PresenterApp(),
    ),
  );
  await tester.pumpAndSettle();
  await openSection(tester, 'songs');
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> fillEditor(WidgetTester tester, Map<String, String> values) async {
  for (final MapEntry(key: field, value: text) in values.entries) {
    await tester.enterText(find.byKey(ValueKey('editor-$field')), text);
  }
  await tester.pump();
}

Finder previewLine(int number) => find.byKey(ValueKey('preview-line-$number'));
