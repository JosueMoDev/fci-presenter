import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_style.dart';

class OutputPicture extends StatelessWidget {
  const new({required this.picture, super.key});

  final ui.Image picture;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ColoredBox(
      color: OutputStyle.black,
      child: SizedBox.expand(
        child: RawImage(image: picture, fit: BoxFit.contain),
      ),
    ),
  );
}
