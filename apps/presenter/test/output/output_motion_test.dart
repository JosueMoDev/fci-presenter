import 'dart:math';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/motions/motion_painter.dart';
import 'package:presenter/output/motions/motion_palette.dart';
import 'package:presenter/output/motions/motion_style.dart';
import 'package:presenter/output/output_motion.dart';
import 'package:presenter/output/output_view.dart';
import 'package:presenter/output/text_scrim.dart';
import 'package:presenter/output/text_shade.dart';

import '../support/projection_samples.dart';

const _size = Size(1280, 720);

void main() {
  final start = DateTime(2027);
  final calm = Tempo(startedAt: start);

  MotionMoment momentOf(WidgetTester tester, [int index = 0]) {
    final paint = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(OutputMotion),
            matching: find.byType(CustomPaint),
          ),
        )
        .elementAt(index);
    return switch (paint.painter) {
      final MotionPainter painter => painter.moment.value,
      _ => throw StateError('No motion'),
    };
  }

  Widget motion(
    Tempo tempo, {
    DateTime Function()? now,
    BackgroundMotion shown = BackgroundMotion.wave,
    OutputBackgroundStyle style = OutputBackgroundStyle.purple,
  }) => OutputMotion(
    motion: shown,
    tempo: tempo,
    style: style,
    now: now ?? () => start,
  );

  Future<Uint8List> pixelsOf(
    WidgetTester tester,
    BackgroundMotion drawn,
    OutputBackgroundStyle style,
    double beat, {
    Size? text,
  }) async {
    final moment = ValueNotifier<MotionMoment>((
      beat: beat,
      palette: MotionPalette.of(style),
      leaving: null,
      fade: 1,
    ));
    addTearDown(moment.dispose);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('shot'),
        child: CustomPaint(
          painter: MotionPainter(scene: drawn.scene, moment: moment),
          child: Center(
            child: TextShade(
              isShown: text != null,
              screenHeight: _size.height,
              child: SizedBox.fromSize(size: text ?? Size.zero),
            ),
          ),
        ),
      ),
    );
    final bytes = await tester.runAsync(() async {
      final image = await captureImage(
        tester.element(find.byKey(const ValueKey('shot'))),
      );
      final data = await image.toByteData();
      image.dispose();
      return data?.buffer.asUint8List();
    });
    return bytes ?? Uint8List(0);
  }

  void useScreen(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = _size;
    addTearDown(tester.view.reset);
  }

  final linear = [
    for (var value = 0; value < 256; value++)
      Color.fromARGB(255, value, value, value).computeLuminance(),
  ];

  double luminanceAt(Uint8List pixels, int offset) =>
      0.2126 * linear[pixels[offset]] +
      0.7152 * linear[pixels[offset + 1]] +
      0.0722 * linear[pixels[offset + 2]];

  for (final (drawn, style) in [
    for (final drawn in BackgroundMotion.values)
      for (final style in OutputBackgroundStyle.values) (drawn, style),
  ]) {
    final name = '${drawn.name} ${style.name}';
    testWidgets('045 CA-05 the text is always legible over $name', (
      tester,
    ) async {
      useScreen(tester);
      final text = TextTone.values
          .map((tone) => OutputStyle.colorOf(tone).computeLuminance())
          .reduce(min);
      var brightest = 0.0;
      for (final block in const [Size(400, 90), Size(1152, 648)]) {
        final place = Rect.fromCenter(
          center: _size.center(Offset.zero),
          width: block.width,
          height: block.height,
        );
        for (var step = 0; step < 16; step++) {
          final pixels = await pixelsOf(
            tester,
            drawn,
            style,
            step + 0.18,
            text: block,
          );
          expect(pixels, hasLength(1280 * 720 * 4));
          for (var y = place.top.toInt(); y < place.bottom; y++) {
            for (var x = place.left.toInt(); x < place.right; x++) {
              brightest = max(
                brightest,
                luminanceAt(pixels, (y * 1280 + x) * 4),
              );
            }
          }
        }
      }
      final contrast = (text + 0.05) / (brightest + 0.05);
      debugPrint('$name: ${contrast.toStringAsFixed(2)} a 1');
      expect(contrast, greaterThanOrEqualTo(4.5));
    });

    testWidgets('045 CA-06 a pulse does not flash over $name', (tester) async {
      useScreen(tester);
      const cell = 80;
      final low = <int, double>{};
      final high = <int, double>{};
      for (final moment in [0.0, 0.09, 0.18, 0.4, 0.7, 0.99]) {
        final pixels = await pixelsOf(tester, drawn, style, 4 + moment);
        final sums = <int, double>{};
        for (var y = 0; y < 720; y += 2) {
          for (var x = 0; x < 1280; x += 2) {
            final place = (y ~/ cell) * 100 + x ~/ cell;
            sums[place] =
                (sums[place] ?? 0) + luminanceAt(pixels, (y * 1280 + x) * 4);
          }
        }
        for (final MapEntry(key: place, value: sum) in sums.entries) {
          final mean = sum / (cell * cell / 4);
          low[place] = min(low[place] ?? 1, mean);
          high[place] = max(high[place] ?? 0, mean);
        }
      }
      final change = [
        for (final MapEntry(key: place, value: top) in high.entries)
          top - (low[place] ?? 0),
      ].reduce(max);
      debugPrint('$name: cambio ${change.toStringAsFixed(3)}');
      expect(change, lessThan(0.1));
    });
  }

  testWidgets('045 CA-07 two screens opened apart share the beat', (
    tester,
  ) async {
    var now = start;
    Widget screens({required bool both}) => Column(
      children: [
        Expanded(child: motion(calm, now: () => now)),
        if (both) Expanded(child: motion(calm, now: () => now)),
      ],
    );
    await tester.pumpWidget(screens(both: false));
    now = now.add(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpWidget(screens(both: true));
    await tester.pump(const Duration(milliseconds: 700));
    expect(momentOf(tester).beat, closeTo(3.2, 0.001));
    expect(momentOf(tester, 1).beat, closeTo(momentOf(tester).beat, 0.001));
  });

  testWidgets('045 CA-03 the speed changes without a jump', (tester) async {
    var now = start;
    await tester.pumpWidget(motion(calm, now: () => now));
    now = now.add(const Duration(milliseconds: 4300));
    await tester.pump(const Duration(milliseconds: 4300));
    final before = momentOf(tester).beat;
    final fast = calm.following(120, now);
    await tester.pumpWidget(motion(fast, now: () => now));
    await tester.pump();
    expect(momentOf(tester).beat, closeTo(before, 0.01));
    await tester.pump(const Duration(seconds: 1));
    expect(momentOf(tester).beat, closeTo(6, 0.01));
  });

  testWidgets('045 CA-12 the color fades into the next one', (tester) async {
    await tester.pumpWidget(motion(calm));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpWidget(motion(calm, style: OutputBackgroundStyle.night));
    await tester.pump();
    final from = MotionPalette.of(OutputBackgroundStyle.purple).first;
    final to = MotionPalette.of(OutputBackgroundStyle.night).first;
    expect(momentOf(tester).palette.first, from);
    await tester.pump(OutputMotion.fadeDuration ~/ 2);
    expect(momentOf(tester).palette.first, isNot(anyOf(from, to)));
    await tester.pump(OutputMotion.fadeDuration);
    expect(momentOf(tester).palette.first, to);
  });

  testWidgets('045 CA-12 one drawing fades into the other', (tester) async {
    await tester.pumpWidget(motion(calm));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpWidget(motion(calm, shown: BackgroundMotion.bars));
    expect(momentOf(tester).fade, 0);
    expect(momentOf(tester).leaving, BackgroundMotion.wave.scene);
    await tester.pump();
    await tester.pump(OutputMotion.fadeDuration ~/ 2);
    expect(momentOf(tester).fade, closeTo(0.5, 0.05));
    await tester.pump(OutputMotion.fadeDuration);
    expect(momentOf(tester).leaving, isNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('045 CA-05 only what surrounds the text gets darker', (
    tester,
  ) async {
    useScreen(tester);
    Future<Uint8List> shot(Size? text) => pixelsOf(
      tester,
      BackgroundMotion.mirror,
      OutputBackgroundStyle.sunset,
      2,
      text: text,
    );
    final clear = await shot(null);
    final shaded = await shot(const Size(400, 90));
    for (final (x, y) in [(20, 20), (1260, 20), (20, 700), (640, 700)]) {
      final at = (y * 1280 + x) * 4;
      expect(shaded.sublist(at, at + 4), clear.sublist(at, at + 4));
    }
    const center = (360 * 1280 + 640) * 4;
    expect(
      luminanceAt(shaded, center),
      lessThan(luminanceAt(clear, center) * 0.4),
    );
  });

  for (final placement in TextPlacement.values) {
    testWidgets('045 CA-05 the shade holds all the text, ${placement.name}', (
      tester,
    ) async {
      useScreen(tester);
      final fragments = [
        songLine,
        verse,
        const Fragment(
          id: 'p',
          text: 'Creer',
          citation: '1',
          layout: FragmentLayout.point,
        ),
        const Fragment(id: 'c', text: '05:00', layout: FragmentLayout.clock),
        const Visitors(names: ['Ana Ruiz', 'Luis', 'Eva'])
            .toProjectable()
            .fragments
            .first,
      ];
      for (final fragment in fragments) {
        Future<List<Rect>> show({required bool moves}) async {
          await tester.pumpWidget(
            Directionality(
              textDirection: TextDirection.ltr,
              child: OutputView(
                state: liveState(fragment),
                theme: ProjectionTheme(placement: placement),
                isAnimated: false,
                motion: moves
                    ? MotionBackground(
                        motion: BackgroundMotion.wave,
                        tempo: calm,
                      )
                    : null,
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          final texts = find.byType(RichText);
          return [
            for (var index = 0; index < texts.evaluate().length; index++)
              tester.getRect(texts.at(index)),
          ];
        }

        final plain = await show(moves: false);
        expect(
          tester.widget<TextShade>(find.byType(TextShade)).isShown,
          isFalse,
        );
        final shaded = await show(moves: true);
        expect(shaded, plain);
        expect(
          tester.widget<TextShade>(find.byType(TextShade)).isShown,
          isTrue,
        );
        final area = tester.getRect(find.byType(TextShade)).inflate(0.5);
        for (final text in shaded) {
          expect(area.expandToInclude(text), area);
        }
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('045 CA-08 what covers the screen stops it', (tester) async {
    final background = MotionBackground(
      motion: BackgroundMotion.wave,
      tempo: calm,
    );
    Future<void> show(
      ProjectionState state, {
      ui.Image? image,
      Widget? video,
    }) => tester.pumpWidget(
      OutputView(state: state, motion: background, image: image, video: video),
    );
    await show(liveState(songLine));
    expect(find.byType(OutputMotion), findsOneWidget);
    expect(find.byType(TextScrim), findsNothing);
    expect(tester.hasRunningAnimations, isTrue);
    await show(liveState(nextSongLine));
    expect(find.text('Tercera frase', findRichText: true), findsOneWidget);

    await show(
      liveState(const Fragment(id: 'v', text: '', video: 'uno.mp4')),
      video: const SizedBox.expand(),
    );
    expect(find.byType(OutputMotion), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
    await show(const ProjectionState());
    expect(find.byType(TextScrim), findsNothing);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('045 CA-09 with reduced motion it stays still', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(motion(calm));
    expect(tester.hasRunningAnimations, isTrue);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(momentOf(tester).beat, OutputMotion.stillBeat);
    tester.platformDispatcher.clearAllTestValues();
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
