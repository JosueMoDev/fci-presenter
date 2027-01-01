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
import 'package:presenter/output/output_background.dart';
import 'package:presenter/output/output_motion.dart';
import 'package:presenter/output/output_view.dart';
import 'package:presenter/output/text_scrim.dart';
import 'package:presenter/output/text_shade.dart';

import '../support/projection_samples.dart';

const _size = Size(640, 360);

Future<ui.Image> _plain(Color color) {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(color, BlendMode.src);
  return recorder.endRecording().toImage(16, 9);
}

void main() {
  late ui.Image white;
  late ui.Image green;

  setUpAll(() async {
    white = await _plain(const Color(0xFFFFFFFF));
    green = await _plain(const Color(0xFF00FF00));
  });
  tearDownAll(() {
    white.dispose();
    green.dispose();
  });

  Widget view({
    ui.Image? image,
    BackgroundMotion? motion,
    ProjectionState state = const ProjectionState(),
  }) => Directionality(
    textDirection: TextDirection.ltr,
    child: RepaintBoundary(
      key: const ValueKey('shot'),
      child: OutputView(
        state: state,
        image: image,
        isAnimated: false,
        motion: motion == null
            ? null
            : MotionBackground(
                motion: motion,
                tempo: Tempo(startedAt: DateTime(2027)),
              ),
      ),
    ),
  );

  Future<List<Color>> pixels(WidgetTester tester, Widget shown) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = _size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(shown);
    final data = await tester.runAsync(() async {
      final image = await captureImage(
        tester.element(find.byKey(const ValueKey('shot'))),
      );
      final bytes = await image.toByteData();
      image.dispose();
      return bytes;
    });
    final bytes = data ?? ByteData(0);
    return [
      for (var at = 0; at < bytes.lengthInBytes; at += 4)
        Color.fromARGB(
          255,
          bytes.getUint8(at),
          bytes.getUint8(at + 1),
          bytes.getUint8(at + 2),
        ),
    ];
  }

  Widget layers(
    BackgroundMotion motion,
    OutputBackgroundStyle style,
    double beat,
    Size block,
  ) {
    final moment = ValueNotifier<MotionMoment>((
      beat: beat,
      palette: MotionPalette.of(style),
      leaving: null,
      fade: 1,
    ));
    addTearDown(moment.dispose);
    return RepaintBoundary(
      key: const ValueKey('shot'),
      child: Stack(
        fit: StackFit.expand,
        textDirection: TextDirection.ltr,
        children: [
          const ColoredBox(color: Color(0xFFFFFFFF)),
          const TextScrim(),
          CustomPaint(
            painter: MotionPainter(
              scene: motion.scene,
              moment: moment,
              isOverImage: true,
            ),
          ),
          Center(
            child: TextShade(
              isShown: true,
              screenHeight: _size.height,
              child: SizedBox.fromSize(size: block),
            ),
          ),
        ],
      ),
    );
  }

  double brightestIn(List<Color> shown, Size block) {
    final area = Rect.fromCenter(
      center: _size.center(Offset.zero),
      width: block.width,
      height: block.height,
    );
    return {
      for (var y = area.top.ceil(); y < area.bottom; y++)
        for (var x = area.left.ceil(); x < area.right; x++)
          shown[y * _size.width.toInt() + x],
    }.map((color) => color.computeLuminance()).reduce(max);
  }

  for (final motion in BackgroundMotion.values) {
    testWidgets('051 CA-02 ${motion.name} and the image are both seen', (
      tester,
    ) async {
      final plain = await pixels(tester, view(image: green));
      final drawn = await pixels(tester, view(image: green, motion: motion));
      final same = [
        for (final (index, color) in drawn.indexed)
          if (color == plain[index]) index,
      ].length;
      expect(same, greaterThan(drawn.length ~/ 5));
      expect(drawn.length - same, greaterThan(drawn.length ~/ 200));
    });

    for (final style in OutputBackgroundStyle.values) {
      final name = '${motion.name} ${style.name}';
      testWidgets('051 CA-05 the text is legible over white with $name', (
        tester,
      ) async {
        final text = TextTone.values
            .map((tone) => OutputStyle.colorOf(tone).computeLuminance())
            .reduce(min);
        var brightest = 0.0;
        for (final block in const [Size(200, 45), Size(576, 324)]) {
          for (var step = 0; step < 16; step++) {
            final shown = await pixels(
              tester,
              layers(motion, style, step + 0.18, block),
            );
            brightest = max(brightest, brightestIn(shown, block));
          }
        }
        final contrast = (text + 0.05) / (brightest + 0.05);
        debugPrint('$name: ${contrast.toStringAsFixed(2)} a 1');
        expect(contrast, greaterThanOrEqualTo(4.5));
      });
    }
  }

  testWidgets('051 CA-05 the shade goes behind the drawing', (tester) async {
    await tester.pumpWidget(
      view(
        image: white,
        motion: BackgroundMotion.bars,
        state: liveState(songLine),
      ),
    );
    final shown = [for (final widget in tester.allWidgets) widget.runtimeType];
    final scrim = shown.indexOf(TextScrim);
    expect(scrim, greaterThan(shown.indexOf(OutputBackground)));
    expect(scrim, lessThan(shown.indexOf(OutputMotion)));
    expect(tester.widget<TextShade>(find.byType(TextShade)).isShown, isTrue);
  });

  testWidgets('051 CA-04 changing the image does not restart the drawing', (
    tester,
  ) async {
    await tester.pumpWidget(view(image: white, motion: BackgroundMotion.wave));
    final before = tester.state(find.byType(OutputMotion));
    for (final image in [green, null, white]) {
      await tester.pumpWidget(
        view(image: image, motion: BackgroundMotion.wave),
      );
      expect(tester.state(find.byType(OutputMotion)), same(before));
      expect(find.byType(OutputBackground), findsOneWidget);
    }
  });
}
