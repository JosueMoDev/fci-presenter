import 'package:display/src/operator_focus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FocusNode panel;
  late FocusNode output;

  setUp(() {
    panel = FocusNode(debugLabel: 'panel');
    output = FocusNode(debugLabel: 'output');
  });

  tearDown(() {
    panel.dispose();
    output.dispose();
  });

  Widget window(FocusNode node) => FocusScope(
    parentNode: FocusManager.instance.rootScope,
    child: Focus(focusNode: node, child: const SizedBox()),
  );

  Future<void> pumpWindows(WidgetTester tester, {required bool hasOutput}) =>
      tester.pumpWidget(
        Column(children: [window(panel), if (hasOutput) window(output)]),
      );

  Future<void> openOutput(WidgetTester tester) async {
    final focus = operatorFocus();
    await pumpWindows(tester, hasOutput: true);
    output.requestFocus();
    await tester.pump();
    expect(output.hasPrimaryFocus, isTrue);

    focus?.requestFocus();
    await tester.pump();
  }

  testWidgets('001 CA-07 the panel keeps the keyboard', (tester) async {
    await pumpWindows(tester, hasOutput: false);
    panel.requestFocus();
    await tester.pump();

    await openOutput(tester);

    expect(panel.hasPrimaryFocus, isTrue);
  });

  testWidgets('001 CA-07 the panel keeps the keyboard when the app is behind', (
    tester,
  ) async {
    await pumpWindows(tester, hasOutput: false);
    panel.requestFocus();
    await tester.pump();
    FocusManager.instance.rootScope.requestScopeFocus();
    await tester.pump();
    expect(panel.hasPrimaryFocus, isFalse);

    await openOutput(tester);

    expect(panel.hasPrimaryFocus, isTrue);
  });
}
