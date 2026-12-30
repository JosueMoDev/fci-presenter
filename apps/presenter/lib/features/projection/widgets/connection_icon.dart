import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class ConnectionIcon extends StatelessWidget {
  const new(this.connection, {required this.style, super.key});

  static const double _size = 18;

  final OutputConnection connection;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final (icon, name) = switch (connection) {
      OutputConnection.cable => (LineIcons.cable, 'Cable'),
      OutputConnection.airPlay => (LineIcons.airPlay, 'AirPlay'),
      OutputConnection.sidecar => (LineIcons.sidecar, 'Sidecar'),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Spacing.small,
      children: [
        LineIcon(icon, size: _size),
        Text(name, style: style),
      ],
    );
  }
}
