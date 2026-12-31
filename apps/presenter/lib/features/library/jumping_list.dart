import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/spacing.dart';

class JumpingList extends StatelessWidget {
  const new({
    required this.controller,
    required this.firstRow,
    required this.children,
    super.key,
  });

  static const Key _centerKey = ValueKey('first-row');
  static const double _padding = Spacing.small;

  final ScrollController controller;
  final int firstRow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final before = min(firstRow, max(0, children.length - 1));
    return CustomScrollView(
      controller: controller,
      center: _centerKey,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            _padding,
            before == 0 ? 0 : _padding,
            _padding,
            0,
          ),
          sliver: SliverList.builder(
            itemCount: before,
            itemBuilder: (_, index) => children[before - 1 - index],
          ),
        ),
        SliverPadding(
          key: _centerKey,
          padding: EdgeInsets.fromLTRB(
            _padding,
            before == 0 ? _padding : 0,
            _padding,
            _padding,
          ),
          sliver: SliverList.builder(
            itemCount: children.length - before,
            itemBuilder: (_, index) => children[before + index],
          ),
        ),
      ],
    );
  }
}
