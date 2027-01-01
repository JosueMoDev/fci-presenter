import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class DeviceIcon extends StatelessWidget {
  const new({required this.output, required this.isProjecting, super.key});

  static const double _side = 40;
  static const double _iconSize = 22;

  final Output output;
  final bool isProjecting;

  static LineIcons iconOf(Output output) => _styleOf(output).$1;

  static (LineIcons, String) _styleOf(Output output) => switch (output) {
    Output(device: OutputDevice.tablet) => (LineIcons.tablet, 'tablet'),
    Output(connection: OutputConnection.airPlay) => (
      LineIcons.television,
      'television',
    ),
    _ => (LineIcons.screen, 'monitor'),
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (icon, name) = _styleOf(output);
    return SizedBox.square(
      key: ValueKey('output-device-$name'),
      dimension: _side,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isProjecting ? palette.accentSurface : palette.panel,
          borderRadius: BorderRadius.circular(Spacing.controlRadius),
        ),
        child: Center(
          child: LineIcon(
            icon,
            size: _iconSize,
            color: isProjecting ? palette.accent : palette.mutedText,
          ),
        ),
      ),
    );
  }
}
