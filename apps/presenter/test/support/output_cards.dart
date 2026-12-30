import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_display_gateway.dart';
import 'operator_panel.dart';

const desktopWindow = Size(1280, 800);
const narrowWindow = Size(800, 700);

Finder outputCard(String id) => find.byKey(ValueKey('output-card-$id'));

Finder outputStage(String id) => find.byKey(ValueKey('output-stage-$id'));

Finder outputStatus(String id) => find.byKey(ValueKey('output-status-$id'));

Finder outputIcon(String id, String device) =>
    inCard(id, find.byKey(ValueKey('output-device-$device')));

Finder outputDim(String id) => find.byKey(ValueKey('output-dim-$id'));

Finder inCard(String id, Finder finder) =>
    find.descendant(of: outputCard(id), matching: finder);

Future<FakeDisplayGateway> pumpOutputCards(
  WidgetTester tester,
  List<Output> outputs, {
  Size window = desktopWindow,
}) async {
  final gateway = FakeDisplayGateway();
  await pumpPanel(tester, gateway: gateway);
  await tapOn(tester, lineTile(1));
  tester.view.physicalSize = window;
  await tester.pumpAndSettle();
  gateway.connect(outputs);
  await tester.pumpAndSettle();
  return gateway;
}

Future<void> pressInCard(WidgetTester tester, String id, String label) async {
  final button = inCard(id, find.text(label));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}
