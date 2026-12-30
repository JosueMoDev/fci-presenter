import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';

class FolderRoute extends StatelessWidget {
  const new({required this.from, required this.to, super.key});

  static const double _padding = 15;
  static const double _lineHeight = 20;
  static const double _dotSize = 10;
  static const double _dotBorder = 2;
  static const double _stopGap = 14;
  static const double _labelWidth = 34;

  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.background,
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          children: [
            _stop(
              palette,
              label: 'De',
              path: from,
              pathStyle: TextStyle(color: palette.mutedText),
              dot: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: palette.mutedText, width: _dotBorder),
              ),
              isLast: false,
            ),
            _stop(
              palette,
              label: 'A',
              path: to,
              pathStyle: TextStyle(
                color: palette.text,
                fontWeight: FontWeight.w500,
              ),
              dot: BoxDecoration(shape: BoxShape.circle, color: palette.accent),
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _stop(
    AppPalette palette, {
    required String label,
    required String path,
    required TextStyle pathStyle,
    required BoxDecoration dot,
    required bool isLast,
  }) => DefaultTextStyle.merge(
    style: const TextStyle(fontSize: 14, height: _lineHeight / 14),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              SizedBox(
                height: _lineHeight,
                child: Center(
                  child: SizedBox.square(
                    dimension: _dotSize,
                    child: DecoratedBox(decoration: dot),
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: VerticalDivider(
                    width: _dotSize,
                    thickness: _dotBorder,
                    color: palette.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: _padding),
          SizedBox(
            width: _labelWidth,
            child: Text(label, style: TextStyle(color: palette.mutedText)),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : _stopGap),
              child: Text(path, style: pathStyle),
            ),
          ),
        ],
      ),
    ),
  );
}
