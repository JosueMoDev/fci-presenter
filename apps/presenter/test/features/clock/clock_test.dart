import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/output/output_clock.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_display_gateway.dart';
import '../../support/fake_videos.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';
import '../../support/service_app.dart';

const _side = Output(id: 'side', name: 'Lateral', width: 1920, height: 1080);

void main() {
  setUpAll(() async {
    await loadRealFonts();
    await FakeAssets.prepare();
  });

  final main = keyed('clock-main');
  final ruler = keyed('clock-minutes');
  final end = find.byTooltip('Terminar el tiempo');
  final project = find.byTooltip('Proyectar el tiempo');

  Future<ServiceApp> open(
    WidgetTester tester, {
    List<Output> projecting = const [hall],
    int minutes = 5,
    Size window = const Size(1440, 900),
    FakeAssets? assets,
    ServicePlan plan = const ServicePlan(),
  }) async {
    final app = ServiceApp(
      assets: assets,
      plan: plan,
      time: tester.binding.clock.now,
    );
    await app.open(tester, window: window);
    app.gateway.connect([hall, _side]);
    await tester.pumpAndSettle();
    for (final output in projecting) {
      await app.container.read(outputsProvider.notifier).toggle(output);
    }
    await app.container.read(settingsProvider.notifier).chooseTimer(minutes);
    await tester.pumpAndSettle();
    app.gateway.calls.clear();
    return app;
  }

  String shown(WidgetTester tester) =>
      tester.widget<Text>(keyed('clock-time')).data ?? '';

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump();
    await tester.pump();
  }

  Future<void> wait(WidgetTester tester, int milliseconds) async {
    await tester.pump(Duration(milliseconds: milliseconds));
    await tester.pump();
  }

  Future<void> finish(WidgetTester tester) => press(tester, end);

  testWidgets('038 CA-01 CA-04 CA-11 the timer goes down on the screens', (
    tester,
  ) async {
    final app = await open(tester);
    expect(shown(tester), '05:00');
    await press(tester, main);
    expect(app.live.liveContent?.title, 'Temporizador');
    expect(app.liveText, '05:00');
    for (final (time, text) in [(1000, '04:59'), (61000, '03:58')]) {
      await wait(tester, time);
      expect(app.liveText, text);
      expect(shown(tester), text);
    }
    expect(app.gateway.calls, isEmpty);
    await finish(tester);
  });

  testWidgets('038 CA-01 the stopwatch goes up past the hour', (tester) async {
    final app = await open(tester);
    await press(tester, keyed('clock-stopwatch'));
    expect(shown(tester), '00:00');
    await press(tester, main);
    for (var second = 1; second <= 10; second++) {
      await wait(tester, 1000);
      expect(app.liveText, ServiceClock.textOf(second));
    }
    await wait(tester, 3590000);
    expect(app.liveText, '1:00:00');
    expect(tester.takeException(), isNull);
    await finish(tester);
  });

  testWidgets('038 CA-02 CA-03 minutes with the mouse and the keyboard', (
    tester,
  ) async {
    final app = await open(tester);
    final live = app.live;
    final box = tester.getRect(ruler);
    Offset at(int minute) =>
        Offset(box.left + box.width * minute / 60, box.center.dy);
    await tester.tapAt(at(20));
    await tester.pumpAndSettle();
    expect(shown(tester), '20:00');
    final drag = await tester.startGesture(at(20));
    await drag.moveTo(at(35));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();
    expect(shown(tester), '35:00');
    await tester.tapAt(at(0));
    await tester.pumpAndSettle();
    expect(shown(tester), '01:00');
    tester
        .widget<FocusableActionDetector>(
          inside(ruler, find.byType(FocusableActionDetector)),
        )
        .focusNode
        ?.requestFocus();
    await tester.pump();
    await tapKey(tester, right);
    await tapKey(tester, right);
    await tapKey(tester, left);
    expect(shown(tester), '02:00');
    await press(tester, keyed('clock-stopwatch'));
    expect(app.live, live);
    expect(app.container.read(settingsProvider).timerMinutes, 2);
  });

  testWidgets('038 while it counts nothing else can be chosen', (tester) async {
    await open(tester);
    await press(tester, main);
    expect(tester.widget<Slider>(ruler).onChanged, isNull);
    expect(
      tester.widget<ButtonStyleButton>(keyed('clock-stopwatch')).enabled,
      isFalse,
    );
    await finish(tester);
    expect(tester.widget<Slider>(ruler).onChanged, isNotNull);
    expect(shown(tester), '05:00');
  });

  testWidgets('038 CA-04 without screens it asks where', (tester) async {
    final app = await open(tester, projecting: []);
    final live = app.live;
    await tapAndSettle(tester, main);
    final dialog = keyed('turn-on');
    await wait(tester, 5000);
    await tapAndSettle(tester, inside(dialog, find.text('Cancelar')));
    expect(app.live, live);
    expect(end, findsNothing);
    await tapAndSettle(tester, main);
    await press(tester, inside(dialog, find.text('Encender y proyectar')));
    expect(app.gateway.calls, ['open hall', 'open side']);
    expect(app.live.liveContent?.origin, ServiceClock.origin);
    await wait(tester, 2000);
    expect(shown(tester), isNot('05:00'));
    expect(app.liveText, shown(tester));
    await finish(tester);
  });

  testWidgets('038 CA-05 pause and continue', (tester) async {
    final app = await open(tester);
    await press(tester, main);
    await wait(tester, 10400);
    await press(tester, find.text('Pausar'));
    expect(app.liveText, '04:50');
    await wait(tester, 60000);
    expect(app.liveText, '04:50');
    await press(tester, find.text('Seguir'));
    expect(app.liveText, '04:50');
    await wait(tester, 700);
    expect(app.liveText, '04:49');
    await finish(tester);
  });

  testWidgets('038 CA-06 CA-08 it never replaces what is live', (tester) async {
    final app = await open(tester);
    await press(tester, main);
    expect(project, findsNothing);
    app.container
        .read(projectionProvider.notifier)
        .project(longSong, longSong.fragments.first);
    await wait(tester, 30000);
    expect(app.live.liveContent, longSong);
    expect(shown(tester), '04:30');
    await press(tester, project);
    expect(app.liveText, '04:30');
    expect(project, findsNothing);
    app.container
        .read(projectionProvider.notifier)
        .project(longSong, longSong.fragments.first);
    await tester.pump();
    await finish(tester);
    expect(app.live.liveContent, longSong);
    expect(end, findsNothing);
  });

  testWidgets('038 CA-07 CA-08 clearing does not stop it', (tester) async {
    final app = await open(tester);
    await press(tester, main);
    await press(tester, find.text('Solo fondo'));
    await wait(tester, 5000);
    expect(app.live.mode, ProjectionMode.textHidden);
    expect(app.liveText, '04:55');
    await press(tester, find.text('Limpiar'));
    await wait(tester, 5000);
    expect(app.live, const ProjectionState());
    expect(shown(tester), '04:50');
    await press(tester, project);
    expect(app.liveText, '04:50');
    await finish(tester);
    expect(app.live, const ProjectionState());
  });

  testWidgets('038 CA-09 it stays at zero', (tester) async {
    final app = await open(tester, minutes: 1);
    await press(tester, main);
    await wait(tester, 59000);
    expect(app.liveText, '00:01');
    await wait(tester, 1000);
    expect(app.liveText, '00:00');
    expect(main, findsNothing);
    await wait(tester, 30000);
    expect(app.liveText, '00:00');
    expect(shown(tester), '00:00');
    await finish(tester);
    expect(main, findsOneWidget);
  });

  testWidgets('038 CA-10 on one screen only', (tester) async {
    final app = await open(tester, projecting: [hall, _side]);
    final live = app.live;
    String? onSide() => app.container
        .read(apartOutputsProvider)['side']
        ?.projection
        .liveFragment
        ?.text;
    await tapAndSettle(tester, find.byTooltip('Proyectar el tiempo en…'));
    await tapAndSettle(tester, keyed('target-side'));
    await press(tester, inside(keyed('project-to'), find.text('Proyectar')));
    expect(onSide(), '05:00');
    await wait(tester, 2000);
    expect(onSide(), shown(tester));
    expect(onSide(), isNot('05:00'));
    expect(app.live, live);
    await finish(tester);
    expect(onSide(), isNull);
    expect(app.live, live);
  });

  testWidgets('038 CA-12 it does not come back after reopening', (
    tester,
  ) async {
    final app = await open(tester);
    await press(tester, main);
    await wait(tester, 3000);
    final before = app.container;
    await app.open(tester);
    before.dispose();
    await tester.pumpAndSettle();
    expect(app.liveText, welcomeText);
    expect(find.text('Iniciar'), findsOneWidget);
    expect(end, findsNothing);
  });

  testWidgets('038 CA-13 the keyboard and the reader', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await open(tester);
    Focus.of(tester.element(find.text('Iniciar'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(enter);
    await tester.pump();
    await tester.pump();
    expect(app.live.liveContent?.origin, ServiceClock.origin);
    expect(find.bySemanticsLabel('Temporizador, 05:00'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text('Seguir'), findsOneWidget);
    await finish(tester);
    semantics.dispose();
  });

  testWidgets('038 CA-11 digits keep their place', (tester) async {
    Future<List<double>> placesOf(String text) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: OutputClock(
            fragment: Fragment(id: 'time', text: text),
          ),
        ),
      );
      final digits = find.descendant(
        of: find.byType(OutputClock),
        matching: find.byType(SizedBox),
      );
      return [
        for (final element in digits.evaluate())
          tester.getRect(find.byWidget(element.widget)).left,
      ];
    }

    expect(await placesOf('11:11'), await placesOf('08:48'));
  });

  for (final window in [
    narrowWindow,
    desktopWindow,
    const Size(1200, 760),
    const Size(1920, 1080),
  ]) {
    testWidgets('038 CA-14 it fits in $window with a video', (tester) async {
      final assets = FakeAssets();
      final app = await open(
        tester,
        window: window,
        assets: assets,
        projecting: [hall, _side],
        plan: const ServicePlan().add(storedVideo(assets, 'uno')),
      );
      await press(tester, keyed('clock-stopwatch'));
      await press(tester, main);
      await wait(tester, 3600000);
      await openStep(tester, ServiceStep.files);
      await tapAndSettle(tester, find.text('Reproducir'));
      expect(app.liveText, 'uno.mp4');
      expect(tester.takeException(), isNull);
      for (final finder in [end, project, main, find.text('Limpiar')]) {
        expect(finder.hitTestable(), findsOneWidget);
      }
      expect(tester.getRect(end).bottom, lessThan(window.height));
      await finish(tester);
      app.container.read(projectionProvider.notifier).clear();
      await tester.pumpAndSettle();
    });
  }
}
