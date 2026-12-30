import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/flame_paths.dart';
import 'package:presenter/design_system/svg_path.dart';

typedef _Icon = ({int width, int height, Uint8List pixels});

const _folder = 'macos/Runner/Assets.xcassets/AppIcon.appiconset';

Future<_Icon> _read(int size) async {
  final bytes = await File('$_folder/app_icon_$size.png').readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  final image = (await codec.getNextFrame()).image;
  final data = await image.toByteData();
  final icon = (
    width: image.width,
    height: image.height,
    pixels: data?.buffer.asUint8List() ?? Uint8List(0),
  );
  image.dispose();
  codec.dispose();
  return icon;
}

Color _colorAt(_Icon icon, int x, int y) {
  final index = (y * icon.width + x) * 4;
  final [red, green, blue, alpha] = icon.pixels.sublist(index, index + 4);
  return Color.fromARGB(alpha, red, green, blue);
}

Rect _around(Iterable<Offset> points) => points
    .map((point) => point & Size.zero)
    .reduce((area, point) => area.expandToInclude(point));

void main() {
  for (final size in [16, 32, 64, 128, 256, 512, 1024]) {
    testWidgets('CA-01 CA-02 CA-04 the $size icon is the flame', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final icon = await _read(size);

        expect((icon.width, icon.height), (size, size));
        for (final x in [0, size - 1]) {
          for (final y in [0, size - 1]) {
            expect(_colorAt(icon, x, y).a, 0);
          }
        }
        expect(_colorAt(icon, size ~/ 2, size ~/ 8), AppColors.background);
      });
    });
  }

  testWidgets('CA-03 CA-04 has the shape and color of the loading flame', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final icon = await _read(1024);
      final painted = _around([
        for (var y = 0; y < 1024; y++)
          for (var x = 0; x < 1024; x++)
            if (_colorAt(icon, x, y) == AppColors.accent)
              Offset(x + 0.5, y + 0.5),
      ]);
      final flame = Path();
      for (final part in flamePaths) {
        flame.addPath(pathFromSvg(part), Offset.zero);
      }
      final drawn = _around([
        for (final metric in flame.computeMetrics())
          for (var step = 0.0; step <= metric.length; step += 0.1)
            ?metric.getTangentForOffset(step)?.position,
      ]);
      expect((painted.center - const Offset(512, 512)).distance, lessThan(3));

      final scale = drawn.height / painted.height;
      var checked = 0;
      var different = 0;
      for (var y = 200; y < 824; y += 4) {
        for (var x = 200; x < 824; x += 4) {
          final point =
              drawn.center +
              (Offset(x + 0.5, y + 0.5) - painted.center) * scale;
          final expected = flame.contains(point)
              ? AppColors.accent
              : AppColors.background;
          checked++;
          if (_colorAt(icon, x, y) != expected) different++;
        }
      }
      expect(different / checked, lessThan(0.02));
    });
  });
}
