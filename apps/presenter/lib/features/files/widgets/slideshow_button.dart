import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';

class SlideshowButton extends StatelessWidget {
  const new({
    required this.isRunning,
    required this.onPressed,
    this.detail = '(Espacio)',
    this.iconSize,
    super.key,
  });

  final bool isRunning;
  final VoidCallback onPressed;
  final String detail;
  final double? iconSize;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: isRunning
        ? 'Pausar las imágenes $detail'
        : 'Seguir con las imágenes $detail',
    padding: EdgeInsets.zero,
    onPressed: onPressed,
    icon: LineIcon(
      isRunning ? LineIcons.pause : LineIcons.play,
      size: iconSize,
    ),
  );
}
