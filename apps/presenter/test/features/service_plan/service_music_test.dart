import 'package:core/core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';

import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

void main() {
  Finder result(Song song) => keyed('song-result-${song.id}');

  List<String> added(ServiceApp app) => [
    for (final item in app.service.plan.itemsIn(ServiceSection.music))
      item.content.title,
  ];

  ServicePlan planWith(List<Song> songs) => songs.fold(
    const ServicePlan(),
    (plan, song) => plan.add(song.toProjectable()),
  );

  Future<ServiceApp> openMusic(
    WidgetTester tester, {
    List<Song> songs = const [],
  }) async {
    final app = ServiceApp(plan: planWith(songs));
    await app.open(tester);
    await openStep(tester, ServiceStep.music);
    return app;
  }

  testWidgets('CA-12 finds by name, artist or lyrics without accents', (
    tester,
  ) async {
    await openMusic(tester);
    expect(result(praise), findsNothing);

    for (final (query, song) in [
      ('CANTARE', forever),
      ('jose pena', praise),
      ('cada dia veo', faithful),
    ]) {
      await write(tester, 'song-search', query);
      expect(result(song), findsOneWidget, reason: query);
      expect(find.textContaining('No hay canciones'), findsNothing);
    }
  });

  testWidgets('CA-12 the phrase only shows when the lyrics match', (
    tester,
  ) async {
    await openMusic(tester);
    await write(tester, 'song-search', 'amor');

    expect(
      inside(result(faithful), find.textContaining('Cada día veo tu amor')),
      findsOneWidget,
    );
    expect(
      inside(result(praise), find.textContaining('En la letra')),
      findsNothing,
    );
    expect(inside(result(praise), find.text('José Peña')), findsOneWidget);
  });

  testWidgets('CA-12 an added song is not offered again', (tester) async {
    final app = await openMusic(tester);
    await write(tester, 'song-search', 'amor');
    await tapAndSettle(tester, result(praise));

    expect(added(app), ['Grande es tu amor']);
    expect(
      tester.widget<TextField>(keyed('song-search')).controller?.text,
      isEmpty,
    );

    await write(tester, 'song-search', 'amor');
    expect(result(praise), findsNothing);
    expect(result(faithful), findsOneWidget);

    await write(tester, 'song-search', 'zzz');
    expect(find.text('No hay canciones que coincidan.'), findsOneWidget);
  });

  testWidgets('CA-13 the list keeps the order and can be dragged', (
    tester,
  ) async {
    final app = await openMusic(tester, songs: [faithful, praise, forever]);
    for (final (index, song) in [faithful, praise, forever].indexed) {
      final row = planRow(ServiceSection.music, index);
      expect(inside(row, find.text('${index + 1}')), findsOneWidget);
      expect(inside(row, find.text(song.title)), findsOneWidget);
    }

    final gesture = await tester.startGesture(
      tester.getCenter(planRow(ServiceSection.music, 2)),
      kind: PointerDeviceKind.mouse,
    );
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(const Offset(0, -16));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(added(app), [
      'Cantaré por siempre',
      'Tu fidelidad',
      'Grande es tu amor',
    ]);
    expect(app.liveText, welcomeText);
  });

  testWidgets('CA-20 a song added from Música is here only once', (
    tester,
  ) async {
    final app = ServiceApp();
    await app.open(tester);
    await openSection(tester, 'songs');
    for (var time = 0; time < 2; time++) {
      await tapAndSettle(
        tester,
        inside(keyed('open-praise'), find.byTooltip('Agregar al servicio')),
      );
    }
    await openSection(tester, 'service');
    await openStep(tester, ServiceStep.music);

    expect(added(app), ['Grande es tu amor']);
    expect(planRow(ServiceSection.music, 0), findsOneWidget);
    expect(planRow(ServiceSection.music, 1), findsNothing);
  });

  testWidgets('CA-21 a song projects one line and stops at the end', (
    tester,
  ) async {
    final app = await openMusic(tester, songs: [praise]);
    await projectRow(tester, planRow(ServiceSection.music, 0));
    expect(app.liveText, 'Uno');

    for (var time = 0; time < 3; time++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(app.liveText, 'Dos');
  });

  testWidgets('CA-22 removing what is live leaves only the background', (
    tester,
  ) async {
    final app = await openMusic(tester, songs: [praise, forever]);
    await projectRow(tester, planRow(ServiceSection.music, 0));

    await removeRow(tester, planRow(ServiceSection.music, 1));
    expect(app.liveText, 'Uno');

    await removeRow(tester, planRow(ServiceSection.music, 0));
    expect(app.live, const ProjectionState());
    expect(await app.songs.find('praise'), praise);
  });

  testWidgets('CA-23 the live row has a green border and says it', (
    tester,
  ) async {
    await openMusic(tester, songs: [praise, forever]);
    await projectRow(tester, planRow(ServiceSection.music, 1));

    final green = Border.all(
      color: tester.element(stepCircle(ServiceStep.music)).palette.positive,
    ).top.color;
    bool isGreen(int index) => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: planRow(ServiceSection.music, index),
            matching: find.byType(DecoratedBox),
            matchRoot: true,
          ),
        )
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .any((decoration) => decoration.border?.top.color == green);

    for (final (index, isLive) in [(0, false), (1, true)]) {
      expect(isGreen(index), isLive);
      expect(
        inside(planRow(ServiceSection.music, index), find.text('En vivo')),
        isLive ? findsOneWidget : findsNothing,
      );
    }
  });

  testWidgets('CA-27 a click on a row opens it and projects nothing', (
    tester,
  ) async {
    final app = await openMusic(tester, songs: [praise]);

    await tapAndSettle(
      tester,
      inside(planRow(ServiceSection.music, 0), find.text(praise.title)),
    );
    expect(lineTile(2), findsOneWidget);
    expect(app.liveText, welcomeText);

    await goBack(tester);
    expect(find.text('Paso 3 de 5'), findsOneWidget);
  });
}
