import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class FittedHeight extends SingleChildRenderObjectWidget {
  const new({required this.available, required super.child, super.key});

  final double available;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderFittedHeight(available);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderFittedHeight renderObject,
  ) => renderObject.available = available;
}

class RenderFittedHeight extends RenderProxyBox {
  new(this._available);

  double _available;

  double get available => _available;

  set available(double value) {
    if (value == _available) return;
    _available = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final width = constraints.maxWidth;
    final whole = child.getMaxIntrinsicHeight(width);
    final least = child.getMinIntrinsicHeight(width);
    final height = available >= whole
        ? whole
        : available <= least
        ? least
        : available;
    child.layout(
      BoxConstraints.tightFor(width: width, height: height),
      parentUsesSize: true,
    );
    size = constraints.constrain(child.size);
  }
}

class ShrinkableHeight extends SingleChildRenderObjectWidget {
  const new({required this.least, required super.child, super.key});

  final double least;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderShrinkableHeight(least);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderShrinkableHeight renderObject,
  ) => renderObject.least = least;
}

class RenderShrinkableHeight extends RenderProxyBox {
  new(this._least);

  double _least;

  double get least => _least;

  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicHeight(double width) => least;
}
