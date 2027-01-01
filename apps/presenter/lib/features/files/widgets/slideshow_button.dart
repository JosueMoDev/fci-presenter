import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';

class SlideshowButton extends StatelessWidget {
  const new({
    required this.isRunning,
    required this.origin,
    required this.onPressed,
    this.detail = '(Espacio)',
    this.iconSize,
    super.key,
  });

  final bool isRunning;
  final ContentOrigin? origin;
  final VoidCallback onPressed;
  final String detail;
  final double? iconSize;

  String get _subject =>
      origin == Visitors.origin ? 'los textos' : 'las imágenes';

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: isRunning
        ? 'Pausar $_subject $detail'
        : 'Seguir con $_subject $detail',
    padding: EdgeInsets.zero,
    onPressed: onPressed,
    icon: LineIcon(
      isRunning ? LineIcons.pause : LineIcons.play,
      size: iconSize,
    ),
  );
}
