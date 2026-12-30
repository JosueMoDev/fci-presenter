import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';

class ConnectionIcon extends StatelessWidget {
  const new(this.connection, {super.key});

  static const double _size = 20;

  final OutputConnection connection;

  @override
  Widget build(BuildContext context) {
    final (icon, name) = switch (connection) {
      OutputConnection.cable => (LineIcons.cable, 'Cable'),
      OutputConnection.airPlay => (LineIcons.airPlay, 'AirPlay'),
      OutputConnection.sidecar => (LineIcons.sidecar, 'Sidecar'),
    };
    return Tooltip(
      message: name,
      excludeFromSemantics: true,
      child: Semantics(
        label: name,
        child: LineIcon(icon, size: _size),
      ),
    );
  }
}
