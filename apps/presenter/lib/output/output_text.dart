import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/output_text_sizes.dart';

class OutputText extends StatelessWidget {
  const new({required this.fragment, super.key});

  final Fragment fragment;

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
    final reference = [
      fragment.citation,
      fragment.attribution,
    ].nonNulls.join(' · ');
    final sizes = OutputTextSizes.largestThatFit(
      text: fragment.text,
      reference: reference,
      area: margin.deflateSize(screen),
      screenHeight: screen.height,
    );

    return Padding(
      padding: margin,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _line(fragment.text, sizes.text),
          if (reference.isNotEmpty) _line(reference, sizes.reference),
        ],
      ),
    );
  }

  Widget _line(String text, double fontSize) => RichText(
    text: TextSpan(text: text, style: OutputStyle.text(fontSize)),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  );
}
