import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/projection/projection_screen.dart';
import 'package:presenter/features/projection/session_keeper.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/features/startup/startup_notifier.dart';
import 'package:presenter/features/startup/startup_screen.dart';
import 'package:presenter/features/startup/widgets/loading_flame.dart';

import '../../support/fake_bible.dart';
import '../../support/fake_display_gateway.dart';
import '../../support/fake_repositories.dart';
import '../../support/operator_panel.dart';
import '../../support/slow_bible.dart';

class _SavedSession implements SessionStore {
  bool fails = false;

  @override
  Future<Session?> load() async {
    if (fails) throw const FormatException('damaged');
    return Session(
      projection: ProjectionState(
        liveContent: longSong,
        liveFragment: longSong.fragments[1],
      ),
      background: 'purple',
    );
  }

  @override
  Future<void> save(Session session) async {}
}

void main() {
  late SlowBible bible;
  late _SavedSession session;
  late ProviderContainer container;

  final flame = find.byType(LoadingFlame);
  final panel = find.byType(ProjectionScreen);

  setUp(() {
    bible = SlowBible();
    session = _SavedSession();
  });

  Future<void> openApp(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 1400);
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        ...bible.overrides,
        sessionStoreProvider.overrideWithValue(session),
        displayGatewayProvider.overrideWithValue(FakeDisplayGateway()),
        servicePlanRepositoryProvider.overrideWithValue(
          FakeServicePlanRepository(const ServicePlan().add(shortSong)),
        ),
        songRepositoryProvider.overrideWithValue(
          FakeSongRepository([longSongEntity, shortSongEntity]),
        ),
        announcementRepositoryProvider.overrideWithValue(
          FakeAnnouncementRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Expanded(
                flex: 4,
                child: PresenterApp(
                  home: StartupScreen(child: ProjectionScreen()),
                ),
              ),
              Expanded(child: LiveOutput()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double progress() => container.read(startupProvider).progress;

  ProjectionState projection() => container.read(projectionProvider);

  Future<void> openVersion(WidgetTester tester, BibleVersion version) async {
    await tester.tap(find.byKey(ValueKey('version-${version.id}')));
    await tester.pumpAndSettle();
  }

  testWidgets('CA-01 the Bible is ready on the first click', (tester) async {
    await openApp(tester);
    bible.finishAll();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('section-bible')));
    await tester.pump();

    expect(find.byKey(const ValueKey('bible-search')), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('CA-02 every version is prepared at once before the panel', (
    tester,
  ) async {
    await openApp(tester);

    expect(bible.requested, {FakeBible.version.id, FakeBible.other.id});
    expect(flame, findsOneWidget);
    expect(find.text('FCI PRESENTER'), findsOneWidget);
    expect(panel, findsNothing);
  });

  testWidgets('CA-03 the flame grows with each part and ends full', (
    tester,
  ) async {
    await openApp(tester);
    final seen = [progress()];
    container.listen(startupProvider, (_, state) => seen.add(state.progress));
    expect(seen.first, inExclusiveRange(0, 1));

    bible.finish(FakeBible.other);
    await tester.pumpAndSettle();
    final halfway = progress();
    expect(halfway, inExclusiveRange(seen.first, 1));
    expect(
      tester.widget<LoadingFlame>(flame).progress,
      moreOrLessEquals(halfway),
    );

    bible.finish(FakeBible.version);
    await tester.pump();
    await tester.pump();
    expect(flame, findsOneWidget);
    await tester.pumpAndSettle();

    expect(progress(), 1);
    expect(seen, [...seen]..sort());
    expect(flame, findsNothing);
    expect(panel, findsOneWidget);
    expect(find.byKey(const ValueKey('service-count')), findsOneWidget);
  });

  testWidgets('CA-04 waits up to three minutes and then opens the panel', (
    tester,
  ) async {
    await openApp(tester);

    await tester.pump(const Duration(minutes: 2, seconds: 55));
    expect(flame, findsOneWidget);
    expect(panel, findsNothing);

    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 1));
    expect(panel, findsOneWidget);
    expect(find.text('La Biblia sigue cargando.'), findsOneWidget);

    bible.finishAll();
    await tester.pumpAndSettle();
    await openSection(tester, 'bible');
    expect(find.byKey(const ValueKey('bible-search')), findsOneWidget);
  });

  testWidgets('CA-04 opening on time shows no warning', (tester) async {
    await openApp(tester);
    bible.finishAll();
    await tester.pumpAndSettle();

    await tester.pump(const Duration(minutes: 4));

    expect(panel, findsOneWidget);
    expect(find.text('La Biblia sigue cargando.'), findsNothing);
  });

  testWidgets('CA-05 a damaged version does not stop the others', (
    tester,
  ) async {
    bible.damaged.add(FakeBible.other.id);
    session.fails = true;
    await openApp(tester);
    bible.finishAll();
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);

    await openSection(tester, 'bible');
    expect(find.byKey(const ValueKey('bible-search')), findsOneWidget);

    await openVersion(tester, FakeBible.other);
    expect(find.textContaining('No se pudo leer la Biblia'), findsOneWidget);
  });

  testWidgets('CA-06 the outputs show the last session, never the flame', (
    tester,
  ) async {
    await openApp(tester);

    expect(flame, findsOneWidget);
    expect(
      find.descendant(of: find.byType(LiveOutput), matching: flame),
      findsNothing,
    );
    expect(shownState(tester).liveFragment, longSong.fragments[1]);
  });

  testWidgets('CA-07 no key changes what is live while loading', (
    tester,
  ) async {
    await openApp(tester);
    final before = projection();
    expect(before.liveFragment, longSong.fragments[1]);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.keyT, character: 't');
    await typeDigits(tester, '5');

    expect(projection(), before);
  });
}
