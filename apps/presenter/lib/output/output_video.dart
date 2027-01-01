import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/video_clip.dart';

class OutputVideo extends StatelessWidget {
  const new({required this.clip, super.key});

  final VideoClip clip;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ColoredBox(
      color: OutputStyle.black,
      child: SizedBox.expand(
        child: Center(
          child: AspectRatio(
            aspectRatio: clip.aspectRatio,
            child: clip.buildView(),
          ),
        ),
      ),
    ),
  );
}
