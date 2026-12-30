import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';
import '../../support/text_sizes.dart' show cardDrawing, textSizeIn;

const _outputs = [
  Output(id: '1', name: 'Proyector', width: 1024, height: 768),
  Output(id: '2', name: 'Monitor del coro', width: 1920, height: 1080),
  Output(id: '3', name: 'Pantalla ancha', width: 2560, height: 1080),
];

void main() {
  setUpAll(loadRealFonts);

  testWidgets('027 CA-04 any proportion is whole between black bars', (
    tester,
  ) async {
    await pumpOutputCards(tester, _outputs);

    for (final output in _outputs) {
      final stage = tester.getRect(outputStage(output.id));
      final view = tester.getRect(cardDrawing(output.id));

      expect(view.size.aspectRatio, closeTo(output.width / output.height, .02));
      expect(stage.expandToInclude(view), stage);
      expect(view.center.dx, closeTo(stage.center.dx, 0.5));
      expect(view.center.dy, closeTo(stage.center.dy, 0.5));
      expect([
        view.width / stage.width,
        view.height / stage.height,
      ], contains(closeTo(1, 0.01)));
      final behind = tester.widget<ColoredBox>(
        find
            .descendant(
              of: outputStage(output.id),
              matching: find.byType(ColoredBox),
              matchRoot: true,
            )
            .first,
      );
      expect(behind.color, const Color(0xFF000000));
    }
  });

  testWidgets('027 CA-12 all previews show the same', (tester) async {
    await pumpOutputCards(tester, _outputs);
    await pressInCard(tester, '1', 'Proyectar');

    void expectSame(String text, ProjectionMode mode) {
      for (final output in _outputs) {
        final state = tester.widget<OutputView>(cardDrawing(output.id)).state;
        expect(state.liveFragment?.text, text);
        expect(state.mode, mode);
      }
    }

    expectSame('Doce, texto 1', ProjectionMode.normal);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expectSame('Doce, texto 2', ProjectionMode.normal);
    await pressHideText(tester);
    expectSame('Doce, texto 2', ProjectionMode.textHidden);
  });

  testWidgets('027 CA-12 a preview is composed like its output', (
    tester,
  ) async {
    await pumpOutputCards(tester, _outputs);
    final view = cardDrawing('2');
    final state = shownState(tester);
    final previewRatio = textSizeIn(tester, view) / tester.getSize(view).height;

    tester.view.physicalSize = const Size(1920, 1080);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: OutputView(state: state),
      ),
    );
    final outputRatio = textSizeIn(tester, find.byType(OutputView)) / 1080;

    expect(previewRatio, closeTo(outputRatio, outputRatio * 0.03));
  });
}
