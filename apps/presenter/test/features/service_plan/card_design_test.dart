import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/sample_card.dart';

import '../../support/marks.dart';
import '../../support/service_app.dart';

void main() {
  Future<ServiceApp> openDesigns(
    WidgetTester tester, {
    Size window = const Size(1440, 1000),
    bool isLive = false,
  }) async {
    final app = ServiceApp(
      plan: const ServicePlan(
        sermon: Sermon(topic: 'La fe', preacher: 'Ana'),
      ),
    );
    await app.open(tester, window: window);
    await openStep(tester, ServiceStep.sermon);
    if (isLive) await tapAndSettle(tester, keyed('project-sermon'));
    await tapAndSettle(tester, keyed('change-design'));
    return app;
  }

  List<String> selected(WidgetTester tester) => [
    for (final card in tester.widgetList<SampleCard>(find.byType(SampleCard)))
      if (card.isSelected) card.label,
  ];

  testWidgets('053 RF-8 the six designs show the real card', (tester) async {
    await openDesigns(tester);
    for (final name in [
      'Clásica',
      'Lateral',
      'Esquina',
      'Derecha',
      'Dos líneas',
      'Arriba',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(
      inside(find.byType(Dialog), find.text('La fe', findRichText: true)),
      findsNWidgets(6),
    );
    expect(selected(tester), ['Clásica']);
  });

  testWidgets('053 RF-8 the live card changes only on confirming', (
    tester,
  ) async {
    final app = await openDesigns(tester, isLive: true);
    final live = app.live;
    await tapAndSettle(tester, keyed('design-side'));
    expect(selected(tester), ['Lateral']);
    expect(app.live, live);
    await tapAndSettle(tester, find.text('Cancelar'));
    expect(app.live, live);
    expect(app.service.plan.sermon.design, CardDesign.classic);

    await write(tester, 'sermon-topic', 'Otro tema');
    await tapAndSettle(tester, keyed('change-design'));
    await tapAndSettle(tester, keyed('design-top'));
    await tapAndSettle(tester, keyed('use-design'));
    expect(app.live.liveFragment?.design, CardDesign.top);
    expect(app.liveText, 'La fe');
    expect(app.service.plan.sermon.design, CardDesign.top);
  });

  testWidgets('053 RF-8 a design is chosen with the keyboard', (tester) async {
    final app = await openDesigns(tester);
    await tapKey(tester, LogicalKeyboardKey.tab);
    await tapKey(tester, enter);
    expect(selected(tester), ['Lateral']);
    await tapKey(tester, LogicalKeyboardKey.escape);
    expect(find.byType(SampleCard), findsNothing);
    expect(app.service.plan.sermon.design, CardDesign.classic);
  });

  testWidgets('053 RF-8 the window shrinks with the app', (tester) async {
    await openDesigns(tester, window: const Size(800, 700));
    expect(tester.takeException(), isNull);
    await tapAndSettle(tester, keyed('design-top'));
    expect(selected(tester), ['Arriba']);
  });
}
