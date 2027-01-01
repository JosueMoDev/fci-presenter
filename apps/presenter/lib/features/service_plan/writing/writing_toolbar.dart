import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/writing/points_writing.dart';

class WritingToolbar extends StatelessWidget {
  const new({required this.writing, super.key});

  static const double _height = 50;
  static const double _side = 36;

  final PointsWriting writing;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: _height),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    color: context.palette.raised,
    child: Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _format(
          context,
          TextFormat.bold,
          'Negrita',
          const TextStyle(fontWeight: FontWeight.w700),
        ),
        _format(
          context,
          TextFormat.italic,
          'Cursiva',
          const TextStyle(fontStyle: FontStyle.italic),
        ),
        _format(
          context,
          TextFormat.highlight,
          'Resaltar',
          const TextStyle(
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
            decorationColor: OutputStyle.warmLine,
            decorationThickness: 3,
          ),
        ),
        _divider(context),
        _subpoint(context),
        _divider(context),
        _move(context, 'Subir', LineIcons.arrowUp, -1),
        _move(context, 'Bajar', LineIcons.arrowDown, 1),
      ],
    ),
  );

  Widget _format(
    BuildContext context,
    TextFormat format,
    String tooltip,
    TextStyle style,
  ) {
    final isOn = writing.formats.contains(format);
    return IconButton(
      tooltip: tooltip,
      isSelected: isOn,
      style: _style(context, isOn: isOn),
      onPressed: () => writing.toggle(format),
      icon: ExcludeSemantics(
        child: Text(switch (format) {
          TextFormat.bold => 'B',
          TextFormat.italic => 'I',
          TextFormat.highlight => 'A',
        }, style: style.copyWith(fontSize: 17, color: context.palette.text)),
      ),
    );
  }

  Widget _move(
    BuildContext context,
    String tooltip,
    LineIcons icon,
    int step,
  ) => IconButton(
    tooltip: tooltip,
    style: _style(context, isOn: false),
    onPressed: () => writing.move(step),
    icon: LineIcon(icon, size: 18),
  );

  Widget _subpoint(BuildContext context) {
    final isOn = writing.isSubpoint;
    return Semantics(
      selected: isOn,
      child: TextButton.icon(
        key: const ValueKey('toggle-subpoint'),
        style: TextButton.styleFrom(
          minimumSize: const Size(0, _side),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          foregroundColor: context.palette.text,
          backgroundColor: isOn ? context.palette.accentSurface : null,
          textStyle: Theme.of(context).textTheme.labelLarge
              ?.copyWith(fontSize: 14, fontWeight: FontWeight.w400),
        ),
        onPressed: writing.canBeSubpoint ? writing.toggleSubpoint : null,
        icon: const LineIcon(LineIcons.indent, size: 18),
        label: const Text('Subpunto'),
      ),
    );
  }

  Widget _divider(BuildContext context) =>
      Container(width: 1, height: 22, color: context.palette.border);

  ButtonStyle _style(BuildContext context, {required bool isOn}) =>
      IconButton.styleFrom(
        fixedSize: const Size.square(_side),
        minimumSize: const Size.square(_side),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: context.palette.text,
        backgroundColor: isOn ? context.palette.accentSurface : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Spacing.small),
        ),
      );
}
