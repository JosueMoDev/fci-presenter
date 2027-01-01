import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/output/output_view.dart';

import '../support/projection_samples.dart';
import '../support/rendered_text.dart';

const _long =
    'La fe que permanece firme cuando todo lo demás a nuestro alrededor '
    'parece moverse y cambiar sin que lo entendamos';

ProjectionState _cardOf(
  String topic,
  String preacher, [
  CardDesign design = CardDesign.classic,
]) {
  final card = Sermon(
    topic: topic,
    preacher: preacher,
    design: design,
  ).toProjectable();
  return ProjectionState(
    liveContent: card,
    liveFragment: card.fragments.firstOrNull,
  );
}

void main() {
  Future<void> show(
    WidgetTester tester,
    ProjectionState state,
    Size screen, {
    OutputTextSize textSize = OutputTextSize.normal,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = screen;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: OutputView(state: state, textSize: textSize),
      ),
    );
  }

  for (final (width, height) in outputSizes) {
    testWidgets('CA-14 the card is at the bottom in $width x $height', (
      tester,
    ) async {
      final screen = Size(width.toDouble(), height.toDouble());
      await show(tester, _cardOf('La fe', 'Ana Ruiz'), screen);
      await tester.pumpAndSettle();

      final topic = RenderedText(tester, 'La fe');
      final preacher = RenderedText(tester, 'Ana Ruiz');
      expect(topic.rect.top, greaterThan(screen.height / 2));
      expect(preacher.rect.top, greaterThan(topic.rect.bottom));
      expect(preacher.rect.bottom, lessThan(screen.height));
      expect(topic.fontSize, greaterThan(preacher.fontSize));
      expect(topic.rect.center.dx, moreOrLessEquals(width / 2, epsilon: 1));
    });

    testWidgets('CA-14 a long topic is complete in $width x $height', (
      tester,
    ) async {
      final screen = Size(width.toDouble(), height.toDouble());
      for (final textSize in [
        OutputTextSize.normal,
        OutputTextSize.values.last,
      ]) {
        await show(tester, _cardOf(_long, 'Ana'), screen, textSize: textSize);
        await tester.pumpAndSettle();

        final topic = RenderedText(tester, _long);
        expect(topic.isComplete, isTrue);
        expect(topic.rect.top, greaterThanOrEqualTo(0));
        expect(topic.rect.left, greaterThanOrEqualTo(0));
        expect(topic.rect.right, lessThanOrEqualTo(screen.width));
        expect(
          RenderedText(tester, 'Ana').rect.bottom,
          lessThanOrEqualTo(screen.height),
        );
      }
    });
  }

  testWidgets('CA-14 the text rises and rests in 0.6 seconds', (tester) async {
    await show(tester, _cardOf('La fe', 'Ana'), const Size(1920, 1080));
    double top() => RenderedText(tester, 'La fe').rect.top;
    final start = top();

    await tester.pump(const Duration(milliseconds: 300));
    final halfway = top();
    await tester.pump(const Duration(milliseconds: 310));
    final end = top();
    await tester.pumpAndSettle();

    expect(halfway, lessThan(start));
    expect(end, lessThan(halfway));
    expect(top(), end);
  });

  testWidgets('CA-14 with only the topic there is no empty line', (
    tester,
  ) async {
    await show(tester, _cardOf('La fe', ''), const Size(1920, 1080));
    await tester.pumpAndSettle();

    expect(find.byType(RichText), findsOneWidget);
  });

  for (final design in CardDesign.values) {
    testWidgets('053 RF-9 ${design.name} is complete and in its place', (
      tester,
    ) async {
      const topicText = 'Cómo vivir con esperanza en medio de la dificultad';
      for (final screen in const [
        Size(1920, 1080),
        Size(1024, 768),
        Size(2560, 1080),
      ]) {
        final sizes = <double>{};
        for (final text in ['La fe', topicText, _long]) {
          await show(tester, _cardOf(text, 'Hermana Yami', design), screen);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final topic = RenderedText(tester, text);
          final name = RenderedText(tester, 'Hermana Yami');
          sizes.add(name.fontSize.roundToDouble());
          expect(topic.isComplete, isTrue);
          expect(topic.rect.bottom, lessThanOrEqualTo(name.rect.top));
          expect((Offset.zero & screen).contains(topic.rect.topLeft), isTrue);
          expect(
            (Offset.zero & screen).contains(name.rect.bottomRight),
            isTrue,
          );
          if (text != 'La fe') continue;
          final half = screen.center(Offset.zero);
          expect(topic.rect.center.dy < half.dy, design == CardDesign.top);
          switch (design) {
            case CardDesign.side || CardDesign.corner:
              expect(name.rect.left, lessThan(screen.width * 0.12));
            case CardDesign.right:
              expect(name.rect.right, greaterThan(screen.width * 0.88));
            case CardDesign.classic || CardDesign.twoLines || CardDesign.top:
              expect(name.rect.center.dx, closeTo(half.dx, 1));
          }
        }
        expect(sizes, hasLength(1));
      }
    });
  }
}
