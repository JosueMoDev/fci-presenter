import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:windows_spike/operator_screen.dart';
import 'package:windows_spike/spike_controller.dart';

void main() {
  testWidgets('a number key projects that line', (tester) async {
    final controller = SpikeController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(home: OperatorScreen(controller: controller)),
    );
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.digit5, character: '5');
    expect(controller.live.value, 4);

    await tester.sendKeyEvent(LogicalKeyboardKey.numpad2, character: '2');
    expect(controller.live.value, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.digit9, character: '9');
    expect(controller.live.value, 1);
    await tester.pump();
  });
}
