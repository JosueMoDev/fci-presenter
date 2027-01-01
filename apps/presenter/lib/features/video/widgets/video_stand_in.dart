import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/output_style.dart';

class VideoStandIn extends StatelessWidget {
  const new({super.key});

  static const double _iconSize = 40;

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: OutputStyle.black,
    child: SizedBox.expand(
      child: Center(
        child: LineIcon(
          LineIcons.film,
          size: _iconSize,
          color: Color(0xFFFFFFFF),
        ),
      ),
    ),
  );
}
