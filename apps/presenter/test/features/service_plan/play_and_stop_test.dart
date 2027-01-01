import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_display_gateway.dart';
import '../../support/fake_videos.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

const _side = Output(id: 'side', name: 'Lateral', width: 1920, height: 1080);

final ProjectableContent _photos = ServiceFile.images(
  id: 'fotos',
  images: [
    (name: 'a.jpg', file: 'servicio-a.jpg'),
    (name: 'b.jpg', file: 'servicio-b.jpg'),
  ],
).copyWith(interval: SlideInterval.three);

final ServicePlan _plan =
    const ServicePlan(
          sermon: Sermon(topic: 'La fe', preacher: 'Ana Ruiz'),
        )
        .withReading(passageOfJohn('1'))
        .add(praise.toProjectable())
        .add(faithful.toProjectable())
        .add(_photos);

void main() {
  setUpAll(FakeAssets.prepare);

  final dialog = keyed('turn-on');
  final stop = find.byTooltip('Detener');
  final confirm = inside(dialog, find.text('Encender y proyectar'));

  Finder song(int index) => planRow(ServiceSection.music, index);
  Finder target(String id) => inside(dialog, keyed('target-$id'));

  Future<ServiceApp> open(
    WidgetTester tester, {
    List<Output> connected = const [hall, _side],
    List<Output> projecting = const [],
    ServiceStep at = ServiceStep.music,
  }) async {
    final app = ServiceApp(plan: _plan);
    for (final name in ['a', 'b']) {
      app.assets.saved['servicio-$name.jpg'] = Uint8List.fromList([0xFF, 0]);
    }
    await app.open(tester);
    if (connected.isNotEmpty) app.gateway.connect(connected);
    await tester.pumpAndSettle();
    for (final output in projecting) {
      await app.container.read(outputsProvider.notifier).toggle(output);
    }
    await openStep(tester, at);
    app.gateway.calls.clear();
    return app;
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  group('037 CA-01 CA-02 CA-04 CA-05', () {
    testWidgets('the live item is the only one that offers to stop', (
      tester,
    ) async {
      final app = await open(tester, projecting: [hall]);
      expect(stop, findsNothing);
      await projectRow(tester, song(0));
      expect(inside(song(0), stop), findsOneWidget);
      expect(inside(song(1), stop), findsNothing);
      expect(inside(song(1), find.byTooltip('Proyectar')), findsOneWidget);
      await settle(tester);

      await tapAndSettle(tester, stop);
      expect(app.live, const ProjectionState());
      expect(app.gateway.calls, isEmpty);
      expect(app.service.plan.itemsIn(ServiceSection.music), hasLength(2));
      expect(stop, findsNothing);

      await projectRow(tester, song(0));
      expect(app.liveText, 'Uno');
    });

    testWidgets('it starts again from the beginning', (tester) async {
      final app = await open(tester, projecting: [hall]);
      await projectRow(tester, song(0));
      app.container.read(projectionProvider.notifier).next();
      await settle(tester);
      expect(app.liveText, 'Dos');
      await tapAndSettle(tester, stop);
      await projectRow(tester, song(0));
      expect(app.liveText, 'Uno');
    });

    testWidgets('a double click leaves it live', (tester) async {
      final app = await open(tester, projecting: [hall]);
      final play = tester.getCenter(
        inside(song(0), find.byTooltip('Proyectar')),
      );
      await tester.tapAt(play);
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tapAt(play);
      await settle(tester);
      expect(app.liveText, 'Uno');
    });

    testWidgets('what is open stays open', (tester) async {
      final app = await open(tester, projecting: [hall]);
      await openSection(tester, 'songs');
      await tapAndSettle(tester, keyed('open-praise'));
      await openSection(tester, 'service');
      await projectRow(tester, song(0));
      await settle(tester);
      await tapAndSettle(tester, stop);
      expect(app.live, const ProjectionState());
      await openSection(tester, 'songs');
      expect(lineTile(2), findsOneWidget);
    });

    testWidgets('a screen on its own does not change', (tester) async {
      final app = await open(tester, projecting: [hall, _side]);
      final own = faithful.toProjectable();
      app.container
          .read(apartOutputsProvider.notifier)
          .project('side', own, own.fragments.first);
      await projectRow(tester, song(0));
      await settle(tester);
      await tapAndSettle(tester, stop);
      expect(app.live, const ProjectionState());
      expect(
        app.container
            .read(apartOutputsProvider)['side']
            ?.projection
            .liveFragment,
        own.fragments.first,
      );
    });
  });

  group('037 CA-03', () {
    for (final (step, key) in [
      (ServiceStep.welcome, 'project-welcome'),
      (ServiceStep.reading, 'project-reading'),
      (ServiceStep.sermon, 'project-sermon'),
      (ServiceStep.files, 'plan-files-0'),
    ]) {
      testWidgets('it stops from ${step.name}', (tester) async {
        final app = await open(tester, projecting: [hall], at: step);
        final button = step == ServiceStep.files
            ? inside(keyed(key), find.text('Reproducir'))
            : keyed(key);
        if (step != ServiceStep.welcome) await tapAndSettle(tester, button);
        if (step == ServiceStep.files) {
          await tapAndSettle(tester, find.text('Volver'));
        }
        await settle(tester);
        expect(app.live.liveContent, isNotNull);
        await tapAndSettle(tester, inside(keyed(key), find.text('Detener')));
        expect(app.live, const ProjectionState());
        expect(find.text('Detener'), findsNothing);
      });
    }

    testWidgets('it stops a video and plays it from the start', (tester) async {
      final app = await open(tester, projecting: [hall]);
      final video = storedVideo(app.assets, 'uno');
      await app.container.read(servicePlanProvider.notifier).add(video);
      await openStep(tester, ServiceStep.files);
      final card = keyed('plan-files-1');
      await tapAndSettle(tester, inside(card, find.text('Reproducir')));
      app.assets.videos.playing.single.move(
        position: const Duration(seconds: 50),
      );
      await settle(tester);
      await tapAndSettle(tester, inside(card, find.text('Detener')));
      expect(app.live, const ProjectionState());
      expect(app.assets.videos.alive, isEmpty);
      await tapAndSettle(tester, inside(card, find.text('Reproducir')));
      expect(
        app.assets.videos.playing.single.moment.value.position,
        Duration.zero,
      );
    });

    testWidgets('it stops the offering', (tester) async {
      final app = await open(
        tester,
        projecting: [hall],
        at: ServiceStep.announcements,
      );
      await projectRow(tester, keyed('plan-offering'));
      await settle(tester);
      await tapAndSettle(tester, inside(keyed('plan-offering'), stop));
      expect(app.live, const ProjectionState());
    });

    testWidgets('a corrected welcome is projected, not stopped', (
      tester,
    ) async {
      final app = await open(
        tester,
        projecting: [hall],
        at: ServiceStep.welcome,
      );
      final button = keyed('project-welcome');
      expect(inside(button, find.text('Detener')), findsOneWidget);
      await write(tester, 'welcome-text', 'Hola a todos');
      expect(inside(button, find.text('Proyectar')), findsOneWidget);
      await tapAndSettle(tester, button);
      expect(app.liveText, 'Hola a todos');
      expect(inside(button, find.text('Detener')), findsOneWidget);
    });
  });

  group('037 CA-06 CA-07 CA-08', () {
    testWidgets('it asks and projects nothing until confirming', (
      tester,
    ) async {
      final app = await open(tester);
      final live = app.live;
      await projectRow(tester, song(0));
      expect(dialog, findsOneWidget);
      expect(find.text('¿En qué pantalla?'), findsOneWidget);
      expect(inside(target('all'), lineIcon(LineIcons.check)), findsOneWidget);
      await tapAndSettle(tester, target('side'));
      expect(app.live, live);
      expect(app.gateway.calls, isEmpty);

      await tapAndSettle(tester, confirm);
      expect(dialog, findsNothing);
      expect(app.gateway.calls, ['open side']);
      expect(app.liveText, 'Uno');
      expect(inside(song(0), stop), findsOneWidget);
    });

    testWidgets('all the screens', (tester) async {
      final app = await open(tester);
      await projectRow(tester, song(0));
      await tapAndSettle(tester, confirm);
      expect(app.gateway.calls, ['open hall', 'open side']);
    });

    testWidgets('the item is live before the screen turns on', (tester) async {
      final app = await open(tester);
      final seen = <String?>[];
      app.container.listen(outputsProvider, (before, after) {
        if ((before?.busyIds.length ?? 0) < after.busyIds.length) {
          seen.add(app.liveText);
        }
      });
      await projectRow(tester, song(0));
      await tapAndSettle(tester, confirm);
      expect(seen, ['Uno', 'Uno']);
    });

    testWidgets('a single screen comes already chosen', (tester) async {
      final app = await open(tester, connected: [hall]);
      await projectRow(tester, song(0));
      expect(target('all'), findsNothing);
      expect(inside(target('hall'), lineIcon(LineIcons.check)), findsOneWidget);
      await tapAndSettle(tester, confirm);
      expect(app.gateway.calls, ['open hall']);
    });

    testWidgets('cancelling changes nothing', (tester) async {
      final app = await open(tester, at: ServiceStep.files);
      final live = app.live;
      await tapAndSettle(tester, find.text('Reproducir'));
      await tapAndSettle(tester, inside(dialog, find.text('Cancelar')));
      await tapAndSettle(tester, find.text('Reproducir'));
      await tapKey(tester, escapeKey);
      expect(dialog, findsNothing);
      expect(app.live, live);
      expect(app.gateway.calls, isEmpty);
      expect(find.text('Volver'), findsNothing);
    });

    testWidgets('what was ready in the panel keeps its line', (tester) async {
      final app = await open(tester, at: ServiceStep.files);
      app.container
          .read(projectionProvider.notifier)
          .project(_photos, _photos.fragments.last);
      await tester.pumpAndSettle();
      expect(find.text('Detener'), findsNothing);
      await tapAndSettle(tester, find.text('Reproducir'));
      await tapAndSettle(tester, confirm);
      expect(app.liveText, 'b.jpg');
      expect(app.gateway.calls, ['open hall', 'open side']);
    });

    testWidgets('CA-14 a live row stops even without screens on', (
      tester,
    ) async {
      final app = await open(tester);
      final content = praise.toProjectable();
      app.container
          .read(projectionProvider.notifier)
          .project(content, content.fragments.last);
      await tester.pumpAndSettle();
      await settle(tester);
      expect(inside(song(0), stop), findsOneWidget);
      expect(stop, findsOneWidget);
      await tapAndSettle(tester, stop);
      expect(dialog, findsNothing);
      expect(app.live, const ProjectionState());
      expect(stop, findsNothing);

      app.container
          .read(projectionProvider.notifier)
          .project(content, content.fragments.first);
      await tester.pumpAndSettle();
      await settle(tester);
      await tapKey(tester, down, holding: command);
      await tapKey(tester, enter, holding: option);
      expect(app.live, const ProjectionState());
    });
  });

  testWidgets('037 CA-09 with a screen projecting it does not ask', (
    tester,
  ) async {
    final app = await open(tester, projecting: [hall]);
    await projectRow(tester, song(1));
    expect(dialog, findsNothing);
    expect(app.liveText, faithful.toProjectable().fragments.first.text);
    expect(app.gateway.calls, isEmpty);
  });

  testWidgets('037 CA-10 without screens it says so', (tester) async {
    final app = await open(tester, connected: []);
    await projectRow(tester, song(0));
    expect(dialog, findsNothing);
    expect(app.liveText, 'Uno');
    expect(
      inside(
        find.byType(SnackBar),
        find.textContaining('No hay pantallas conectadas'),
      ),
      findsOneWidget,
    );
    expect(inside(song(0), stop), findsOneWidget);
  });

  group('037 CA-11', () {
    testWidgets('a lost screen has to be chosen again', (tester) async {
      final app = await open(tester);
      final live = app.live;
      await projectRow(tester, song(0));
      await tapAndSettle(tester, target('side'));
      app.gateway.connect([hall]);
      await tester.pumpAndSettle();
      expect(find.textContaining('«Lateral» se desconectó'), findsOneWidget);
      await tapKey(tester, enter);
      expect(dialog, findsOneWidget);
      expect(app.live, live);
      await tapAndSettle(tester, target('hall'));
      await tapAndSettle(tester, confirm);
      expect(app.gateway.calls, ['open hall']);
    });

    testWidgets('losing the only one, another is not chosen by itself', (
      tester,
    ) async {
      final app = await open(tester, connected: [hall]);
      await projectRow(tester, song(0));
      app.gateway.connect([]);
      await tester.pumpAndSettle();
      app.gateway.connect([_side]);
      await tester.pumpAndSettle();
      await tapKey(tester, enter);
      expect(dialog, findsOneWidget);
      expect(app.gateway.calls, isEmpty);
    });

    testWidgets('a screen that does not turn on is reported', (tester) async {
      final app = await open(tester, connected: [hall]);
      app.gateway.succeeds = false;
      await projectRow(tester, song(0));
      await tapAndSettle(tester, confirm);
      expect(app.liveText, 'Uno');
      expect(app.container.read(outputsProvider).hasFailed, isTrue);
      expect(inside(song(0), stop), findsOneWidget);
    });
  });

  testWidgets('037 CA-12 everything works with the keyboard', (tester) async {
    final app = await open(tester);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, enter, holding: option);
    expect(dialog, findsOneWidget);
    await tapKey(tester, down);
    await tapKey(tester, enter);
    expect(app.gateway.calls, ['open hall']);
    expect(app.liveText, 'Uno');
    await tapKey(tester, enter, holding: option);
    expect(app.live, const ProjectionState());
  });
}
