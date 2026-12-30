import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_count_label.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/spacing.dart';

class LinePreview extends StatelessWidget {
  const new({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, value, _) {
      final lines = projectableLines(value.text);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.small,
        children: [
          Overline('Así se proyectará · ${lineCountLabel(lines.length)}'),
          Expanded(
            child: ListView.separated(
              primary: false,
              itemCount: lines.length,
              separatorBuilder: (_, _) => const SizedBox(height: Spacing.small),
              itemBuilder: (_, index) => Container(
                key: ValueKey('preview-line-${index + 1}'),
                padding: const EdgeInsets.all(Spacing.medium),
                decoration: BoxDecoration(
                  color: context.palette.background,
                  border: Border.all(color: context.palette.border),
                  borderRadius: BorderRadius.circular(Spacing.controlRadius),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Spacing.medium,
                  children: [
                    Text(
                      '${index + 1}',
                      style: TextStyle(color: context.palette.accent),
                    ),
                    Expanded(child: Text(lines[index])),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
