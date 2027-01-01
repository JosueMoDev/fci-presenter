import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

import '../../support/fake_display_gateway.dart';
import '../../support/marks.dart';
import '../../support/service_app.dart';

const _sermon = Sermon(
  topic: 'La fe',
  preacher: 'Ana Ruiz',
  points: [
    SermonPoint(id: 'a', text: 'Creer', subpoints: [StyledText('Hebreos 11')]),
    SermonPoint(id: 'b', text: 'Esperar'),
    SermonPoint(id: 'c', text: 'Actuar'),
  ],
);
const _side = Output(id: 'side', name: 'Lateral', width: 1920, height: 1080);

void main() {
  Future<ServiceApp> openSermon(
    WidgetTester tester, {
    Sermon sermon = _sermon,
    Size window = const Size(1440, 1400),
  }) async {
    final app = ServiceApp(
      plan: const ServicePlan()
          .add(passageOfJohn('1-3'))
          .copyWith(sermon: sermon),
    );
    await app.open(tester, window: window);
    await openStep(tester, ServiceStep.sermon);
    return app;
  }

  Finder row(int index) => keyed('point-$index');

  List<String> saved(ServiceApp app) => [
    for (final point in app.service.plan.sermon.points) point.text,
  ];

  testWidgets('046 CA-05 a click projects one and the arrows go on', (
    tester,
  ) async {
    final app = await openSermon(tester);
    await projectRow(tester, row(1));
    expect(app.liveText, 'Esperar');
    expect(app.live.liveFragment?.citation, 'Punto 2');
    expect(inside(row(1), find.text('En vivo')), findsOneWidget);
    expect(find.text('En vivo'), findsOneWidget);

    await tapKey(tester, down);
    expect(app.liveText, 'Actuar');
    expect(inside(row(2), find.text('En vivo')), findsOneWidget);
    await tapKey(tester, down);
    expect(app.liveText, 'Actuar');
    await tapKey(tester, up);
    await tapKey(tester, up);
    expect(app.liveText, 'Creer');
    expect(app.live.liveFragment?.points?.points.single.subpoints, const [
      StyledText('Hebreos 11'),
    ]);
  });

  testWidgets('046 CA-05 a point goes to only one screen', (tester) async {
    final app = await openSermon(tester);
    app.gateway.connect([hall, _side]);
    await tester.pumpAndSettle();
    final outputs = app.container.read(outputsProvider.notifier);
    await outputs.toggle(hall);
    await outputs.toggle(_side);
    await tester.pumpAndSettle();
    final live = app.live;
    await tapAndSettle(tester, inside(row(1), find.byTooltip('Proyectar en…')));
    await tapAndSettle(tester, find.text('Lateral').last);
    if (find.text('Proyectar').evaluate().isNotEmpty) {
      await tapAndSettle(tester, find.text('Proyectar').last);
    }
    String? shown() => app.container
        .read(apartOutputsProvider)['side']
        ?.projection
        .liveFragment
        ?.text;
    expect(shown(), 'Esperar');
    expect(app.live, live);
    await tapAndSettle(tester, keyed('edit-points'));
    await write(tester, 'written-line-2', 'Esperar\nActuar\nAmar');
    await tapAndSettle(tester, keyed('save-points'));
    final apart = app.container.read(apartOutputsProvider.notifier)
      ..next('side')
      ..next('side');
    await tester.pumpAndSettle();
    expect(shown(), 'Amar');
    apart.release('side');
    await tester.pumpAndSettle();
  });

  testWidgets('046 CA-08 they stay, leave with the service and come back', (
    tester,
  ) async {
    final app = await openSermon(tester);
    await projectRow(tester, row(1));
    final before = app.container;
    await app.open(tester);
    before.dispose();
    expect(app.liveText, 'Esperar');
    await openStep(tester, ServiceStep.sermon);
    expect(row(2), findsOneWidget);
    await app.service.finish();
    await app.service.recover();
    expect(saved(app), ['Creer', 'Esperar', 'Actuar']);
  });

  testWidgets('046 CA-09 without points the step is the one of always', (
    tester,
  ) async {
    final app = await openSermon(
      tester,
      sermon: const Sermon(topic: 'La fe', preacher: 'Ana'),
    );
    expect(row(0), findsNothing);
    await tapAndSettle(tester, keyed('project-sermon'));
    expect(app.liveText, 'La fe');
    await projectRow(tester, planRow(ServiceSection.verses, 0));
    expect(app.liveText, 'Juan 3, texto 1.');
    app.container.read(projectionProvider.notifier).clear();
  });

  testWidgets('046 CA-07 a verse goes in between and the points go on', (
    tester,
  ) async {
    final app = await openSermon(tester);
    await projectRow(tester, row(1));
    await projectRow(tester, planRow(ServiceSection.verses, 0));
    expect(app.liveText, 'Juan 3, texto 1.');
    await projectRow(tester, row(2));
    expect(app.liveText, 'Actuar');
  });

  testWidgets('053 RF-3 a row only has its number, its text and its button', (
    tester,
  ) async {
    await openSermon(tester);
    expect(inside(row(0), find.text('1')), findsOneWidget);
    expect(inside(row(0), find.text('Creer')), findsOneWidget);
    expect(inside(row(0), find.text('Hebreos 11')), findsNothing);
    expect(inside(row(0), find.byType(IconButton)), findsOneWidget);
    expect(find.text('Último proyectado'), findsNothing);
  });

  testWidgets('053 RF-3 the live point is green with its button', (
    tester,
  ) async {
    await openSermon(tester);
    await projectRow(tester, row(1));
    Color? colorOf(int index) => tester
        .widget<IconButton>(inside(row(index), find.byType(IconButton)))
        .style
        ?.foregroundColor
        ?.resolve(const {});
    final palette = tester.element(row(1)).palette;
    expect(colorOf(1), palette.positive);
    expect(colorOf(0), palette.mutedText);
  });

  testWidgets('053 RF-3 a marked point is projected and opened', (
    tester,
  ) async {
    final app = await openSermon(tester);
    await tapAndSettle(tester, find.text('Predicación').last);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, down, holding: command);
    expectMarked(find.text('Creer'));
    await tapKey(tester, enter, holding: option);
    expect(app.liveText, 'Creer');
    await tapKey(tester, down, holding: command);
    await tapKey(tester, enter);
    expect(keyed('save-points'), findsOneWidget);
  });

  testWidgets('053 RF-3 the keyboard chooses a screen for card and points', (
    tester,
  ) async {
    final app = await openSermon(tester);
    app.gateway.connect([hall, _side]);
    await tester.pumpAndSettle();
    final outputs = app.container.read(outputsProvider.notifier);
    await outputs.toggle(hall);
    await outputs.toggle(_side);
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Predicación').last);
    for (var mark = 0; mark < 2; mark++) {
      await tapKey(tester, down, holding: command);
      await tapKey(tester, LogicalKeyboardKey.keyP, holding: command);
      expect(find.text('Lateral').hitTestable(), findsWidgets);
      await tapKey(tester, LogicalKeyboardKey.escape);
    }
    expect(app.container.read(apartOutputsProvider), isEmpty);
  });

  testWidgets('053 RF-6 all together there is one screen for every row', (
    tester,
  ) async {
    final app = await openSermon(
      tester,
      sermon: _sermon.copyWith(pointsMode: PointsMode.together),
    );
    await projectRow(tester, row(1));
    final live = app.live;
    expect(live.liveFragment?.points?.points, hasLength(3));
    expect(find.text('En vivo'), findsNWidgets(3));
    await tapKey(tester, down);
    await tapKey(tester, up);
    expect(app.live, live);
  });

  testWidgets('053 RF-6 the topic of the next points follows the field', (
    tester,
  ) async {
    final app = await openSermon(tester);
    await projectRow(tester, row(0));
    final shown = app.live.liveFragment;
    await write(tester, 'sermon-topic', 'La esperanza');
    expect(app.live.liveFragment, shown);
    app.container.read(projectionProvider.notifier).next();
    expect(app.live.liveFragment?.points?.topic, 'La esperanza');
  });
}
