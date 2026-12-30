import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class FilledWrap extends MultiChildRenderObjectWidget {
  const new({
    required this.spacing,
    required super.children,
    this.isFirstWider = false,
    super.key,
  });

  final double spacing;
  final bool isFirstWider;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderFilledWrap(spacing, isFirstWider: isFirstWider);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderFilledWrap renderObject,
  ) => renderObject
    ..spacing = spacing
    ..isFirstWider = isFirstWider;
}

class FilledWrapSlot extends ContainerBoxParentData<RenderBox>;

class RenderFilledWrap extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, FilledWrapSlot>,
        RenderBoxContainerDefaultsMixin<RenderBox, FilledWrapSlot> {
  new(this._spacing, {required this._isFirstWider});

  double _spacing;
  bool _isFirstWider;

  bool get isFirstWider => _isFirstWider;

  set isFirstWider(bool value) {
    if (value == _isFirstWider) return;
    _isFirstWider = value;
    markNeedsLayout();
  }

  double get spacing => _spacing;

  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! FilledWrapSlot) {
      child.parentData = FilledWrapSlot();
    }
  }

  @override
  double computeMinIntrinsicHeight(double width) => _heightFor(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightFor(width);

  double _heightFor(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints.maxWidth, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() => size = constraints.constrain(
    _arrange(
      constraints.maxWidth,
      ChildLayoutHelper.layoutChild,
      place: (child, offset) =>
          (child.parentData as FilledWrapSlot?)?.offset = offset,
    ),
  );

  Size _arrange(
    double width,
    ChildLayouter layout, {
    void Function(RenderBox child, Offset offset)? place,
  }) {
    var top = 0.0;
    for (final line in _linesFor(width)) {
      if (top > 0) top += _spacing;
      var left = 0.0;
      var height = 0.0;
      for (final (child, childWidth) in _fill(line, width)) {
        final childSize = layout(
          child,
          BoxConstraints.tightFor(width: childWidth),
        );
        place?.call(child, Offset(left, top));
        left += childWidth + _spacing;
        height = max(height, childSize.height);
      }
      top += height;
    }
    return Size(width, top);
  }

  List<List<(RenderBox, double)>> _linesFor(double width) {
    final lines = <List<(RenderBox, double)>>[];
    var used = double.infinity;
    for (final child in getChildrenAsList()) {
      final natural = min(
        child.getMaxIntrinsicWidth(double.infinity).ceilToDouble(),
        width,
      );
      if (used + _spacing + natural > width) {
        lines.add([]);
        used = -_spacing;
      }
      lines.last.add((child, natural));
      used += _spacing + natural;
    }
    return lines;
  }

  List<(RenderBox, double)> _fill(
    List<(RenderBox, double)> line,
    double width,
  ) {
    final available = width - _spacing * (line.length - 1);
    final natural = line.fold<double>(0, (total, item) => total + item.$2);
    if (_isFirstWider && line.first.$1 == firstChild) {
      final (first, own) = line.first;
      return [(first, own + available - natural), ...line.skip(1)];
    }
    final equal = available / line.length;
    if (line.every((item) => item.$2 <= equal)) {
      return [for (final (child, _) in line) (child, equal)];
    }
    final extra = (available - natural) / line.length;
    return [for (final (child, own) in line) (child, own + extra)];
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
