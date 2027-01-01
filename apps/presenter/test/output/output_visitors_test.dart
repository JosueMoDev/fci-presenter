import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/output/output_view.dart';
import 'package:presenter/output/output_visitors.dart';
import 'package:presenter/output/text_scrim.dart';

import '../support/projection_samples.dart';
import '../support/real_fonts.dart';

const _people = [
  'Ana Ruiz',
  'Familia Hernández López',
  'José Luis Martínez',
  'María Fernanda Rodríguez',
  'Luis',
  'Guadalupe Villanueva',
];

void main() {
  late ui.Image image;

  setUpAll(() async {
    await loadRealFonts();
    image = await createTestImage();
  });

  List<Fragment> pagesOf(int count) => Visitors(
    names: [
      for (var index = 0; index < count; index++)
        '${_people[index % _people.length]} ${index ~/ _people.length}',
    ],
  ).toProjectable().fragments;

  Future<void> show(
    WidgetTester tester,
    Fragment page, {
    Size screen = const Size(1920, 1080),
    bool isAnimated = true,
    OutputTextSize textSize = OutputTextSize.normal,
    OccasionAnimation? animation,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = screen;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OutputView(
        state: liveState(page),
        isAnimated: isAnimated,
        textSize: textSize,
        animation: animation,
      ),
    );
    expect(tester.takeException(), isNull);
  }

  List<double> opacities(WidgetTester tester) => [
    for (final fade in tester.widgetList<FadeTransition>(
      find.descendant(
        of: find.byType(OutputVisitors),
        matching: find.byType(FadeTransition),
      ),
    ))
      fade.opacity.value,
  ];

  for (final (width, height) in outputSizes) {
    testWidgets('047 CA-03 CA-04 every name is whole in $width x $height', (
      tester,
    ) async {
      final screen = Size(width.toDouble(), height.toDouble());
      for (final count in [1, 5, 12, 13, 40]) {
        for (final page in pagesOf(count)) {
          for (final textSize in [
            OutputTextSize.normal,
            OutputTextSize.values.last,
          ]) {
            await show(
              tester,
              page,
              screen: screen,
              isAnimated: false,
              textSize: textSize,
            );
            final texts = find.byType(RichText);
            expect(texts, findsNWidgets(page.names.length + 1));
            final places = [
              for (final element in texts.evaluate())
                if (element.renderObject case final RenderBox box)
                  box.localToGlobal(Offset.zero) & box.size,
            ];
            for (final (index, place) in places.indexed) {
              expect(place.left, greaterThanOrEqualTo(0));
              expect(place.top, greaterThanOrEqualTo(0));
              expect(place.right, lessThanOrEqualTo(screen.width));
              expect(place.bottom, lessThanOrEqualTo(screen.height));
              for (final other in places.skip(index + 1)) {
                expect(place.deflate(0.5).overlaps(other), isFalse);
              }
            }
            for (final text in tester.widgetList<RichText>(texts)) {
              expect(
                text.text.style?.fontSize,
                greaterThan(screen.height * 0.04),
              );
            }
          }
          await tester.pumpWidget(const SizedBox());
        }
      }
    });
  }

  testWidgets('047 CA-05 they arrive one after another and all stay', (
    tester,
  ) async {
    await show(tester, pagesOf(12).first);
    expect(opacities(tester), everyElement(0));
    await tester.pump(const Duration(milliseconds: 200));
    expect(opacities(tester).first, greaterThan(0));
    expect(opacities(tester).last, 0);
    await tester.pump(OutputVisitors.maxDelay + OutputVisitors.fadeDuration);
    expect(opacities(tester), everyElement(1));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('047 CA-10 up to three names go large, one under another', (
    tester,
  ) async {
    Future<List<Rect>> placesOf(Fragment page) async {
      await show(tester, page, isAnimated: false);
      final texts = find.byType(RichText);
      return [
        for (var index = 1; index <= page.names.length; index++)
          tester.getRect(texts.at(index)),
      ];
    }

    double sizeOfNames() =>
        tester
            .widgetList<RichText>(find.byType(RichText))
            .last
            .text
            .style
            ?.fontSize ??
        0;

    final pages = Visitors(
      names: [for (var index = 10; index < 22; index++) 'Ana $index'],
    ).toProjectable().fragments;
    for (final page in [pages.first, pagesOf(5).first]) {
      final places = await placesOf(page);
      expect(places, hasLength(page.names.length));
      for (final (index, place) in places.indexed) {
        expect(place.center.dx, closeTo(960, 1));
        expect(place.height, lessThan(sizeOfNames() * 1.5));
        if (index > 0) {
          expect(place.top, greaterThan(places[index - 1].bottom));
        }
      }
      if (page == pages.first) {
        expect(sizeOfNames(), greaterThan(1080 * 0.1));
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('047 CA-10 it ends with the message alone and larger', (
    tester,
  ) async {
    double sizeOfMessage() =>
        tester
            .widgetList<RichText>(find.byType(RichText))
            .first
            .text
            .style
            ?.fontSize ??
        0;

    final pages = const Visitors(
      message: '¡Hola!',
      names: ['Ana'],
    ).toProjectable().fragments;
    await show(tester, pages.first, isAnimated: false);
    final beside = sizeOfMessage();
    await show(tester, pages.last, isAnimated: false);
    expect(find.byType(RichText), findsOneWidget);
    expect(sizeOfMessage(), greaterThan(beside * 1.4));
  });

  testWidgets('047 CA-05 a still sample shows them all at once', (
    tester,
  ) async {
    await show(tester, pagesOf(12).first, isAnimated: false);
    expect(opacities(tester), everyElement(1));
  });

  testWidgets('047 CA-06 it has the shade of an image and the shadow', (
    tester,
  ) async {
    await tester.pumpWidget(
      OutputView(
        state: liveState(pagesOf(5).first),
        image: image,
        animation: OccasionAnimation.confetti,
      ),
    );
    expect(find.byType(TextScrim), findsOneWidget);
    for (final text in tester.widgetList<RichText>(
      find.descendant(
        of: find.byType(OutputVisitors),
        matching: find.byType(RichText),
      ),
    )) {
      expect(text.text.style?.shadows, isNotEmpty);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
