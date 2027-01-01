import 'dart:math';

import 'package:core/core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/output/output_view.dart';

import '../support/rendered_text.dart';

const _text =
    'Porque de tal manera amó Dios al mundo, que ha dado á su Hijo unigénito, '
    'para que todo aquel que en él cree, no se pierda, mas tenga vida eterna.';
const _citation = 'Juan 3:16 · RVR1909';

void main() {
  Future<void> show(
    WidgetTester tester,
    ProjectionTheme theme, {
    String text = _text,
    Size screen = const Size(1280, 720),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = screen;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OutputView(
        state: ProjectionState(
          liveFragment: Fragment(id: 'v', text: text, citation: _citation),
        ),
        theme: theme,
      ),
    );
  }

  for (final family in TextFamily.values) {
    for (final thickness in TextThickness.values) {
      for (final scale in TextScale.values) {
        testWidgets('CA-09 all fits with $family, $thickness and $scale', (
          tester,
        ) async {
          for (final screen in const [Size(1280, 720), Size(1024, 768)]) {
            for (final placement in TextPlacement.values) {
              for (final text in [
                'Amén',
                _text,
                List.filled(5, _text).join(),
              ]) {
                await show(
                  tester,
                  ProjectionTheme(
                    family: family,
                    thickness: thickness,
                    scale: scale,
                    placement: placement,
                    hasShadow: true,
                  ),
                  text: text,
                  screen: screen,
                );

                final shown = RenderedText(tester, text);
                final citation = RenderedText(tester, _citation);
                expect(
                  citation.rect.top - shown.rect.bottom,
                  closeTo(screen.height * 0.03, 0.5),
                );
                expect(shown.isComplete, isTrue);
                expect(citation.isComplete, isTrue);
                final safeArea = Rect.fromLTRB(
                  screen.width * 0.05,
                  screen.height * 0.05,
                  screen.width * 0.95,
                  screen.height * 0.95,
                ).inflate(0.5);
                for (final rect in [shown.rect, citation.rect]) {
                  expect(safeArea.expandToInclude(rect), safeArea);
                }
              }
            }
          }
        });
      }
    }
  }

  testWidgets('CA-08 the scale changes the largest size of a short line', (
    tester,
  ) async {
    final sizes = <double>[];
    for (final scale in TextScale.values) {
      await show(tester, ProjectionTheme(scale: scale), text: 'Amén');
      sizes.add(RenderedText(tester, 'Amén').fontSize);
    }

    expect(sizes[1], closeTo(sizes[0] * 0.8, 0.5));
    expect(sizes[2], closeTo(sizes[0] * 0.6, 0.5));
  });

  testWidgets(
    'CA-13 justified puts a short text and its citation at the margin',
    (tester) async {
      await show(
        tester,
        const ProjectionTheme(placement: TextPlacement.justified),
        text: 'Amén',
      );

      expect(RenderedText(tester, 'Amén').rect.left, 64);
      expect(RenderedText(tester, _citation).rect.left, 64);
    },
  );

  testWidgets('CA-13 justified lines fill the width', (tester) async {
    await show(
      tester,
      const ProjectionTheme(placement: TextPlacement.justified),
    );

    final paragraph = tester.renderObject<RenderParagraph>(
      find.text(_text, findRichText: true),
    );
    final boxes = [
      for (final word in RegExp(r'\S+').allMatches(_text))
        ...paragraph.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        ),
    ];
    final ends = <double, double>{};
    for (final box in boxes) {
      ends[box.top] = max(ends[box.top] ?? 0, box.right);
    }
    final lines = ends.keys.toList()..sort();
    expect(lines.length, greaterThan(2));
    for (final line in lines.take(lines.length - 1)) {
      expect(ends[line], closeTo(1280 * 0.9, 1));
    }
  });
}
