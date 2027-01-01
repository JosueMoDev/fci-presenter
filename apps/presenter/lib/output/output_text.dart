import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/output_text_sizes.dart';
import 'package:presenter/output/text_shade.dart';

class OutputText extends StatelessWidget {
  const new({
    required this.fragment,
    this.theme = const ProjectionTheme(),
    this.textSize = OutputTextSize.normal,
    this.isShaded = false,
    super.key,
  });

  final Fragment fragment;
  final ProjectionTheme theme;
  final OutputTextSize textSize;
  final bool isShaded;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: LayoutBuilder(
      builder: (context, constraints) => _buildFor(constraints.biggest),
    ),
  );

  Widget _buildFor(Size screen) {
    final margin = EdgeInsets.symmetric(
      horizontal: screen.width * OutputStyle.marginFactor,
      vertical: screen.height * OutputStyle.marginFactor,
    );
    final isPoint = fragment.layout == FragmentLayout.point;
    final heading = isPoint ? fragment.citation ?? '' : '';
    final reference = [
      if (!isPoint) fragment.citation,
      fragment.attribution,
    ].nonNulls.join(' · ');
    final sizes = OutputTextSizes.largestThatFit(
      text: fragment.text,
      heading: heading,
      reference: reference,
      area: margin.deflateSize(screen),
      screenHeight: screen.height,
      theme: theme,
      textSize: textSize,
    );

    return Padding(
      padding: margin,
      child: Align(
        alignment: switch (theme.placement) {
          TextPlacement.center => Alignment.center,
          TextPlacement.justified => Alignment.centerLeft,
        },
        child: TextShade(
          isShown: isShaded,
          screenHeight: screen.height,
          child: Column(
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: switch (theme.placement) {
              TextPlacement.center => CrossAxisAlignment.center,
              TextPlacement.justified => CrossAxisAlignment.start,
            },
            children: [
              if (heading.isNotEmpty) ...[
                _line(heading, sizes.reference),
                SizedBox(
                  height: screen.height * OutputStyle.referenceGapFactor,
                ),
              ],
              _line(fragment.text, sizes.text),
              if (reference.isNotEmpty) ...[
                SizedBox(
                  height: screen.height * OutputStyle.referenceGapFactor,
                ),
                _line(reference, sizes.reference),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(String text, double fontSize) => RichText(
    text: TextSpan(text: text, style: OutputStyle.text(fontSize, theme)),
    textAlign: OutputStyle.alignOf(theme.placement),
    textDirection: TextDirection.ltr,
  );
}
