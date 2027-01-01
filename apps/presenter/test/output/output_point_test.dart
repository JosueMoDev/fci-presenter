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

  testWidgets('046 CA-11 the number, the point and its detail', (tester) async {
    await show(
      tester,
      const SermonPoint(id: 'a', text: 'Creer', detail: 'Hebreos 11'),
      const Size(1920, 1080),
    );
    Finder text(String shown) => find.text(shown, findRichText: true);
    expect(
      tester.getBottomLeft(text('Punto 1')).dy,
      lessThan(tester.getTopLeft(text('Creer')).dy),
    );
    expect(
      tester.getBottomLeft(text('Creer')).dy,
      lessThan(tester.getTopLeft(text('Hebreos 11')).dy),
    );
    expect(sizeOf(tester, 0), lessThan(sizeOf(tester, 1)));
    expect(sizeOf(tester, 2), lessThan(sizeOf(tester, 1)));
  });

  testWidgets('046 CA-11 without detail nothing is left under it', (
    tester,
  ) async {
    const screen = Size(1920, 1080);
    final boxes = await show(
      tester,
      const SermonPoint(id: 'a', text: 'Creer', detail: '  '),
      screen,
    );
    expect(boxes, hasLength(2));
    final top = boxes.first.localToGlobal(Offset.zero).dy;
    final bottom =
        boxes.last.localToGlobal(Offset.zero).dy + boxes.last.size.height;
    expect(top, closeTo(screen.height - bottom, 1));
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
          detail: 'Porque la prueba de la fe produce paciencia ' * 4,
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
