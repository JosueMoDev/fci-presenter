import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/projection/widgets/live_panel.dart';

import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';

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
  connection: OutputConnection.cable,
);
const _projector = Output(
  id: 'projector',
  name: 'Proyector',
  width: 1920,
  height: 1080,
);

Finder _inPanel(Type type) =>
    find.descendant(of: find.byType(LivePanel), matching: find.byType(type));

ScrollPosition _scrollOf(WidgetTester tester) =>
    tester.state<ScrollableState>(_inPanel(Scrollable)).position;

void main() {
  setUpAll(loadRealFonts);

  for (final window in const [
    Size(1000 + 32, 700),
    Size(1180, 700),
    Size(1280, 772),
    Size(1440, 810),
    Size(1512, 890),
    Size(1920, 990),
    Size(2560, 1350),
  ]) {
    for (final outputs in const [
      [_television],
      [_television, _monitor],
    ]) {
      testWidgets('027 CA-25 ${outputs.length} cards fit whole in $window', (
        tester,
      ) async {
        await pumpOutputCards(tester, outputs, window: window);

        expect(_scrollOf(tester).maxScrollExtent, 0);
        final panel = tester.getRect(find.byType(LivePanel));
        for (final Output(:id) in outputs) {
          final card = tester.getRect(outputCard(id));
          final button = inCard(id, find.byType(FilledButton));
          expect(panel.expandToInclude(card), panel);
          expect(card.expandToInclude(tester.getRect(button)), card);
          expect(button.hitTestable(), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('027 CA-25 one wide card has its preview at the left', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_television]);
    final stage = tester.getRect(outputStage('tv'));
    final button = tester.getRect(inCard('tv', find.byType(FilledButton)));

    expect(stage.right, lessThan(button.left));
    expect(stage.size.aspectRatio, closeTo(16 / 9, 0.02));
  });

  testWidgets('027 CA-26 the scrollbar is always there and covers nothing', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_television, _monitor, _projector]);

    expect(_scrollOf(tester).maxScrollExtent, greaterThan(0));
    final bar = tester.widget<Scrollbar>(_inPanel(Scrollbar));
    expect(bar.thumbVisibility, isTrue);
    final panel = tester.getRect(_inPanel(Scrollbar));
    final card = tester.getRect(outputCard('monitor'));
    expect(panel.right - card.right, greaterThanOrEqualTo(12));
  });
}
