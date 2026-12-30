import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/output/output_view.dart';

import '../support/fake_bible.dart';
import '../support/projection_samples.dart';
import '../support/rendered_text.dart';

const _reference = 'Juan 3:16 · RVR1960';
const _long =
    'Porque de tal manera amó Dios al mundo, que ha dado á su Hijo unigénito, '
    'para que todo aquel que en él cree, no se pierda, mas tenga vida eterna. '
    'Porque no envió Dios á su Hijo al mundo para que condene al mundo, mas '
    'para que el mundo sea salvo por él. El que en él cree, no es condenado.';

void main() {
  Future<(RenderedText, RenderedText)> show(
    WidgetTester tester, {
    required String text,
    required Size screen,
    OutputTextSize size = OutputTextSize.normal,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = screen;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OutputView(
        state: liveState(verse.copyWith(text: text)),
        textSize: size,
      ),
    );
    return (RenderedText(tester, text), RenderedText(tester, _reference));
  }

  for (final (name, text) in [('short', 'Amén'), ('long', _long)]) {
    testWidgets('023 CA-07 CA-08 a $name text takes its percentage', (
      tester,
    ) async {
      for (final (width, height) in outputSizes) {
        final screen = Size(width.toDouble(), height.toDouble());
        final (fullText, fullReference) = await show(
          tester,
          text: text,
          screen: screen,
        );
        final fullSize = fullText.fontSize;
        final fullReferenceSize = fullReference.fontSize;

        for (final size in OutputTextSize.values) {
          final (shown, reference) = await show(
            tester,
            text: text,
            screen: screen,
            size: size,
          );

          final share = size.percent / 100;
          final growth = shown.fontSize / fullSize;
          expect(
            reference.fontSize / fullReferenceSize,
            closeTo(growth, 0.001),
          );
          if (share <= 1 || name == 'short') {
            expect(growth, closeTo(share, 0.001));
          } else {
            expect(growth, inInclusiveRange(0.999, share + 0.001));
          }
          expect(shown.isComplete, isTrue);
          expect(reference.isComplete, isTrue);
          final area = Rect.fromLTRB(
            screen.width * 0.05,
            screen.height * 0.05,
            screen.width * 0.95,
            screen.height * 0.95,
          ).inflate(0.5);
          for (final rect in [shown.rect, reference.rect]) {
            expect(area.expandToInclude(rect), area);
          }
        }
      }
    });
  }

  testWidgets('023 CA-05 each output window reads only its own size', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: FakeBible(
        settings: const AppSettings(
          outputTextSizes: {'monitor': OutputTextSize.eighty},
        ),
      ).overrides,
    );
    addTearDown(container.dispose);
    await container.read(settingsProvider.notifier).ready;

    for (final (id, size) in [
      ('monitor', OutputTextSize.eighty),
      ('tablet', OutputTextSize.normal),
    ]) {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: LiveOutput(outputId: id),
        ),
      );

      expect(tester.widget<OutputView>(find.byType(OutputView)).textSize, size);
    }
  });
}
