import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/fake_assets.dart';
import '../../support/image_shades.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';
import '../../support/service_app.dart';

const _main = Output(id: 'main', name: 'Salón', width: 1920, height: 1080);
const _band = Output(id: 'band', name: 'Músicos', width: 1920, height: 1080);
const _desk = Output(id: 'desk', name: 'Pastor', width: 1280, height: 720);
const List<Output> _all = [_main, _band, _desk];

final ServicePlan _plan =
    const ServicePlan(
          sermon: Sermon(topic: 'La fe', preacher: 'Ana Ruiz'),
        )
        .withReading(passageOfJohn('1'))
        .add(praise.toProjectable())
        .add(faithful.toProjectable())
        .add(sampleFile);

void main() {
  setUpAll(() async {
    await loadRealFonts();
    await FakeAssets.prepare();
  });

  final dialog = keyed('project-to');
  final button = find.byTooltip('Proyectar en…');
  const back = 'Volver a lo general';

  Finder song(int index) => planRow(ServiceSection.music, index);
  Finder target(String id) => keyed('target-$id');
  Finder chosen(String id) => inside(target(id), lineIcon(LineIcons.check));

  String? shown(WidgetTester tester, String id) => tester
      .widget<OutputView>(inside(outputStage(id), find.byType(OutputView)))
      .state
      .liveFragment
      ?.text;

  void expectShown(WidgetTester tester, Map<String, String?> texts) {
    for (final MapEntry(key: id, value: text) in texts.entries) {
      expect(shown(tester, id), text, reason: id);
    }
  }

  Future<ServiceApp> openWith(
    WidgetTester tester, {
    List<String> projecting = const ['main', 'band', 'desk'],
    ServiceStep at = ServiceStep.music,
  }) async {
    final app = ServiceApp(plan: _plan);
    await app.open(tester, window: const Size(1920, 1200));
    app.gateway.connect(_all);
    await tester.pumpAndSettle();
    for (final id in projecting) {
      await pressInCard(tester, id, 'Proyectar');
    }
    await openStep(tester, at);
    return app;
  }

  Future<void> ask(WidgetTester tester, Finder row) =>
      tapAndSettle(tester, inside(row, button));

  Future<void> confirm(WidgetTester tester) =>
      tapAndSettle(tester, inside(dialog, find.text('Proyectar')));

  Future<void> send(WidgetTester tester, int index, String id) async {
    await ask(tester, song(index));
    await tapAndSettle(tester, target(id));
    await confirm(tester);
  }

  Future<void> pressTooltip(WidgetTester tester, String id, String label) =>
      tapAndSettle(tester, inCard(id, find.byTooltip(label)));

  testWidgets('029 CA-01 it needs two projecting screens', (tester) async {
    await openWith(tester, projecting: ['main']);
    await tapKey(tester, down, holding: command);
    expect(button, findsNothing);
    await tapKey(tester, LogicalKeyboardKey.keyP, holding: command);
    expect(dialog, findsNothing);

    await pressInCard(tester, 'band', 'Proyectar');
    expect(inside(song(0), button), findsOneWidget);
    await tapKey(tester, LogicalKeyboardKey.keyP, holding: command);
    expect(dialog, findsNothing);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, LogicalKeyboardKey.keyP, holding: command);
    expect(dialog, findsOneWidget);
    expect(inside(dialog, find.text(praise.title)), findsOneWidget);
  });

  testWidgets('029 CA-01 every item of the service has the button', (
    tester,
  ) async {
    await openWith(tester);
    for (final step in ServiceStep.values) {
      await openStep(tester, step);
      expect(button, findsWidgets, reason: step.name);
    }
    for (final section in ['songs', 'bible', 'announcements']) {
      await openSection(tester, section);
      expect(button, findsNothing, reason: section);
    }
  });

  testWidgets('029 CA-02 it starts in all and lists the projecting ones', (
    tester,
  ) async {
    await openWith(tester, projecting: ['main', 'band']);
    await ask(tester, song(0));

    expect(chosen('all'), findsOneWidget);
    expect(inside(target('all'), find.text('Todas las pantallas')), findsOne);
    expect(inside(target('main'), find.text('Salón')), findsOneWidget);
    expect(inside(target('band'), find.text('Músicos')), findsOneWidget);
    expect(target('desk'), findsNothing);
  });

  testWidgets('029 CA-03 looking at the options projects nothing', (
    tester,
  ) async {
    final app = await openWith(tester);
    final live = app.live;
    await ask(tester, song(0));
    for (final id in ['main', 'band', 'desk', 'desk']) {
      await tapKey(tester, down);
      expect(chosen(id), findsOneWidget);
    }
    await tapKey(tester, up);
    expect(chosen('band'), findsOneWidget);

    await tapKey(tester, escapeKey);

    expect(dialog, findsNothing);
    expect(app.live, live);
    expectShown(tester, {for (final output in _all) output.id: welcomeText});
  });

  testWidgets('029 CA-04 CA-13 the keyboard sends it to one screen', (
    tester,
  ) async {
    final app = await openWith(tester);
    final live = app.live;
    await tapKey(tester, down, holding: command);
    await tapKey(tester, LogicalKeyboardKey.keyP, holding: command);
    await tapKey(tester, down);
    await tapKey(tester, down);
    await tapKey(tester, enter);

    expect(dialog, findsNothing);
    expect(app.live, live);
    expectShown(tester, {
      'main': welcomeText,
      'band': 'Uno',
      'desk': welcomeText,
    });
  });

  testWidgets('029 CA-04 a verse goes to one screen', (tester) async {
    final app = await openWith(tester, at: ServiceStep.reading);
    final live = app.live;
    await tapAndSettle(tester, button);
    await tapAndSettle(tester, target('desk'));
    await confirm(tester);

    expect(app.live, live);
    expectShown(tester, {'main': welcomeText, 'desk': 'Juan 3, texto 1.'});
  });

  testWidgets('029 CA-04 the real window shows only its own content', (
    tester,
  ) async {
    final app = await openWith(tester);
    await send(tester, 0, 'band');
    final container = app.container;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: UncontrolledProviderScope(
          container: container,
          child: const Column(
            children: [
              Expanded(child: LiveOutput(outputId: 'main')),
              Expanded(child: LiveOutput(outputId: 'band')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      [
        for (final view in tester.widgetList<OutputView>(
          find.byType(OutputView),
        ))
          view.state.liveFragment?.text,
      ],
      [welcomeText, 'Uno'],
    );
  });

  testWidgets('029 CA-04 CA-06 the open windows follow every change', (
    tester,
  ) async {
    final app = ServiceApp(plan: _plan);
    await app.open(tester, window: const Size(1920, 1200));
    final container = app.container;
    Widget sharing(Widget child) =>
        UncontrolledProviderScope(container: container, child: child);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            Expanded(child: sharing(const LiveOutput(outputId: 'main'))),
            Expanded(flex: 9, child: sharing(const PresenterApp())),
            Expanded(child: sharing(const LiveOutput(outputId: 'band'))),
          ],
        ),
      ),
    );
    app.gateway.connect(_all);
    await tester.pumpAndSettle();
    List<String?> windows() => [
      for (final view in tester.widgetList<OutputView>(
        inside(find.byType(LiveOutput), find.byType(OutputView)),
      ))
        view.state.liveFragment?.text,
    ];

    await openStep(tester, ServiceStep.music);
    expect(button, findsNothing);
    for (final id in ['main', 'band']) {
      await pressInCard(tester, id, 'Proyectar');
    }
    expect(button, findsWidgets);
    await send(tester, 0, 'band');
    expect(windows(), [welcomeText, 'Uno']);
    await pressTooltip(tester, 'band', 'Siguiente en Músicos');
    expect(windows(), [welcomeText, 'Dos']);
    await projectRow(tester, song(1));
    final text = faithful.toProjectable().fragments.first.text;
    expect(windows(), [text, 'Dos']);
    await pressTooltip(tester, 'band', back);
    expect(windows(), [text, text]);
  });

  testWidgets('029 CA-05 all the screens leaves none apart', (tester) async {
    final app = await openWith(tester);
    await send(tester, 0, 'band');

    await ask(tester, song(1));
    await confirm(tester);

    final text = faithful.toProjectable().fragments.first.text;
    expect(app.liveText, text);
    expectShown(tester, {for (final output in _all) output.id: text});
    expect(find.byTooltip(back), findsNothing);
  });

  testWidgets('029 CA-06 the usual commands do not touch it', (tester) async {
    final app = await openWith(tester);
    await send(tester, 0, 'band');
    void expectKept(String? general) =>
        expectShown(tester, {'main': general, 'band': 'Uno', 'desk': general});

    await projectRow(tester, song(1));
    expectKept('Primera frase\nCada día veo tu amor');
    await tapKey(tester, down);
    expectKept('Otra línea');
    await tapAndSettle(tester, inside(song(1), find.text(faithful.title)));
    await typeDigits(tester, '1');
    await tester.pumpAndSettle();
    expectKept('Primera frase\nCada día veo tu amor');

    await tapKey(tester, delete, holding: option);
    expect(app.live.mode, ProjectionMode.textHidden);
    expect(
      tester
          .widget<OutputView>(
            inside(outputStage('band'), find.byType(OutputView)),
          )
          .state
          .mode,
      ProjectionMode.normal,
    );
    await tapKey(tester, delete, holding: command);
    expectKept(null);
  });

  testWidgets('029 CA-07 the card says what is apart and gives it back', (
    tester,
  ) async {
    await openWith(tester);
    expect(find.byTooltip(back), findsNothing);
    await send(tester, 0, 'band');

    expect(
      inCard('band', find.text('Aparte: ${praise.title}')),
      findsOneWidget,
    );
    expect(inCard('main', find.textContaining('Aparte')), findsNothing);
    expect(find.text('En vivo: Bienvenida'), findsOneWidget);
    expect(inside(song(0), find.text('En vivo')), findsNothing);

    await projectRow(tester, song(1));
    await pressTooltip(tester, 'band', back);
    expectShown(tester, {'band': 'Primera frase\nCada día veo tu amor'});
    expect(find.byTooltip(back), findsNothing);
  });

  testWidgets('029 CA-08 its lines move only in that screen', (tester) async {
    final app = await openWith(tester);
    final live = app.live;
    await send(tester, 0, 'band');

    for (final (label, text) in [
      ('Anterior en Músicos', 'Uno'),
      ('Siguiente en Músicos', 'Dos'),
      ('Siguiente en Músicos', 'Dos'),
      ('Anterior en Músicos', 'Uno'),
    ]) {
      await pressTooltip(tester, 'band', label);
      expectShown(tester, {'main': welcomeText, 'band': text});
    }
    expect(app.live, live);
  });

  testWidgets('029 CA-08 a single line has nothing to move', (tester) async {
    await openWith(tester, at: ServiceStep.reading);
    await tapAndSettle(tester, button);
    await tapAndSettle(tester, target('band'));
    await confirm(tester);
    await openStep(tester, ServiceStep.welcome);
    await tapAndSettle(tester, button);
    await tapAndSettle(tester, target('desk'));
    await confirm(tester);

    expect(inCard('desk', find.byTooltip(back)), findsOneWidget);
    expect(inCard('desk', find.byTooltip('Siguiente en Pastor')), findsNothing);
  });

  testWidgets('029 CA-09 turning it off gives it back', (tester) async {
    await openWith(tester);
    await send(tester, 0, 'band');

    await pressInCard(tester, 'band', 'Dejar de proyectar');
    expectShown(tester, {for (final output in _all) output.id: welcomeText});
    await pressInCard(tester, 'band', 'Proyectar');
    expectShown(tester, {'band': welcomeText});
  });

  testWidgets('029 CA-09 a reconnected screen keeps only its own', (
    tester,
  ) async {
    final app = await openWith(tester, projecting: ['main', 'band']);
    await send(tester, 0, 'band');

    app.gateway.connect([_main, _desk]);
    await tester.pumpAndSettle();
    await pressInCard(tester, 'desk', 'Proyectar');
    expectShown(tester, {'main': welcomeText, 'desk': welcomeText});

    app.gateway.connect(_all);
    await tester.pumpAndSettle();
    expectShown(tester, {
      'main': welcomeText,
      'band': 'Uno',
      'desk': welcomeText,
    });
  });

  testWidgets('029 CA-09 another screen never inherits it', (tester) async {
    final app = await openWith(tester);
    await send(tester, 0, 'band');
    app.gateway.connect([_main, _desk]);
    await tester.pumpAndSettle();

    app.gateway.connect([_main, _desk, _band.copyWith(name: 'Otra TV')]);
    await tester.pumpAndSettle();

    expectShown(tester, {'band': welcomeText});
  });

  testWidgets('029 CA-10 nothing apart is kept for the next time', (
    tester,
  ) async {
    final app = await openWith(tester);
    await send(tester, 0, 'band');
    await tester.pump(const Duration(seconds: 2));
    expect(
      app.session.session?.projection.liveFragment?.text,
      anyOf(isNull, welcomeText),
    );

    await app.open(tester, window: const Size(1920, 1200));
    app.gateway.connect(_all);
    await tester.pumpAndSettle();
    await pressInCard(tester, 'band', 'Proyectar');

    expect(app.liveText, welcomeText);
    expectShown(tester, {for (final output in _all) output.id: welcomeText});
  });

  testWidgets('029 CA-11 a lost screen never sends it to the others', (
    tester,
  ) async {
    final app = await openWith(tester);
    final live = app.live;
    await ask(tester, song(0));
    await tapAndSettle(tester, target('band'));
    app.gateway.connect([_main, _desk]);
    await tester.pumpAndSettle();

    expect(target('band'), findsNothing);
    expect(chosen('all'), findsOneWidget);
    for (var time = 0; time < 3; time++) {
      await tapKey(tester, enter);
    }
    expect(dialog, findsOneWidget);
    expect(app.live, live);
    expectShown(tester, {'main': welcomeText, 'desk': welcomeText});

    await tapAndSettle(tester, target('all'));
    await tapKey(tester, enter);
    expect(dialog, findsNothing);
    expect(app.liveText, 'Uno');
  });

  testWidgets('029 CA-12 the usual Proyectar still goes to all', (
    tester,
  ) async {
    await openWith(tester);
    await projectRow(tester, song(0));

    expectShown(tester, {for (final output in _all) output.id: 'Uno'});
    expect(dialog, findsNothing);
  });

  testWidgets('029 CA-13 the reader says which option is chosen', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openWith(tester);
    await ask(tester, song(0));

    expect(
      tester.getSemantics(target('all')),
      isSemantics(label: 'Todas las pantallas', isSelected: true),
    );
    expect(
      tester.getSemantics(target('band')),
      isSemantics(label: 'Músicos', isSelected: false),
    );
    handle.dispose();
  });

  testWidgets('029 CA-07 giving it back is in the line of the buttons', (
    tester,
  ) async {
    final app = await openWith(tester, projecting: ['main', 'band']);
    app.gateway.connect([_main, _band]);
    await tester.pumpAndSettle();
    await send(tester, 0, 'band');
    for (final size in const [Size(1920, 1200), desktopWindow]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.byTooltip(back)).dy,
        moreOrLessEquals(
          tester.getCenter(inCard('band', find.text('Dejar de proyectar'))).dy,
          epsilon: 1,
        ),
        reason: '$size',
      );
    }
  });

  testWidgets('029 the cards and the window fit any size', (tester) async {
    await openWith(tester);
    await send(tester, 0, 'band');
    await useImage(tester);
    for (final size in const [
      Size(2560, 1440),
      Size(1280, 800),
      Size(1100, 800),
      Size(800, 700),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$size');
      await ask(tester, song(0));
      expect(tester.takeException(), isNull, reason: '$size');
      await tapKey(tester, escapeKey);
    }
  });
}
