import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class AnnouncementIcon extends StatelessWidget {
  const new({super.key})
    : _icon = LineIcons.megaphone,
      _onDark = const Color(0xFF7CC4F5),
      _onLight = const Color(0xFF0B629C);

  const new offering({super.key})
    : _icon = LineIcons.coins,
      _onDark = const Color(0xFFF2C14E),
      _onLight = const Color(0xFF8A5A00);

  static const double _side = 32;
  static const double _surfaceOpacity = 0.18;

  final LineIcons _icon;
  final Color _onDark;
  final Color _onLight;

  @override
  Widget build(BuildContext context) {
    final color = switch (Theme.of(context).brightness) {
      Brightness.dark => _onDark,
      Brightness.light => _onLight,
    };
    return Container(
      width: _side,
      height: _side,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: _surfaceOpacity),
        borderRadius: BorderRadius.circular(Spacing.small),
      ),
      child: Center(child: LineIcon(_icon, size: 20, color: color)),
    );
  }
}
