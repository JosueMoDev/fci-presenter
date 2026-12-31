import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/widgets/device_icon.dart';

class TargetOption extends StatelessWidget {
  new({
    required this.output,
    required this.isChosen,
    required this.onChoose,
    this.isTurningOn = false,
  }) : super(key: ValueKey('target-${output?.id ?? 'all'}'));

  static const double _iconSize = 22;

  final Output? output;
  final bool isChosen;
  final VoidCallback onChoose;
  final bool isTurningOn;

  String get _label => switch (output) {
    null => 'Todas las pantallas',
    Output(:final name, hasOperator: true) when isTurningOn =>
      '$name · ventana pequeña',
    Output(:final name) => name,
  };

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      selected: isChosen,
      inMutuallyExclusiveGroup: true,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, Spacing.tallControlHeight),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          backgroundColor: isChosen
              ? context.palette.accentSurface
              : context.palette.raised,
          foregroundColor: context.palette.text,
          side: BorderSide(
            color: isChosen ? context.palette.accent : context.palette.border,
            width: isChosen ? 2 : 1,
          ),
        ),
        onPressed: onChoose,
        child: Row(
          spacing: Spacing.small,
          children: [
            LineIcon(switch (output) {
              null => LineIcons.live,
              final output => DeviceIcon.iconOf(output),
            }, size: _iconSize),
            Expanded(child: Text(_label)),
            if (isChosen)
              LineIcon(
                LineIcons.check,
                size: _iconSize,
                color: context.palette.accent,
              ),
          ],
        ),
      ),
    ),
  );
}
