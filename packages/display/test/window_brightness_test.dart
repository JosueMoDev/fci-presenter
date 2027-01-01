import 'package:display/display.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CA-08 the window bar follows the panel', (tester) async {
    final painted = <Brightness>[];
    for (final brightness in [
      Brightness.light,
      Brightness.light,
      Brightness.dark,
    ]) {
      await tester.pumpWidget(
        WindowBrightness(
          brightness: brightness,
          paint: painted.add,
          child: const SizedBox(),
        ),
      );
    }

    expect(painted, [Brightness.light, Brightness.dark]);
  });
}
