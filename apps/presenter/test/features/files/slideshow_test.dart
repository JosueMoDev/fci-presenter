import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_display_gateway.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

const _side = Output(id: 'side', name: 'Lateral', width: 1920, height: 1080);

void main() {
  setUpAll(FakeAssets.prepare);

  final pause = find.byTooltip('Pausar las imágenes (Espacio)');
  final resume = find.byTooltip('Seguir con las imágenes (Espacio)');

  ProjectableContent groupIn(FakeAssets assets, {SlideInterval? interval}) {
    for (final name in ['a', 'b', 'c']) {
      assets.saved['servicio-$name.jpg'] = Uint8List.fromList([0xFF, 0]);
    }
    return ServiceFile.images(
      id: 'fotos',
      images: [
        for (final name in ['a', 'b', 'c'])
          (name: '$name.jpg', file: 'servicio-$name.jpg'),
      ],
    ).copyWith(interval: interval);
  }

  Future<ServiceApp> openGroup(
    WidgetTester tester, {
    SlideInterval? interval,
  }) async {
    final assets = FakeAssets();
    final app = ServiceApp(
      assets: assets,
      plan: const ServicePlan().add(groupIn(assets, interval: interval)),
    );
    await app.open(tester);
    app.gateway.connect([hall, _side]);
    await tester.pumpAndSettle();
    await app.container.read(outputsProvider.notifier).toggle(hall);
    await tester.pumpAndSettle();
    await openStep(tester, ServiceStep.files);
    return app;
  }

  Future<void> play(WidgetTester tester) =>
      tapAndSettle(tester, find.text('Reproducir'));

  Future<void> wait(WidgetTester tester, int milliseconds) async {
    await tester.pump(Duration(milliseconds: milliseconds));
    await tester.pump();
  }

  for (final interval in SlideInterval.values) {
    testWidgets('036 CA-01 CA-04 ${interval.seconds} s each, until the last', (
      tester,
    ) async {
      final app = await openGroup(tester, interval: interval);
      app.container
          .read(projectionProvider.notifier)
          .project(
            app.service.plan.items.single.content,
            app.service.plan.items.single.content.fragments.first,
          );
      await tester.pump();
      final length = interval.seconds * 1000;
      await wait(tester, length - 100);
      expect(app.liveText, 'a.jpg');
      await wait(tester, 100);
      expect(app.liveText, 'b.jpg');
      await wait(tester, length);
      expect(app.liveText, 'c.jpg');
      await wait(tester, length * 3);
      expect(app.liveText, 'c.jpg');
      await tapAndSettle(tester, resume);
      expect(app.liveText, 'a.jpg');
      expect(pause, findsOneWidget);
    });
  }

  testWidgets('036 CA-02 CA-03 choosing the time projects nothing', (
    tester,
  ) async {
    final app = await openGroup(tester);
    final live = app.live;
    await tapAndSettle(tester, find.text('a.jpg y 2 más'));
    bool isChosen(int seconds) =>
        tester.widget<ChoiceButton>(keyed('interval-$seconds')).isSelected;
    expect(isChosen(0), isTrue);
    await tapAndSettle(tester, keyed('interval-5'));
    expect(isChosen(5), isTrue);
    expect(app.live, live);
    expect(pause, findsNothing);
    expect(app.service.plan.items.single.content.interval, SlideInterval.five);
    await wait(tester, 20000);
    expect(app.live, live);
  });

  testWidgets('036 CA-03 a new time applies to the live picture', (
    tester,
  ) async {
    final app = await openGroup(tester);
    await play(tester);
    await wait(tester, 20000);
    expect(app.liveText, 'a.jpg');
    await tester.tap(keyed('interval-10'));
    await wait(tester, 4000);
    await tester.tap(keyed('interval-3'));
    await wait(tester, 2900);
    expect(app.liveText, 'a.jpg');
    await wait(tester, 200);
    expect(app.liveText, 'b.jpg');
    await tester.tap(keyed('interval-0'));
    await wait(tester, 20000);
    expect(app.liveText, 'b.jpg');
    expect(pause, findsNothing);
  });

  testWidgets('036 CA-05 it pauses with the button and with Space', (
    tester,
  ) async {
    final app = await openGroup(tester, interval: SlideInterval.ten);
    await play(tester);
    await tapAndSettle(tester, pause);
    await wait(tester, 20000);
    expect(app.liveText, 'a.jpg');
    await tapKey(tester, LogicalKeyboardKey.escape);
    await openSection(tester, 'songs');
    await tapKey(tester, LogicalKeyboardKey.space);
    expect(pause, findsOneWidget);
    await wait(tester, 10000);
    expect(app.liveText, 'b.jpg');
    await tapKey(tester, LogicalKeyboardKey.space);
    await wait(tester, 20000);
    expect(app.liveText, 'b.jpg');
  });

  testWidgets('036 CA-06 moving by hand gives the picture its whole time', (
    tester,
  ) async {
    final app = await openGroup(tester, interval: SlideInterval.ten);
    await play(tester);
    await wait(tester, 8000);
    await tapKey(tester, LogicalKeyboardKey.arrowRight);
    expect(app.liveText, 'b.jpg');
    await wait(tester, 8000);
    expect(app.liveText, 'b.jpg');
    await wait(tester, 2100);
    expect(app.liveText, 'c.jpg');
  });

  testWidgets('036 CA-07 the background pauses it, other content stops it', (
    tester,
  ) async {
    final app = await openGroup(tester, interval: SlideInterval.ten);
    await play(tester);
    await tapAndSettle(tester, find.text('Solo fondo'));
    await wait(tester, 30000);
    expect(app.liveText, 'a.jpg');
    expect(resume, findsOneWidget);
    await tapAndSettle(tester, find.text('Solo fondo'));
    await wait(tester, 10000);
    expect(app.liveText, 'b.jpg');
    app.container
        .read(projectionProvider.notifier)
        .project(longSong, longSong.fragments.first);
    await tester.pump();
    expect(pause, findsNothing);
    await wait(tester, 30000);
    expect(app.liveText, longSong.fragments.first.text);
  });

  testWidgets('036 CA-01 it waits for the next picture and skips a lost one', (
    tester,
  ) async {
    final app = await openGroup(tester, interval: SlideInterval.three);
    app.assets.saved.remove('servicio-b.jpg');
    app.container
        .read(projectionProvider.notifier)
        .project(
          app.service.plan.items.single.content,
          app.service.plan.items.single.content.fragments.first,
        );
    final gate = app.assets.codec.gate = Completer<void>();
    await wait(tester, 6000);
    expect(app.liveText, 'a.jpg');
    gate.complete();
    await tester.pump();
    await tester.pump();
    expect(app.liveText, 'c.jpg');
  });

  testWidgets('036 CA-08 one screen advances by itself', (tester) async {
    final app = await openGroup(tester, interval: SlideInterval.ten);
    final outputs = app.container.read(outputsProvider.notifier);
    await outputs.toggle(_side);
    await tester.pumpAndSettle();
    final live = app.live;
    final group = app.service.plan.items.single.content;
    String? shown() => app.container
        .read(apartOutputsProvider)['side']
        ?.projection
        .liveFragment
        ?.text;
    app.container
        .read(apartOutputsProvider.notifier)
        .project('side', group, group.fragments.first);
    await tester.pump();
    await wait(tester, 10000);
    expect(shown(), 'b.jpg');
    expect(app.live, live);
    await tapAndSettle(
      tester,
      find.byTooltip('Pausar las imágenes en Lateral'),
    );
    await wait(tester, 30000);
    expect(shown(), 'b.jpg');
    app.container.read(apartOutputsProvider.notifier).release('side');
    await tester.pump();
  });

  testWidgets('036 CA-09 it comes back paused', (tester) async {
    final app = await openGroup(tester, interval: SlideInterval.three);
    await play(tester);
    final before = app.container;
    await app.open(tester);
    before.dispose();
    await wait(tester, 20000);
    expect(app.live.liveContent?.origin.id, 'fotos');
    final shown = app.liveText;
    expect(resume, findsOneWidget);
    await wait(tester, 20000);
    expect(app.liveText, shown);
    await openStep(tester, ServiceStep.files);
    await play(tester);
    expect(pause, findsOneWidget);
  });
}
