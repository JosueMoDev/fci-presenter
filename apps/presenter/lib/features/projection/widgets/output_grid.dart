import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/widgets/output_card.dart';

class OutputGrid extends StatelessWidget {
  const new({required this.outputs, required this.openIds, super.key});

  static const double _minCardWidth = 300;

  final List<Output> outputs;
  final Set<String> openIds;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final fitsTwo =
          constraints.maxWidth >= _minCardWidth * 2 + Spacing.medium;
      final perRow = fitsTwo ? 2 : 1;
      return Column(
        spacing: Spacing.medium,
        children: [
          for (var start = 0; start < outputs.length; start += perRow)
            _row(outputs.skip(start).take(perRow).toList(), perRow),
        ],
      );
    },
  );

  Widget _row(List<Output> shown, int perRow) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.medium,
      children: [
        for (final output in shown)
          Expanded(
            child: OutputCard(
              output: output,
              isProjecting: openIds.contains(output.id),
            ),
          ),
        for (var empty = shown.length; empty < perRow; empty++) const Spacer(),
      ],
    ),
  );
}
