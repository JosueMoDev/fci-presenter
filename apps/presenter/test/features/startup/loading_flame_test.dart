import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/flame_paths.dart';
import 'package:presenter/features/startup/widgets/loading_flame.dart';

typedef _Paint = ({int empty, int filled, double top, double bottom});

Future<_Paint> _paintAt(WidgetTester tester, double progress) async {
  await tester.pumpWidget(
    Center(
      child: RepaintBoundary(child: LoadingFlame(progress: progress)),
    ),
  );
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary),
  );
  final pixels = await tester.runAsync(() async {
    final image = await boundary.toImage();
    return (width: image.width, data: await image.toByteData());
  });
  final data = pixels?.data ?? ByteData(0);
  final rowBytes = (pixels?.width ?? 1) * 4;

  int argb(Color color) => color.toARGB32();
  var empty = 0;
  final rows = <int>[];
  for (var at = 0; at < data.lengthInBytes; at += 4) {
    final rgba = data.getUint32(at);
    final color = (rgba >> 8) | ((rgba & 0xFF) << 24);
    if (color == argb(AppColors.border)) empty++;
    if (color == argb(AppColors.accent)) rows.add(at ~/ rowBytes);
  }
  return (
    empty: empty,
    filled: rows.length,
    top: rows.isEmpty ? 0.0 : rows.first / LoadingFlame.size,
    bottom: rows.isEmpty ? 0.0 : rows.last / LoadingFlame.size,
  );
}

void main() {
  testWidgets('CA-03 fills with purple from the bottom up', (tester) async {
    final start = await _paintAt(tester, 0);
    expect(start.empty, greaterThan(0));
    expect(start.filled, 0);

    final half = await _paintAt(tester, 0.5);
    expect(half.empty, greaterThan(0));
    expect(half.filled, greaterThan(0));
    expect(half.top, closeTo(0.5, 0.05));
    expect(half.bottom, greaterThan(0.8));

    final full = await _paintAt(tester, 1);
    expect(full.empty, 0);
    expect(full.filled, greaterThan(half.filled));
    expect(full.top, lessThan(0.2));
  });

  test('the drawing is the one in the SVG file', () {
    final svg = File('assets/brand/flame.svg').readAsStringSync();
    final paths = RegExp('d="([^"]+)"')
        .allMatches(svg)
        .map((match) => match.group(1))
        .toList();

    expect(paths, hasLength(2));
    expect(flamePaths, paths);
  });
}
