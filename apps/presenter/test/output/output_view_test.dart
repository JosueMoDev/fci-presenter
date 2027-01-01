import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/output/output_background.dart';
import 'package:presenter/output/output_view.dart';

import '../support/projection_samples.dart';
import '../support/rendered_text.dart';

const ValueKey<String> _captureKey = ValueKey('capture');

Future<void> _pumpOutput(
  WidgetTester tester,
  ProjectionState state, {
  (int, int) size = (1280, 720),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(size.$1.toDouble(), size.$2.toDouble());
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _captureKey,
      child: OutputView(state: state),
    ),
  );
}

Future<Uint8List> _pixelsOf(WidgetTester tester, ProjectionState state) async {
  await _pumpOutput(tester, state, size: (320, 180));
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_captureKey),
  );
  final pixels = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data?.buffer.asUint8List();
  });
  return pixels ?? Uint8List(0);
}

Matcher get _isAllBlack => predicate<Uint8List>(
  (pixels) =>
      pixels.isNotEmpty &&
      Uint32List.sublistView(pixels).every((pixel) => pixel == 0xFF000000),
  'is completely black',
);

RenderObject _innermost(RenderObject renderObject) {
  RenderObject? child;
  renderObject.visitChildren((visited) => child = visited);
  return switch (child) {
    null => renderObject,
    final found => _innermost(found),
  };
}

void main() {
  group('Modes', () {
    testWidgets('CA-18 normal shows background and text', (tester) async {
      final empty = await _pixelsOf(tester, const ProjectionState());
      final live = await _pixelsOf(tester, liveState(songLine));

      expect(find.text(songLine.text, findRichText: true), findsOneWidget);
      expect(find.byType(OutputBackground), findsOneWidget);
      expect(live, isNot(empty));
      expect(live.sublist(0, 4), empty.sublist(0, 4));
    });

    testWidgets('CA-18 nothing live shows only the background', (tester) async {
      final pixels = await _pixelsOf(tester, const ProjectionState());

      expect(find.byType(OutputBackground), findsOneWidget);
      expect(find.byType(RichText), findsNothing);
      expect(pixels, isNot(_isAllBlack));
    });

    testWidgets('CA-18 hidden text shows only the background', (tester) async {
      final empty = await _pixelsOf(tester, const ProjectionState());
      final hidden = await _pixelsOf(
        tester,
        liveState(verse, mode: ProjectionMode.textHidden),
      );

      expect(hidden, empty);
    });

    testWidgets('CA-18 black shows a completely black screen', (tester) async {
      final pixels = await _pixelsOf(
        tester,
        liveState(verse, mode: ProjectionMode.black),
      );

      expect(pixels, _isAllBlack);
    });
  });

  group('Text size', () {
    final texts = <String, String>{
      'one word': 'Amén',
      'two phrases': songLine.text,
      'one long word': 'Extraordinariamentelarguísimo' * 2,
      'a long verse': List.filled(60, 'palabra').join(' '),
    };

    for (final size in outputSizes) {
      final (width, height) = size;
      final area = Size(width * 0.9, height * 0.9);
      final safeArea = Rect.fromLTWH(
        width * 0.05,
        height * 0.05,
        area.width,
        area.height,
      ).inflate(0.5);

      for (final MapEntry(key: name, value: text) in texts.entries) {
        testWidgets('CA-19 $name is as large as allowed in $width×$height', (
          tester,
        ) async {
          await _pumpOutput(
            tester,
            liveState(Fragment(id: 'sample', text: text)),
            size: size,
          );
          final rendered = RenderedText(tester, text);
          final maxLineHeight = height * 0.15;

          expect(safeArea.expandToInclude(rendered.rect), safeArea);
          expect(rendered.isComplete, isTrue);
          expect(rendered.fits(area, maxLineHeight: maxLineHeight), isTrue);
          expect(
            rendered.fits(area, maxLineHeight: maxLineHeight, growth: 1.03),
            isFalse,
          );
        });
      }

      testWidgets('CA-20 citation goes below the text in $width×$height', (
        tester,
      ) async {
        await _pumpOutput(tester, liveState(verse), size: size);
        final text = RenderedText(tester, verse.text);
        final reference = RenderedText(tester, 'Juan 3:16 · RVR1960');

        expect(reference.rect.top, greaterThanOrEqualTo(text.rect.bottom));
        expect(reference.fontSize, lessThan(text.fontSize));
        expect(text.isComplete, isTrue);
        expect(reference.isComplete, isTrue);
        expect(safeArea.expandToInclude(text.rect), safeArea);
        expect(safeArea.expandToInclude(reference.rect), safeArea);
      });
    }
  });

  group('Citation and attribution', () {
    testWidgets('CA-20 shows only the citation when it is the only one', (
      tester,
    ) async {
      await _pumpOutput(
        tester,
        liveState(
          const Fragment(id: 'v', text: 'Texto', citation: 'Salmos 1:2'),
        ),
      );

      expect(find.text('Salmos 1:2', findRichText: true), findsOneWidget);
    });

    testWidgets('CA-20 shows only the attribution when it is the only one', (
      tester,
    ) async {
      await _pumpOutput(
        tester,
        liveState(
          const Fragment(id: 'v', text: 'Texto', attribution: 'RVR1960'),
        ),
      );

      expect(find.text('RVR1960', findRichText: true), findsOneWidget);
    });

    testWidgets('CA-20 shows nothing else when the fragment has neither', (
      tester,
    ) async {
      await _pumpOutput(tester, liveState(songLine));

      expect(find.byType(RichText), findsOneWidget);
    });
  });

  testWidgets('CA-21 changing the fragment does not repaint the background', (
    tester,
  ) async {
    final painted = <RenderObject>{};
    await _pumpOutput(tester, liveState(songLine));
    final background = _innermost(
      tester.renderObject(find.byType(OutputBackground)),
    );

    debugOnProfilePaint = painted.add;
    try {
      await _pumpOutput(tester, liveState(nextSongLine));
    } finally {
      debugOnProfilePaint = null;
    }

    final text = tester.renderObject(
      find.text(nextSongLine.text, findRichText: true),
    );
    expect(painted, contains(text));
    expect(painted, isNot(contains(background)));
  });
}
