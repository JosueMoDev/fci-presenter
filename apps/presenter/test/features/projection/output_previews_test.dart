import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/projection/widgets/output_previews.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/projection_samples.dart';
import '../../support/rendered_text.dart';

const _outputs = [
  Output(id: '1', name: 'Proyector', width: 1024, height: 768),
  Output(id: '2', name: 'Monitor del coro', width: 1920, height: 1080),
  Output(id: '3', name: 'Pantalla ancha', width: 2560, height: 1080),
];

Future<void> _pumpPreviews(
  WidgetTester tester, {
  required ProjectionState state,
  required List<Output> outputs,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1280, 800);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: 240,
            child: OutputPreviews(state: state, outputs: outputs),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('CA-22 shows one named preview per output', (tester) async {
    await _pumpPreviews(tester, state: liveState(verse), outputs: _outputs);

    expect(find.byType(OutputView), findsNWidgets(_outputs.length));
    for (final output in _outputs) {
      expect(find.text(output.name), findsOneWidget);
    }
  });

  testWidgets('CA-22 each preview keeps the proportion of its output', (
    tester,
  ) async {
    await _pumpPreviews(tester, state: liveState(verse), outputs: _outputs);

    for (final (index, output) in _outputs.indexed) {
      final size = tester.getRect(find.byType(OutputView).at(index)).size;

      expect(size.aspectRatio, closeTo(output.width / output.height, 0.02));
    }
  });

  for (final mode in ProjectionMode.values) {
    testWidgets('CA-22 all previews show the same fragment in $mode', (
      tester,
    ) async {
      final state = liveState(verse, mode: mode);
      await _pumpPreviews(tester, state: state, outputs: _outputs);

      final views = tester.widgetList<OutputView>(find.byType(OutputView));

      expect(views.map((view) => view.state), everyElement(state));
    });
  }

  testWidgets('CA-22 the preview has the same composition as the output', (
    tester,
  ) async {
    final output = _outputs[1];
    await _pumpPreviews(tester, state: liveState(verse), outputs: [output]);
    final previewHeight = tester.getRect(find.byType(OutputView)).height;
    final previewRatio =
        RenderedText(tester, verse.text).fontSize / previewHeight;

    tester.view.physicalSize = Size(
      output.width.toDouble(),
      output.height.toDouble(),
    );
    await tester.pumpWidget(OutputView(state: liveState(verse)));
    final outputRatio =
        RenderedText(tester, verse.text).fontSize / output.height;

    expect(previewRatio, closeTo(outputRatio, outputRatio * 0.03));
  });

  testWidgets('CA-23 without outputs shows a single 16:9 preview', (
    tester,
  ) async {
    await _pumpPreviews(tester, state: liveState(verse), outputs: const []);

    final size = tester.getRect(find.byType(OutputView)).size;

    expect(find.byType(OutputView), findsOneWidget);
    expect(size.aspectRatio, closeTo(16 / 9, 0.02));
  });
}
