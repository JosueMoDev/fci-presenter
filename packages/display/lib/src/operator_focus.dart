import 'package:flutter/widgets.dart';

FocusNode? operatorFocus() {
  var node = FocusManager.instance.primaryFocus;
  while (node is FocusScopeNode) {
    final child = node.focusedChild;
    if (child == null) break;
    node = child;
  }
  return node;
}
