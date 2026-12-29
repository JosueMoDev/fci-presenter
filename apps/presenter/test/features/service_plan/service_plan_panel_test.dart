import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

import '../../support/operator_panel.dart';

List<String> _planTitles(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PresenterApp)))
        .read(servicePlanProvider)
        .map((content) => content.title)
        .toList();

void main() {
  testWidgets('adds, opens, reorders and removes items', (tester) async {
    await pumpPanel(tester);
    await tapOn(tester, find.byTooltip('Agregar a la reunión').first);
    await tapOn(tester, find.byTooltip('Agregar a la reunión').last);
    expect(_planTitles(tester), ['Doce', 'Tres']);

    await tapOn(tester, find.byKey(const ValueKey('plan-1')));
    expect(lineTile(4), findsNothing);
    expect(liveText(tester), isNull);

    await tester.timedDrag(
      find.byIcon(Icons.drag_indicator).last,
      const Offset(0, -70),
      const Duration(milliseconds: 500),
    );
    await tester.pumpAndSettle();
    expect(_planTitles(tester), ['Tres', 'Doce']);

    await tapOn(tester, find.byTooltip('Quitar de la reunión').first);
    expect(_planTitles(tester), ['Doce']);
  });
}
