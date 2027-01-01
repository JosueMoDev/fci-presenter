import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/output/output_background.dart';

void main() {
  late ui.Image first;
  late ui.Image second;

  setUpAll(() async {
    first = await createTestImage(width: 3);
    second = await createTestImage(width: 5);
  });

  Future<void> show(
    WidgetTester tester,
    ui.Image? image, {
    bool fadesImage = true,
  }) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: OutputBackground(image: image, fadesImage: fadesImage),
    ),
  );

  List<ui.Image?> drawn(WidgetTester tester) => [
    for (final raw in tester.widgetList<RawImage>(find.byType(RawImage)))
      raw.image,
  ];

  testWidgets('043 CA-06 one image fades over the other', (tester) async {
    final handles = first.debugGetOpenHandleStackTraces()?.length;
    await show(tester, first);
    await show(tester, second);
    expect(drawn(tester), hasLength(2));
    expect(drawn(tester).first?.isCloneOf(first), isTrue);
    expect(drawn(tester).last, same(second));

    await tester.pump(OutputBackground.fadeDuration ~/ 2);
    final opacity = tester.widget<RawImage>(find.byType(RawImage).last).opacity;
    expect(opacity?.value, closeTo(0.5, 0.05));

    await tester.pumpAndSettle();
    expect(drawn(tester), [second]);
    expect(first.debugGetOpenHandleStackTraces()?.length, handles);
  });

  testWidgets('043 CA-01 a single image or a color changes at once', (
    tester,
  ) async {
    await show(tester, first, fadesImage: false);
    await show(tester, second, fadesImage: false);
    expect(drawn(tester), [second]);
    expect(tester.hasRunningAnimations, isFalse);

    await show(tester, null, fadesImage: false);
    expect(drawn(tester), isEmpty);
    await show(tester, first, fadesImage: false);
    expect(drawn(tester), [first]);
  });

  testWidgets('050 CA-06 an image fades into a color and back', (tester) async {
    final handles = first.debugGetOpenHandleStackTraces()?.length;
    await show(tester, null);
    await show(tester, first);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(drawn(tester), [first]);
    await show(tester, null);
    expect(drawn(tester).single?.isCloneOf(first), isTrue);
    await tester.pumpAndSettle();
    expect(drawn(tester), isEmpty);
    expect(first.debugGetOpenHandleStackTraces()?.length, handles);
  });

  testWidgets('043 CA-11 a fade cut short frees the older image', (
    tester,
  ) async {
    final handles = first.debugGetOpenHandleStackTraces()?.length;
    await show(tester, first);
    await show(tester, second);
    await tester.pump(const Duration(milliseconds: 200));
    await show(tester, null);
    await tester.pumpAndSettle();
    expect(first.debugGetOpenHandleStackTraces()?.length, handles);

    await show(tester, first);
    await show(tester, second);
    await tester.pumpWidget(const SizedBox());
    expect(first.debugGetOpenHandleStackTraces()?.length, handles);
  });
}
