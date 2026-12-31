import 'package:material_ui/material_ui.dart';

Rect? focusAreaIn(RenderObject? root) {
  final node = FocusManager.instance.primaryFocus;
  final context = node?.context;
  if (node is FocusScopeNode || context == null || !context.mounted) {
    return null;
  }
  final field = context.findAncestorStateOfType<State<InputDecorator>>();
  final control = (field?.context ?? context).findRenderObject();
  if (control is! RenderBox || !control.hasSize || !control.attached) {
    return null;
  }
  return _visibleArea(control, root);
}

Rect? _visibleArea(RenderBox control, RenderObject? root) {
  var area = Offset.zero & control.size;
  RenderObject child = control;
  while (child != root) {
    final parent = child.parent;
    if (parent == null) return null;
    final clip = parent.describeApproximatePaintClip(child);
    final transform = Matrix4.identity();
    parent.applyPaintTransform(child, transform);
    area = MatrixUtils.transformRect(transform, area);
    if (clip != null) area = area.intersect(clip);
    if (area.width <= 0 || area.height <= 0) return null;
    child = parent;
  }
  return area;
}
