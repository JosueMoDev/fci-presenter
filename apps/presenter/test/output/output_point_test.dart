import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/output/output_view.dart';

import '../support/projection_samples.dart';
import '../support/real_fonts.dart';

void main() {
  setUpAll(loadRealFonts);

  Future<List<RenderBox>> show(
    WidgetTester tester,
    SermonPoint point,
    Size screen,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = screen;
    addTearDown(tester.view.reset);
    final fragment = Sermon(points: [point]).pointsContent().fragments.single;
    await tester.pumpWidget(OutputView(state: liveState(fragment)));
    expect(tester.takeException(), isNull);
    return tester.renderObjectList<RenderBox>(find.byType(RichText)).toList();
  }

  double sizeOf(WidgetTester tester, int index) {
    final text = tester.widgetList<RichText>(find.byType(RichText)).toList();
    return text[index].text.style?.fontSize ?? 0;
  }

  Finder text(String shown) => find.text(shown, findRichText: true);

  testWidgets('053 RF-6 the number beside the point and its subpoint under', (
    tester,
  ) async {
    await show(
      tester,
      const SermonPoint(
        id: 'a',
        text: 'Creer',
        subpoints: [StyledText('Hebreos 11')],
      ),
      const Size(1920, 1080),
    );
    expect(
      tester.getTopRight(text('1')).dx,
      lessThan(tester.getTopLeft(text('Creer')).dx),
    );
    expect(
      tester.getBottomLeft(text('Creer')).dy,
      lessThan(tester.getTopLeft(text('Hebreos 11')).dy),
    );
    expect(sizeOf(tester, 1), closeTo(1920 * 0.06, 0.5));
    expect(sizeOf(tester, 2), closeTo(sizeOf(tester, 1) * 0.72, 0.5));
  });

  testWidgets('053 RF-6 one by one is bigger, and all fit in every way', (
    tester,
  ) async {
    const screen = Size(1920, 1080);
    final sermon = Sermon(
      topic: 'La fe',
      points: [
        for (var index = 0; index < 9; index++)
          SermonPoint(
            id: '$index',
            text: 'La fe que persevera en la prueba',
            marks: const [
              TextMark(format: TextFormat.highlight, start: 0, end: 5),
              TextMark(format: TextFormat.bold, start: 0, end: 5),
              TextMark(format: TextFormat.italic, start: 0, end: 5),
            ],
            subpoints: const [StyledText('Produce paciencia')],
          ),
      ],
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = screen;
    addTearDown(tester.view.reset);
    final sizes = <double>[];
    for (final mode in PointsMode.values) {
      final fragments = sermon
          .copyWith(pointsMode: mode)
          .pointsContent()
          .fragments;
      await tester.pumpWidget(OutputView(state: liveState(fragments.last)));
      expect(tester.takeException(), isNull);
      expect(text('La fe'), findsOneWidget);
      sizes.add(sizeOf(tester, 1));
      for (final box in tester.renderObjectList<RenderBox>(
        find.byType(RichText),
      )) {
        final bottom = box.localToGlobal(Offset.zero).dy + box.size.height;
        expect(bottom, lessThanOrEqualTo(screen.height));
      }
    }
    expect(sizes.first, closeTo(1920 * 0.086, 0.5));
    expect(sizes[1], lessThan(1920 * 0.06));
    expect(sizes[2], sizes[1]);
  });

  for (final screen in const [
    Size(1024, 768),
    Size(1280, 720),
    Size(1920, 1080),
    Size(2560, 1080),
    Size(3840, 2160),
  ]) {
    testWidgets('046 CA-06 a long point fits whole in $screen', (tester) async {
      final boxes = await show(
        tester,
        SermonPoint(
          id: 'a',
          text: 'La fe que persevera en medio de la prueba ' * 5,
          subpoints: [
            StyledText('Porque la prueba de la fe produce paciencia ' * 4),
          ],
        ),
        screen,
      );
      final area = (Offset.zero & screen).inflate(0.5);
      for (final box in boxes) {
        final place = box.localToGlobal(Offset.zero) & box.size;
        expect(area.contains(place.topLeft), isTrue);
        expect(area.contains(place.bottomRight), isTrue);
      }
    });
  }
}
