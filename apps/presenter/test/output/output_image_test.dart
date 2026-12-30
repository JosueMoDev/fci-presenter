import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/features/themes/image_decoder.dart';
import 'package:presenter/output/output_view.dart';
import 'package:presenter/output/text_scrim.dart';

Future<ui.Image> _painted(
  int width,
  int height,
  void Function(ui.Canvas canvas) paint,
) async {
  final recorder = ui.PictureRecorder();
  paint(ui.Canvas(recorder));
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  return image;
}

Future<ui.Image> _white(int width, int height) => _painted(
  width,
  height,
  (canvas) => canvas.drawColor(const Color(0xFFFFFFFF), BlendMode.src),
);

void main() {
  const verse = Fragment(id: 'v', text: ' ', citation: ' ');

  Future<Uint8List> pixelsOf(
    WidgetTester tester,
    ui.Image image,
    ProjectionState state, {
    Size screen = const Size(320, 180),
    ImageShade shade = ImageShade.full,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = screen;
    addTearDown(tester.view.reset);
    const key = ValueKey('capture');
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: OutputView(state: state, image: image, imageShade: shade),
      ),
    );
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(key),
    );
    final pixels = await tester.runAsync(() async {
      final capture = await boundary.toImage();
      final data = await capture.toByteData();
      capture.dispose();
      return data?.buffer.asUint8List();
    });
    return pixels ?? Uint8List(0);
  }

  testWidgets('CA-05 every text color is readable over a white image', (
    tester,
  ) async {
    final image = await tester.runAsync(() => _white(32, 18));
    final pixels = await pixelsOf(
      tester,
      image ?? (throw StateError('No image')),
      const ProjectionState(liveFragment: verse),
    );
    expect(pixels, isNotEmpty);
    var brightest = 0.0;
    for (var index = 0; index < pixels.length; index += 4) {
      final luminance = Color.fromARGB(
        255,
        pixels[index],
        pixels[index + 1],
        pixels[index + 2],
      ).computeLuminance();
      if (luminance > brightest) brightest = luminance;
    }

    for (final tone in TextTone.values) {
      final text = OutputStyle.colorOf(tone).computeLuminance();
      expect((text + 0.05) / (brightest + 0.05), greaterThan(4.5));
    }
  });

  testWidgets('024 CA-07 CA-08 the shade is a share of the full one', (
    tester,
  ) async {
    final image = await tester.runAsync(() => _white(32, 18));
    for (final shade in ImageShade.values) {
      final pixels = await pixelsOf(
        tester,
        image ?? (throw StateError('No image')),
        const ProjectionState(liveFragment: verse),
        shade: shade,
      );
      final share = shade.percent / 100;
      for (final (row, darkness) in [(0, 0xA6), (90, 0xC2), (179, 0xA6)]) {
        expect(pixels[row * 320 * 4], closeTo(255 - darkness * share, 2));
      }
    }
  });

  testWidgets('CA-05 only the text brings the shade', (tester) async {
    final image = await tester.runAsync(() => _white(32, 18));
    for (final state in const [
      ProjectionState(),
      ProjectionState(liveFragment: verse, mode: ProjectionMode.textHidden),
    ]) {
      final pixels = await pixelsOf(
        tester,
        image ?? (throw StateError('No image')),
        state,
      );
      expect(find.byType(TextScrim), findsNothing);
      expect(pixels.every((channel) => channel == 255), isTrue);
    }
  });

  for (final screen in const [Size(320, 180), Size(240, 180), Size(180, 320)]) {
    testWidgets('CA-06 the image fills $screen without deforming', (
      tester,
    ) async {
      final image = await tester.runAsync(
        () => _painted(
          400,
          400,
          (canvas) => canvas
            ..drawColor(const Color(0xFFFFFFFF), BlendMode.src)
            ..drawRect(
              const Rect.fromLTWH(180, 180, 40, 40),
              Paint()..color = const Color(0xFFFF0000),
            ),
        ),
      );
      final pixels = await pixelsOf(
        tester,
        image ?? (throw StateError('No image')),
        const ProjectionState(),
        screen: screen,
      );
      final width = screen.width.toInt();
      final height = screen.height.toInt();
      bool isRed(int x, int y) => pixels[(y * width + x) * 4 + 1] < 128;
      final across = [
        for (var x = 0; x < width; x++)
          if (isRed(x, height ~/ 2)) x,
      ].length;
      final down = [
        for (var y = 0; y < height; y++)
          if (isRed(width ~/ 2, y)) y,
      ].length;

      expect(across, closeTo(down, 1));
      expect(across, closeTo(screen.longestSide / 10, 2));
      for (var index = 3; index < pixels.length; index += 4) {
        if (pixels[index] != 255) fail('There is an empty pixel');
      }
    });
  }

  testWidgets('CA-09 large images shrink and damaged ones are rejected', (
    tester,
  ) async {
    await tester.runAsync(() async {
      Future<ui.Size?> decodedSize(int width, int height) async {
        final image = await _white(width, height);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        final decoded = await decodeForOutputs(
          data?.buffer.asUint8List() ?? Uint8List(0),
        );
        final size = decoded == null
            ? null
            : ui.Size(decoded.width.toDouble(), decoded.height.toDouble());
        decoded?.dispose();
        return size;
      }

      expect(await decodedSize(64, 36), const ui.Size(64, 36));
      expect(await decodedSize(5120, 2880), const ui.Size(3840, 2160));
      expect(await decodeForOutputs(Uint8List.fromList([1, 2, 3])), isNull);
      expect(await decodeForOutputs(Uint8List(0)), isNull);
    });
  });
}
