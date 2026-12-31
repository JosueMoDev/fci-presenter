import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

enum ClockLabels { all, selected, none }

class ClockKindSelector extends StatelessWidget {
  const new({
    required this.selected,
    required this.onSelect,
    required this.labels,
    super.key,
  });

  static const double _inset = 3;

  final ClockKind selected;
  final ValueChanged<ClockKind>? onSelect;
  final ClockLabels labels;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.palette.background,
      borderRadius: BorderRadius.circular(Spacing.controlRadius + _inset),
    ),
    child: Padding(
      padding: const EdgeInsets.all(_inset),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _option(context, ClockKind.timer, 'Temporizador'),
          _option(context, ClockKind.stopwatch, 'Cronómetro'),
        ],
      ),
    ),
  );

  Widget _option(BuildContext context, ClockKind kind, String label) {
    final palette = context.palette;
    final isSelected = kind == selected;
    final onSelect = this.onSelect;
    final hasLabel = switch (labels) {
      ClockLabels.all => true,
      ClockLabels.selected => isSelected,
      ClockLabels.none => false,
    };
    final color = isSelected ? palette.accent : palette.mutedText;
    final button = TextButton(
      key: ValueKey('clock-${kind.name}'),
      style: TextButton.styleFrom(
        minimumSize: const Size.square(Spacing.controlHeight),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Spacing.controlRadius),
        ),
        backgroundColor: isSelected ? palette.accentSurface : null,
        foregroundColor: color,
        disabledForegroundColor: isSelected
            ? color
            : color.withValues(alpha: 0.5),
      ),
      onPressed: onSelect == null ? null : () => onSelect(kind),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          LineIcon(switch (kind) {
            ClockKind.timer => LineIcons.hourglass,
            ClockKind.stopwatch => LineIcons.stopwatch,
          }, size: 18),
          if (hasLabel) Text(label),
        ],
      ),
    );
    return MergeSemantics(
      child: Semantics(
        selected: isSelected,
        inMutuallyExclusiveGroup: true,
        child: hasLabel ? button : Tooltip(message: label, child: button),
      ),
    );
  }
}
