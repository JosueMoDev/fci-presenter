import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/fake_display_gateway.dart';
import '../../support/operator_panel.dart';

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

Future<FakeDisplayGateway> _pumpWithOutputs(WidgetTester tester) async {
  final gateway = FakeDisplayGateway();
  await pumpPanel(tester, gateway: gateway);
  await tapOn(tester, find.byKey(const ValueKey('section-outputs')));
  gateway.connect([_operatorMonitor, _projector]);
  await tester.pumpAndSettle();
  return gateway;
}

void main() {
  testWidgets('lists the detected outputs and previews the projector', (
    tester,
  ) async {
    await _pumpWithOutputs(tester);

    expect(find.text('Monitor del operador'), findsOneWidget);
    expect(find.text('Proyector'), findsNWidgets(2));
    expect(find.byType(OutputView), findsOneWidget);
    expect(find.text('Abrir en ventana pequeña'), findsOneWidget);
    expect(find.text('Abrir salida'), findsOneWidget);
  });

  testWidgets('asks for an external screen when there is none', (tester) async {
    final gateway = await _pumpWithOutputs(tester);
    gateway.connect([]);
    await tester.pumpAndSettle();

    expect(find.textContaining('Conecta un proyector'), findsOneWidget);
    expect(find.byType(OutputView), findsOneWidget);
  });

  testWidgets('opens and closes the chosen output', (tester) async {
    final gateway = await _pumpWithOutputs(tester);

    await tapOn(tester, find.text('Abrir salida'));
    await tester.pump();
    expect(gateway.calls, ['open projector']);

    await tapOn(tester, find.text('Cerrar salida'));
    await tester.pump();
    expect(gateway.calls, ['open projector', 'close projector']);
    expect(find.text('Abrir salida'), findsOneWidget);
  });

  testWidgets('tells the operator when an output cannot be opened', (
    tester,
  ) async {
    final gateway = await _pumpWithOutputs(tester);
    gateway.succeeds = false;

    await tapOn(tester, find.text('Abrir salida'));
    await tester.pump();

    expect(find.textContaining('No se pudo'), findsOneWidget);
    expect(find.text('Abrir salida'), findsOneWidget);
  });

  testWidgets('disconnecting an output keeps what is live', (tester) async {
    final gateway = await _pumpWithOutputs(tester);
    await tapOn(tester, find.text('Abrir salida'));
    await openSection(tester, 'songs');
    await tapOn(tester, lineTile(2));
    final before = shownState(tester);

    gateway.connect([_operatorMonitor]);
    await tester.pumpAndSettle();
    expect(find.text('Proyector'), findsNothing);
    expect(shownState(tester), before);

    gateway.connect([_operatorMonitor, _projector]);
    await openSection(tester, 'outputs');
    expect(find.text('Cerrar salida'), findsOneWidget);
  });

  testWidgets('the keyboard still works after opening an output', (
    tester,
  ) async {
    await _pumpWithOutputs(tester);
    await openSection(tester, 'songs');
    await tapOn(tester, lineTile(2));
    await openSection(tester, 'outputs');

    await tapOn(tester, find.text('Abrir salida'));
    await press(tester, LogicalKeyboardKey.arrowDown);

    expect(liveText(tester), 'Doce, texto 3');
  });
}
