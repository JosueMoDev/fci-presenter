import 'package:core/core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/features/projection/widgets/live_panel.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';

const _tolerance = 2.0;
const _television = Output(
  id: 'tv',
  name: 'Samsung 6 Series (55)',
  width: 1920,
  height: 1080,
  connection: OutputConnection.airPlay,
);
const _monitor = Output(
  id: 'monitor',
  name: 'PA278QV',
  width: 2560,
  height: 1440,
);
const _operatorMonitor = Output(
  id: 'operator',
  name: 'Monitor del operador',
  width: 1920,
  height: 1080,
  hasOperator: true,
);
const _longName = Output(
  id: 'long',
  name: 'Proyector principal del auditorio grande de la planta baja',
  width: 1920,
  height: 1080,
);

double _contrast(Color one, Color other) {
  final lights = [one.computeLuminance(), other.computeLuminance()]..sort();
  return (lights.last + 0.05) / (lights.first + 0.05);
}

void main() {
  setUpAll(loadRealFonts);

  Finder statusText(String id, String text) =>
      find.descendant(of: outputStatus(id), matching: find.text(text));

  Color? borderOf(WidgetTester tester, String id) => tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: outputCard(id),
          matching: find.byType(DecoratedBox),
          matchRoot: true,
        ),
      )
      .map((box) => box.decoration)
      .whereType<BoxDecoration>()
      .map((decoration) => decoration.border?.top.color)
      .nonNulls
      .firstOrNull;

  testWidgets('027 CA-03 the preview fills the width of its card', (
    tester,
  ) async {
    await pumpOutputCards(tester, [
      _television,
      _monitor,
    ], window: const Size(1280, 1000));

    for (final id in ['tv', 'monitor']) {
      final card = tester.getRect(outputCard(id));
      final stage = tester.getRect(outputStage(id));
      expect(stage.width, closeTo(card.width, _tolerance * 2));
      expect(stage.top, closeTo(card.top, _tolerance));
      expect(stage.size.aspectRatio, closeTo(16 / 9, 0.02));
    }
  });

  testWidgets('027 CA-05 the card tells if its output is on', (tester) async {
    await pumpOutputCards(tester, [_television, _monitor]);
    final palette = tester.element(find.byType(LivePanel)).palette;
    expect(statusText('tv', 'Sin proyectar'), findsOneWidget);
    expect(outputDim('tv'), findsOneWidget);

    await pressInCard(tester, 'tv', 'Proyectar');

    expect(statusText('tv', 'Proyectando'), findsOneWidget);
    expect(borderOf(tester, 'tv'), palette.accent);
    expect(outputDim('tv'), findsNothing);
    expect(statusText('monitor', 'Sin proyectar'), findsOneWidget);
    expect(borderOf(tester, 'monitor'), palette.border);
    expect(outputDim('monitor'), findsOneWidget);
    expect(inCard('monitor', find.byType(OutputView)), findsOneWidget);
  });

  for (final window in [
    desktopWindow,
    const Size(1440, 900),
    const Size(1920, 1080),
    const Size(2560, 1440),
    narrowWindow,
  ]) {
    testWidgets('027 CA-06 names are read whole in $window', (tester) async {
      await pumpOutputCards(tester, [
        _television,
        _monitor,
        _longName,
        _operatorMonitor,
      ], window: window);

      for (final output in [_television, _longName]) {
        final name = inCard(output.id, find.text(output.name));
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: name, matching: find.byType(RichText)),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(
          tester.getRect(outputStatus(output.id)).top,
          greaterThanOrEqualTo(tester.getRect(name).bottom),
        );
        final card = tester.getRect(outputCard(output.id));
        expect(card.expandToInclude(tester.getRect(name)), card);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('027 CA-13 the button only changes its own output', (
    tester,
  ) async {
    final gateway = await pumpOutputCards(tester, [_television, _monitor]);
    final live = shownState(tester);

    await pressInCard(tester, 'monitor', 'Proyectar');
    await pressInCard(tester, 'tv', 'Proyectar');
    await pressInCard(tester, 'monitor', 'Dejar de proyectar');

    expect(gateway.calls, ['open monitor', 'open tv', 'close monitor']);
    expect(statusText('tv', 'Proyectando'), findsOneWidget);
    expect(shownState(tester), live);
  });

  testWidgets('027 CA-20 the buttons are tall and follow the cards', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_television, _monitor, _longName]);
    const ids = ['tv', 'monitor', 'long'];
    for (final id in ids) {
      final buttons = inCard(id, find.bySubtype<ButtonStyleButton>());
      expect(buttons, findsNWidgets(2));
      for (var index = 0; index < 2; index++) {
        expect(tester.getSize(buttons.at(index)).height, 44);
      }
    }

    String? focusedCard() => [
      for (final id in ids)
        if (inCard(
          id,
          find.byWidget(
            FocusManager.instance.primaryFocus?.context?.widget ??
                const SizedBox.shrink(),
          ),
        ).evaluate().isNotEmpty)
          id,
    ].firstOrNull;

    final visited = <String?>[];
    for (var step = 0; step < 60; step++) {
      await press(tester, LogicalKeyboardKey.tab);
      visited.add(focusedCard());
    }
    final start = visited.indexOf('tv');

    expect(start, isNonNegative);
    expect(visited.skip(start).take(6), [
      for (final id in ids) ...[id, id],
    ]);
  });

  testWidgets('027 CA-21 the operator screen warns about its small window', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_operatorMonitor, _monitor]);

    expect(
      inCard('operator', find.text('Ventana pequeña')).hitTestable(),
      findsOneWidget,
    );
    expect(
      inCard('operator', find.byTooltip('Proyectar en ventana pequeña')),
      findsOneWidget,
    );
    expect(inCard('monitor', find.text('Proyectar')), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('027 CA-23 the status can be read in ${brightness.name}', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await pumpOutputCards(tester, [_television, _monitor]);
      await pressInCard(tester, 'tv', 'Proyectar');
      final palette = tester.element(find.byType(LivePanel)).palette;

      for (final (id, text) in [
        ('tv', 'Proyectando'),
        ('monitor', 'Sin proyectar'),
      ]) {
        final color = tester.widget<Text>(statusText(id, text)).style?.color;
        expect(
          _contrast(color ?? palette.raised, palette.raised),
          greaterThan(4.5),
          reason: text,
        );
      }
    });
  }
}
