import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/svg_path.dart';

void main() {
  for (final icon in LineIcons.values) {
    test('the icon ${icon.name} fits its box', () {
      final path = pathFromSvg(icon.data);
      final points = [
        for (final line in path.computeMetrics())
          for (var step = 0; step <= 20; step++)
            ?line.getTangentForOffset(line.length * step / 20)?.position,
      ];
      final bounds = points
          .map((point) => Rect.fromCircle(center: point, radius: 0))
          .reduce((all, point) => all.expandToInclude(point));

      expect(bounds.longestSide, greaterThan(8));
      expect(
        const Rect.fromLTWH(1, 1, 22, 22).expandToInclude(bounds),
        const Rect.fromLTWH(1, 1, 22, 22),
      );
    });
  }

  testWidgets('an icon keeps its size inside a larger box', (tester) async {
    await tester.pumpWidget(
      const Center(
        child: SizedBox.square(
          dimension: 48,
          child: LineIcon(LineIcons.search, size: 20),
        ),
      ),
    );

    final drawing = find.descendant(
      of: find.byType(LineIcon),
      matching: find.byType(CustomPaint),
    );
    expect(tester.getSize(drawing), const Size.square(20));
  });

  testWidgets('an icon takes the size of its button', (tester) async {
    await tester.pumpWidget(
      const Center(
        child: IconTheme(
          data: IconThemeData(size: 18),
          child: LineIcon(LineIcons.add),
        ),
      ),
    );

    expect(tester.getSize(find.byType(LineIcon)), const Size.square(18));
  });
}
