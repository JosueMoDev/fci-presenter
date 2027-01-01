import 'dart:math';

import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/fitted_height.dart';
import 'package:presenter/features/projection/widgets/output_card.dart';

class OutputGrid extends StatelessWidget {
  const new({
    required this.outputs,
    required this.openIds,
    required this.availableHeight,
    super.key,
  });

  static const double _minCardWidth = 260;
  static const double _gap = 12;
  static const _minPerRow = 2;
  static const _maxPerRow = 4;

  final List<Output> outputs;
  final Set<String> openIds;
  final double availableHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, constraints) {
      final fitting = (constraints.maxWidth + _gap) ~/ (_minCardWidth + _gap);
      final perRow = min(fitting.clamp(_minPerRow, _maxPerRow), outputs.length);
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          for (var start = 0; start < outputs.length; start += perRow)
            _row(
              outputs.skip(start).take(perRow).toList(),
              perRow,
              isWide: constraints.maxWidth / perRow >= OutputCard.minWideWidth,
            ),
        ],
      );
    },
  );

  Widget _row(List<Output> shown, int perRow, {required bool isWide}) =>
      FittedHeight(
        available: availableHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [
            for (final output in shown)
              Expanded(
                child: OutputCard(
                  output: output,
                  isProjecting: openIds.contains(output.id),
                  isWide: isWide,
                ),
              ),
            for (var empty = shown.length; empty < perRow; empty++)
              const Spacer(),
          ],
        ),
      );
}
