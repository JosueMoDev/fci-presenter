import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_backgrounds.dart';

class OutputBackground extends StatelessWidget {
  const new({this.style = OutputBackgroundStyle.purple, this.image, super.key});

  final OutputBackgroundStyle style;
  final ui.Image? image;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: image == null
        ? DecoratedBox(
            decoration: BoxDecoration(gradient: style.gradient),
            child: const SizedBox.expand(),
          )
        : SizedBox.expand(
            child: RawImage(image: image, fit: BoxFit.cover),
          ),
  );
}
