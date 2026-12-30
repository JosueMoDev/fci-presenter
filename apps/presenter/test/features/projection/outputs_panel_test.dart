import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/projection/widgets/live_panel.dart';
import 'package:presenter/features/workspace/widgets/section_panel.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';

const _operatorMonitor = Output(
  id: 'operator',
  name: 'Monitor del operador',
  width: 2560,
  height: 1600,
  hasOperator: true,
);
const _projector = Output(
  id: 'projector',
  name: 'Proyector',
  width: 1920,
  height: 1080,
);
const _failure = 'No se pudo cambiar la salida. Intenta de nuevo.';

List<Output> _screens(int count) => [
  for (var number = 1; number <= count; number++)
    Output(id: '$number', name: 'Pantalla $number', width: 1920, height: 1080),
];

void main() {
  setUpAll(loadRealFonts);

  Finder inPanel(Finder finder) =>
      find.descendant(of: find.byType(LivePanel), matching: finder);

  final controls = [
    inPanel(find.text('Limpiar')),
    inPanel(find.text('Solo fondo')),
    inPanel(find.byTooltip('Anterior')),
    inPanel(find.byTooltip('Siguiente')),
  ];

  List<Rect> cardsOf(WidgetTester tester, List<Output> outputs) => [
    for (final output in outputs) tester.getRect(outputCard(output.id)),
  ];

  testWidgets('027 CA-01 the outputs have no tab', (tester) async {
    await pumpOutputCards(tester, [_projector]);

    expect(LibrarySection.values.map((section) => section.label), [
      'Música',
      'Biblia',
      'Anuncios',
      'Mi servicio',
      'Ajustes',
    ]);
    expect(find.text('Pantallas'), findsNothing);
  });

  testWidgets('027 CA-02 every tab has the cards, with nothing above', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_operatorMonitor, _projector]);

    for (final section in LibrarySection.values) {
      await openSection(tester, section.name);

      expect(inPanel(outputCard('operator')), findsOneWidget);
      expect(inPanel(outputCard('projector')), findsOneWidget);
      final top = tester.getRect(outputCard('projector')).top;
      for (final element in inPanel(find.byType(RichText)).evaluate()) {
        final text = tester.getRect(find.byWidget(element.widget));
        expect(text.top, greaterThanOrEqualTo(top));
      }
    }
  });

  for (final (window, perRow) in [
    (desktopWindow, 2),
    (const Size(1440, 900), 2),
    (const Size(1920, 1080), 3),
    (const Size(2560, 1440), 4),
  ]) {
    testWidgets('027 CA-09 $perRow cards share a row in $window', (
      tester,
    ) async {
      final outputs = _screens(5);
      await pumpOutputCards(tester, outputs, window: window);
      final cards = cardsOf(tester, outputs);

      expect(cards.where((card) => card.top == cards.first.top).length, perRow);
      expect(cards[1].left - cards[0].right, closeTo(12, 0.5));
      expect(cards[perRow].top - cards[0].bottom, closeTo(12, 0.5));
      for (final (index, output) in outputs.indexed) {
        expect(cards[index].width, greaterThanOrEqualTo(260));
        for (final label in ['Proyectar', 'Aa']) {
          final button = tester.getRect(inCard(output.id, find.text(label)));
          expect(cards[index].expandToInclude(button), cards[index]);
        }
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('027 CA-10 fewer outputs share the whole width', (tester) async {
    final gateway = await pumpOutputCards(
      tester,
      _screens(4),
      window: const Size(2560, 1440),
    );
    final four = cardsOf(tester, _screens(4));

    for (var count = 3; count > 0; count--) {
      gateway.connect(_screens(count));
      await tester.pumpAndSettle();
      final cards = cardsOf(tester, _screens(count));

      expect(cards.map((card) => card.top).toSet(), hasLength(1));
      expect(cards.first.left, closeTo(four.first.left, 0.5));
      expect(cards.last.right, closeTo(four.last.right, 0.5));
    }
  });

  testWidgets('027 CA-11 the controls stay in view with many outputs', (
    tester,
  ) async {
    final outputs = _screens(8);
    await pumpOutputCards(tester, outputs);
    final before = [for (final control in controls) tester.getRect(control)];

    await tester.ensureVisible(inCard('8', find.text('Proyectar')));
    await tester.pumpAndSettle();

    expect(inCard('8', find.text('Proyectar')).hitTestable(), findsOneWidget);
    for (final (index, control) in controls.indexed) {
      expect(control.hitTestable(), findsOneWidget);
      expect(tester.getRect(control), before[index]);
    }
  });

  testWidgets('027 CA-14 a new output waits and a lost one stops nobody', (
    tester,
  ) async {
    final gateway = await pumpOutputCards(tester, [_projector]);
    await pressInCard(tester, 'projector', 'Proyectar');
    final live = shownState(tester);

    gateway.connect([_projector, ..._screens(1)]);
    await tester.pumpAndSettle();
    expect(inCard('1', find.text('Sin proyectar')), findsOneWidget);
    expect(gateway.calls, ['open projector']);

    await pressInCard(tester, '1', 'Proyectar');
    gateway.connect(_screens(1));
    await tester.pumpAndSettle();
    expect(outputCard('projector'), findsNothing);
    expect(inCard('1', find.text('Proyectando')), findsOneWidget);
    expect(shownState(tester), live);

    gateway.connect([_projector, ..._screens(1)]);
    await tester.pumpAndSettle();
    expect(inCard('projector', find.text('Proyectando')), findsOneWidget);
    expect(shownState(tester), live);
  });

  testWidgets('027 CA-15 the summary says if it is live or ready', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_projector]);
    expect(inPanel(find.text('Preparado: Doce')), findsOneWidget);

    await pressInCard(tester, 'projector', 'Proyectar');
    expect(inPanel(find.text('En vivo: Doce')), findsOneWidget);

    await tapOn(tester, controls.first);
    expect(inPanel(find.text('Nada en vivo')), findsOneWidget);
  });

  testWidgets('027 CA-16 without outputs the service can be prepared', (
    tester,
  ) async {
    await pumpOutputCards(tester, []);

    expect(inPanel(find.text('No hay pantallas conectadas')), findsOneWidget);
    expect(
      inPanel(
        find.text(
          'Conecta la TV por cable o por AirPlay y aparecerá aquí sola.',
        ),
      ),
      findsOneWidget,
    );
    expect(inPanel(find.byType(OutputView)), findsNothing);
    expect(inPanel(find.text('Preparado: Doce')), findsOneWidget);

    await openSection(tester, 'service');
    expect(
      find.byKey(const ValueKey('service-next')).hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('027 CA-18 a failure is told in the panel', (tester) async {
    final gateway = await pumpOutputCards(tester, [_projector]);
    gateway.succeeds = false;

    await pressInCard(tester, 'projector', 'Proyectar');
    expect(inPanel(find.text(_failure)).hitTestable(), findsOneWidget);

    gateway.succeeds = true;
    await pressInCard(tester, 'projector', 'Proyectar');
    expect(find.text(_failure), findsNothing);
    expect(inCard('projector', find.text('Proyectando')), findsOneWidget);
  });

  testWidgets('027 CA-19 the screen reader hears each change', (tester) async {
    final gateway = await pumpOutputCards(tester, []);
    List<String> heard() => [
      for (final announcement in tester.takeAnnouncements())
        announcement.message,
    ];
    heard();

    gateway.connect([_projector]);
    await tester.pumpAndSettle();
    expect(heard(), ['Proyector, conectada']);

    await pressInCard(tester, 'projector', 'Proyectar');
    expect(heard(), ['Proyector, proyectando']);

    await pressInCard(tester, 'projector', 'Dejar de proyectar');
    expect(heard(), ['Proyector, sin proyectar']);

    gateway.connect([]);
    await tester.pumpAndSettle();
    expect(heard(), ['Proyector, desconectada']);
  });

  testWidgets('the keyboard still works after opening an output', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_projector]);

    await pressInCard(tester, 'projector', 'Proyectar');
    await press(tester, LogicalKeyboardKey.arrowDown);

    expect(liveText(tester), 'Doce, texto 2');
  });

  for (final width in [1280.0, 1440.0, 1920.0, 2560.0]) {
    testWidgets('027 CA-22 both sides share what is left in $width', (
      tester,
    ) async {
      await pumpOutputCards(tester, [_projector], window: Size(width, 900));
      final panel = tester.getRect(find.byType(LivePanel));
      final content = tester.getRect(find.byType(SectionPanel));

      expect(panel.width, greaterThanOrEqualTo(560));
      expect(content.width - panel.width, closeTo(60, 1));
      expect(content.left, greaterThan(panel.right));
    });
  }

  for (final window in [const Size(1100, 800), narrowWindow]) {
    testWidgets('027 CA-22 the panel goes above the content in $window', (
      tester,
    ) async {
      await pumpOutputCards(tester, [
        _operatorMonitor,
        _projector,
      ], window: window);
      final panel = tester.getRect(find.byType(LivePanel));
      final content = tester.getRect(find.byType(SectionPanel));

      expect(content.top, greaterThanOrEqualTo(panel.bottom));
      expect(content.bottom, lessThanOrEqualTo(window.height));
      for (final control in controls) {
        expect(control.hitTestable(), findsOneWidget);
      }
      await pressInCard(tester, 'projector', 'Proyectar');
      expect(inCard('projector', find.text('Proyectando')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
