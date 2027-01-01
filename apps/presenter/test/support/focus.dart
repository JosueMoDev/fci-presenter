import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/focus_ring.dart';

import 'marks.dart';

Rect? ringArea(WidgetTester tester) =>
    tester.state<FocusRingState>(find.byType(FocusRing)).area.value;

bool isFocused(Finder finder) {
  final node = FocusManager.instance.primaryFocus;
  final focused = node?.context;
  if (node is FocusScopeNode || focused == null) return false;
  return finder.evaluate().any((element) {
    if (element == focused) return true;
    var isRelated = false;
    focused.visitAncestorElements((ancestor) {
      isRelated = ancestor == element;
      return !isRelated;
    });
    element.visitAncestorElements((ancestor) {
      isRelated = isRelated || ancestor == focused;
      return !isRelated;
    });
    return isRelated;
  });
}

Future<void> tab(WidgetTester tester, {bool isBackwards = false}) => tapKey(
  tester,
  LogicalKeyboardKey.tab,
  holding: isBackwards ? LogicalKeyboardKey.shiftLeft : null,
);

Future<void> tabTo(WidgetTester tester, Finder finder) async {
  for (var step = 0; step < 90 && !isFocused(finder); step++) {
    await tab(tester);
  }
  expect(isFocused(finder), isTrue, reason: 'Tab does not reach $finder');
}

Future<List<FocusNode>> tabAround(WidgetTester tester) async {
  final visited = <FocusNode>[];
  for (var step = 0; step < 120; step++) {
    await tab(tester);
    final focused = FocusManager.instance.primaryFocus;
    if (focused == null || visited.contains(focused)) break;
    visited.add(focused);
  }
  return visited;
}
