import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/output_background.dart';
import 'package:presenter/output/output_text.dart';

class OutputView extends StatelessWidget {
  const new({
    required this.state,
    this.background = OutputBackgroundStyle.purple,
    this.theme = const ProjectionTheme(),
    super.key,
  });

  final ProjectionState state;
  final OutputBackgroundStyle background;
  final ProjectionTheme theme;

  @override
  Widget build(BuildContext context) => switch (state.mode) {
    ProjectionMode.black => const ColoredBox(
      color: OutputStyle.black,
      child: SizedBox.expand(),
    ),
    ProjectionMode.textHidden => OutputBackground(style: background),
    ProjectionMode.normal => Stack(
      alignment: Alignment.center,
      fit: StackFit.expand,
      children: [
        OutputBackground(style: background),
        if (state.liveFragment case final fragment?)
          OutputText(fragment: fragment, theme: theme),
      ],
    ),
  };
}
