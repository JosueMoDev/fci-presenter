import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/features/projection/widgets/outputs_panel.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';

const _tolerance = 2.0;
const _monitor = Output(
  id: 'monitor',
  name: 'PA278QV',
  width: 2560,
  height: 1440,
);
const _tablet = Output(
  id: 'tablet',
  name: 'Sidecar Display',
  width: 2138,
  height: 1332,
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

  Color? borderOf(WidgetTester tester, String id) {
    final decorations = [
      ...tester
          .widgetList<DecoratedBox>(inCard(id, find.byType(DecoratedBox)))
          .map((box) => box.decoration),
      ...tester
          .widgetList<Container>(
            find.descendant(
              of: outputCard(id),
              matching: find.byType(Container),
              matchRoot: true,
            ),
          )
          .map((box) => box.decoration),
    ].whereType<BoxDecoration>();
    return decorations
        .map((decoration) => decoration.border?.top.color)
        .nonNulls
        .firstOrNull;
  }

  testWidgets('CA-01 two outputs share a row without scrolling', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_monitor, _tablet]);

    expect(tester.takeException(), isNull);
    final first = tester.getRect(outputCard('monitor'));
    final second = tester.getRect(outputCard('tablet'));
    expect(second.top, first.top);
    expect(second.left, greaterThan(first.right));
    expect(second.size, first.size);
    for (final id in ['monitor', 'tablet']) {
      expect(inCard(id, find.text('Proyectar')).hitTestable(), findsOneWidget);
    }
    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(OutputsPanel),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(scrollable.position.maxScrollExtent, 0);
  });

  testWidgets('CA-02 nothing leaves its card in a narrow window', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_monitor, _longName], window: narrowWindow);

    expect(tester.takeException(), isNull);
    for (final id in ['monitor', 'long']) {
      final card = tester.getRect(outputCard(id));
      for (final part in [
        outputStage(id),
        outputStatus(id),
        inCard(id, find.text('Proyectar')),
      ]) {
        final rect = tester.getRect(part);
        expect(card.expandToInclude(rect), card);
      }
    }
    expect(find.byTooltip(_longName.name), findsOneWidget);
  });

  testWidgets('CA-03 the projecting card stands out', (tester) async {
    await pumpOutputCards(tester, [_monitor, _tablet]);
    final palette = tester.element(find.byType(OutputsPanel)).palette;
    expect(statusText('monitor', 'Sin proyectar'), findsOneWidget);

    await pressInCard(tester, 'monitor', 'Proyectar');

    expect(statusText('monitor', 'Proyectando'), findsOneWidget);
    expect(statusText('tablet', 'Sin proyectar'), findsOneWidget);
    expect(borderOf(tester, 'monitor'), palette.accent);
    expect(borderOf(tester, 'tablet'), palette.border);
  });

  testWidgets('CA-04 the drawing shows what its output shows', (tester) async {
    await pumpOutputCards(tester, [_monitor, _tablet]);
    expect(inCard('monitor', find.byType(OutputView)), findsNothing);

    await pressInCard(tester, 'monitor', 'Proyectar');

    final drawing = inCard('monitor', find.byType(OutputView));
    final size = tester.getSize(drawing);
    expect(size.width / size.height, closeTo(2560 / 1440, 0.02));
    expect(inCard('tablet', find.byType(OutputView)), findsNothing);

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(
      tester.widget<OutputView>(drawing).state.liveFragment?.text,
      'Doce, texto 2',
    );
  });

  testWidgets('CA-05 shows the name and the resolution', (tester) async {
    await pumpOutputCards(tester, [_monitor, _tablet]);

    expect(inCard('monitor', find.text('PA278QV')), findsOneWidget);
    expect(inCard('monitor', find.text('2560 × 1440 px')), findsOneWidget);
    expect(inCard('tablet', find.text('Sidecar Display')), findsOneWidget);
    expect(inCard('tablet', find.text('2138 × 1332 px')), findsOneWidget);
  });

  testWidgets('CA-07 the button only changes its own output', (tester) async {
    final gateway = await pumpOutputCards(tester, [_monitor, _tablet]);
    final live = shownState(tester);

    await pressInCard(tester, 'tablet', 'Proyectar');
    await pressInCard(tester, 'monitor', 'Proyectar');
    await pressInCard(tester, 'tablet', 'Dejar de proyectar');

    expect(gateway.calls, ['open tablet', 'open monitor', 'close tablet']);
    expect(statusText('monitor', 'Proyectando'), findsOneWidget);
    expect(shownState(tester), live);
  });

  testWidgets('CA-08 the operator screen warns about its small window', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_operatorMonitor, _monitor]);

    expect(
      inCard('operator', find.text('Proyectar en ventana pequeña')),
      findsOneWidget,
    );
    expect(inCard('monitor', find.text('Proyectar')), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('CA-10 the status can be read in ${brightness.name}', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await pumpOutputCards(tester, [_monitor, _tablet]);
      await pressInCard(tester, 'monitor', 'Proyectar');
      final palette = tester.element(find.byType(OutputsPanel)).palette;

      for (final (id, text) in [
        ('monitor', 'Proyectando'),
        ('tablet', 'Sin proyectar'),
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

  testWidgets('CA-12 the sizes are the approved ones', (tester) async {
    await pumpOutputCards(tester, [_monitor, _tablet]);
    final panel = tester.getRect(
      find.ancestor(
        of: find.byType(OutputsPanel),
        matching: find.byType(PanelCard),
      ),
    );
    final card = tester.getRect(outputCard('monitor'));
    final buttons = inCard('monitor', find.bySubtype<ButtonStyleButton>());
    final toggle = tester.getRect(buttons.first);
    final textSize = tester.getRect(buttons.last);

    expect(card.left - panel.left, closeTo(24, _tolerance));
    expect(
      tester.getRect(outputCard('tablet')).left - card.right,
      closeTo(16, _tolerance),
    );
    expect(
      tester.getSize(outputStage('monitor')).height,
      closeTo(216, _tolerance),
    );
    expect(toggle.height, 38);
    expect(textSize.height, 38);
    expect(toggle.left - card.left, closeTo(18, _tolerance));
    expect(card.right - textSize.right, closeTo(18, _tolerance));
  });
}
