import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/service_plan/service_step_notifier.dart';

import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

final ServicePlan _full =
    const ServicePlan(
          sermon: Sermon(topic: 'La fe', preacher: 'Ana Ruiz'),
        )
        .withReading(passageOfJohn('1'))
        .add(faithful.toProjectable())
        .add(praise.toProjectable())
        .add(forever.toProjectable())
        .add(passageOfJohn('4'));

const _maxItems = 6;

void main() {
  final question = find.byType(AlertDialog);

  Finder song(int index) => planRow(ServiceSection.music, index);

  void expectRowMarked(Finder row) {
    expect(mark, findsOneWidget);
    expect(
      find.descendant(of: row, matching: mark).evaluate().isNotEmpty ||
          markOn(row).evaluate().isNotEmpty,
      isTrue,
    );
  }

  List<String> music(ServiceApp app) => [
    for (final item in app.service.plan.itemsIn(ServiceSection.music))
      item.content.title,
  ];

  ServiceStep step(ServiceApp app) => app.container.read(serviceStepProvider);

  Future<ServiceApp> openPlan(
    WidgetTester tester, {
    ServiceStep at = ServiceStep.welcome,
  }) async {
    final app = ServiceApp(plan: _full);
    await app.open(tester);
    await openStep(tester, at);
    return app;
  }

  Future<void> markNext(WidgetTester tester) =>
      tapKey(tester, down, holding: command);

  Future<void> project(WidgetTester tester) =>
      tapKey(tester, enter, holding: option);

  Future<void> projectSecondSong(WidgetTester tester) async {
    await markNext(tester);
    await markNext(tester);
    await project(tester);
  }

  testWidgets('028 CA-16 the keys go through the five steps', (tester) async {
    final app = await openPlan(tester);
    final live = app.live;
    await write(tester, 'welcome-text', 'Hola a todos');
    await tapKey(tester, escapeKey);

    for (final expected in ServiceStep.values.skip(1)) {
      await tapKey(tester, right, holding: option);
      expect(step(app), expected);
      expect(app.live, live);
    }
    await tapKey(tester, right, holding: option);
    expect(step(app), ServiceStep.values.last);
    for (final expected in ServiceStep.values.reversed.skip(1)) {
      await tapKey(tester, left, holding: option);
      expect(step(app), expected);
    }
    expect(
      inside(keyed('welcome-text'), find.text('Hola a todos')),
      findsOneWidget,
    );
  });

  testWidgets('028 CA-17 every item of the service can be projected', (
    tester,
  ) async {
    final app = await openPlan(tester);
    final projected = <ServiceStep, Set<String?>>{};

    for (final current in ServiceStep.values) {
      await openStep(tester, current);
      final texts = projected[current] = {};
      for (var time = 0; time < _maxItems; time++) {
        await markNext(tester);
        await project(tester);
        if (app.liveText case final text?) texts.add(text);
      }
    }

    expect(projected[ServiceStep.welcome], {welcomeText});
    expect(projected[ServiceStep.reading], {'Juan 3, texto 1.'});
    expect(projected[ServiceStep.music], {
      'Primera frase\nCada día veo tu amor',
      'Uno',
      'Solo una',
    });
    expect(projected[ServiceStep.sermon], {
      _full.sermon.toProjectable().fragments.first.text,
      'Juan 3, texto 4.',
    });
    expect(projected[ServiceStep.announcements], {
      offeringAnnouncement.toProjectable().fragments.first.text,
    });
  });

  testWidgets('028 CA-17 nothing happens without a mark', (tester) async {
    final app = await openPlan(tester, at: ServiceStep.music);
    final live = app.live;

    await project(tester);
    await tapKey(tester, enter);
    await tapKey(tester, delete);

    expect(app.live, live);
    expect(music(app), hasLength(3));
  });

  testWidgets('028 CA-18 marking never projects and stops at the ends', (
    tester,
  ) async {
    final app = await openPlan(tester, at: ServiceStep.music);
    final live = app.live;

    for (final index in [0, 1, 2, 2]) {
      await markNext(tester);
      expectRowMarked(song(index));
      expect(app.live, live);
    }
    for (final index in [1, 0, 0]) {
      await tapKey(tester, up, holding: command);
      expectRowMarked(song(index));
    }
    await tapKey(tester, escapeKey);
    expect(mark, findsNothing);
    await tapKey(tester, up, holding: command);
    expectRowMarked(song(2));
    await tapKey(tester, right, holding: option);
    expect(mark, findsNothing);
  });

  testWidgets('028 CA-18 the plain arrows move what is live', (tester) async {
    final app = await openPlan(tester, at: ServiceStep.music);
    await projectSecondSong(tester);
    expect(app.liveText, 'Uno');

    await tapKey(tester, down);

    expect(app.liveText, 'Dos');
    expectRowMarked(song(1));
  });

  testWidgets('028 CA-19 a row is moved with its mark', (tester) async {
    final app = await openPlan(tester, at: ServiceStep.music);
    final live = app.live;
    await markNext(tester);

    await tapKey(tester, down, holding: option);
    expect(music(app), [praise.title, faithful.title, forever.title]);
    expectRowMarked(song(1));
    await tapKey(tester, down, holding: option);
    await tapKey(tester, down, holding: option);
    expect(music(app), [praise.title, forever.title, faithful.title]);
    expectRowMarked(song(2));
    await tapKey(tester, up, holding: option);
    expect(music(app), [praise.title, faithful.title, forever.title]);
    expect(app.live, live);

    await app.open(tester);
    await openStep(tester, ServiceStep.music);
    for (final (index, title) in music(app).indexed) {
      expect(inside(song(index), find.text(title)), findsOneWidget);
    }
  });

  testWidgets('028 CA-20 a row is removed and the mark goes on', (
    tester,
  ) async {
    final app = await openPlan(tester, at: ServiceStep.music);
    await markNext(tester);
    await markNext(tester);

    await tapKey(tester, delete);
    expect(question, findsNothing);
    expect(music(app), [faithful.title, forever.title]);
    expectRowMarked(song(1));

    await tapKey(tester, delete);
    expect(music(app), [faithful.title]);
    expectRowMarked(song(0));
    await tapKey(tester, delete);
    expect(music(app), isEmpty);
    expect(mark, findsNothing);
  });

  testWidgets('028 CA-20 a live row asks before it is removed', (tester) async {
    final app = await openPlan(tester, at: ServiceStep.music);
    await projectSecondSong(tester);
    final live = app.live;

    await tapKey(tester, delete);
    expect(question, findsOneWidget);
    await tapAndSettle(tester, inside(question, find.text('Cancelar')));
    expect(app.live, live);
    expect(music(app), hasLength(3));

    await tapKey(tester, delete);
    await tapAndSettle(tester, inside(question, find.text('Quitar')));
    expect(app.liveText, isNull);
    expect(music(app), [faithful.title, forever.title]);
  });

  testWidgets('028 CA-20 the fixed items are never removed', (tester) async {
    final app = await openPlan(tester);
    for (final current in [
      ServiceStep.welcome,
      ServiceStep.reading,
      ServiceStep.announcements,
    ]) {
      await openStep(tester, current);
      await markNext(tester);
      expect(mark, findsOneWidget);
      await tapKey(tester, delete);
      expect(question, findsNothing);
      expect(mark, findsOneWidget);
    }
    expect(keyed('plan-offering'), findsOneWidget);
    expect(app.service.plan.items, _full.items);
  });

  testWidgets('028 CA-21 two songs are added without the mouse', (
    tester,
  ) async {
    final app = ServiceApp();
    await app.open(tester);
    await tapKey(tester, right, holding: option);
    await tapKey(tester, right, holding: option);
    await tapKey(tester, LogicalKeyboardKey.keyK, holding: command);
    expect(isWriting(tester), isTrue);

    tester.testTextInput.enterText('amor');
    await tester.pumpAndSettle();
    expectRowMarked(keyed('song-result-praise'));
    await tapKey(tester, down);
    expectRowMarked(keyed('song-result-faithful'));
    await tapKey(tester, enter);
    expect(music(app), [faithful.title]);
    expect(isWriting(tester), isTrue);

    tester.testTextInput.enterText('cantare');
    await tester.pumpAndSettle();
    await tapKey(tester, enter);
    expect(music(app), [faithful.title, forever.title]);
    expect(app.liveText, welcomeText);
  });

  testWidgets('028 CA-22 the search command goes to the first field', (
    tester,
  ) async {
    await openPlan(tester);
    for (final (current, field) in [
      (ServiceStep.welcome, 'welcome-text'),
      (ServiceStep.music, 'song-search'),
      (ServiceStep.sermon, 'sermon-topic'),
      (ServiceStep.announcements, 'announcement-text'),
    ]) {
      await openStep(tester, current);
      await tapKey(tester, LogicalKeyboardKey.keyK, holding: command);
      final editable = tester.state<EditableTextState>(
        inside(keyed(field), find.byType(EditableText)),
      );
      expect(editable.widget.focusNode.hasFocus, isTrue, reason: field);
      await tapKey(tester, escapeKey);
    }

    await openStep(tester, ServiceStep.reading);
    await tapKey(tester, LogicalKeyboardKey.keyK, holding: command);
    expect(find.byType(PickerDialog), findsOneWidget);
  });

  testWidgets('028 CA-23 Escape leaves a field and keeps its text', (
    tester,
  ) async {
    await openPlan(tester, at: ServiceStep.sermon);
    await tapAndSettle(tester, keyed('sermon-topic'));
    await write(tester, 'sermon-topic', 'La gracia');

    await tapKey(tester, escapeKey);

    expect(isWriting(tester), isFalse);
    expect(
      inside(keyed('sermon-topic'), find.text('La gracia')),
      findsOneWidget,
    );
  });

  testWidgets('028 CA-23 Enter opens a row and Escape comes back', (
    tester,
  ) async {
    final app = await openPlan(tester, at: ServiceStep.music);
    final live = app.live;
    await markNext(tester);
    await markNext(tester);

    await tapKey(tester, enter);
    expect(lineTile(2), findsOneWidget);
    expect(app.live, live);
    await tapKey(tester, escapeKey);

    expect(lineTile(2), findsNothing);
    expect(step(app), ServiceStep.music);
    expect(song(1), findsOneWidget);
  });

  testWidgets('028 CA-24 a field with text keeps the keys to edit', (
    tester,
  ) async {
    final app = await openPlan(tester, at: ServiceStep.sermon);
    await tapAndSettle(tester, keyed('sermon-topic'));
    await write(tester, 'sermon-topic', 'La gracia');

    await tapKey(tester, left, holding: option);
    await tapKey(tester, right, holding: option);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, up, holding: command);
    await tapKey(tester, delete);

    expect(step(app), ServiceStep.sermon);
    expect(mark, findsNothing);
    expect(app.service.plan.items, _full.items);
  });

  testWidgets('028 CA-24 an open window keeps the service still', (
    tester,
  ) async {
    final app = await openPlan(tester, at: ServiceStep.reading);
    final live = app.live;
    await tapKey(tester, LogicalKeyboardKey.keyK, holding: command);
    expect(find.byType(PickerDialog), findsOneWidget);

    await tapKey(tester, down, holding: command);
    await tapKey(tester, enter, holding: option);
    await tapKey(tester, right, holding: option);

    expect(find.byType(PickerDialog), findsOneWidget);
    expect(step(app), ServiceStep.reading);
    expect(app.live, live);
  });

  testWidgets('028 CA-24 a written number has Escape first', (tester) async {
    final app = ServiceApp(
      plan: const ServicePlan().add(longSong),
      songs: [longSongEntity],
    );
    await app.open(tester);
    await openStep(tester, ServiceStep.music);
    await markNext(tester);
    await tapKey(tester, enter);
    await typeDigits(tester, '1');
    expect(app.container.read(pendingLineNumberProvider), 1);

    await tapKey(tester, escapeKey);

    expect(app.container.read(pendingLineNumberProvider), isNull);
    expect(lineTile(1), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('028 CA-25 the mark is not the live one, ${brightness.name}', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await openPlan(tester, at: ServiceStep.music);
      await projectSecondSong(tester);

      final palette = tester.element(mark).palette;
      expectRowMarked(song(1));
      expect(markColor(tester), isNotNull);
      expect(markColor(tester), isNot(palette.positive));
      expect(inside(song(1), find.text('En vivo')), findsOneWidget);
    });
  }
}
