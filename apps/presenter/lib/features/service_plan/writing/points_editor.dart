import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/writing/points_writing.dart';
import 'package:presenter/features/service_plan/writing/writing_toolbar.dart';
import 'package:presenter/features/service_plan/writing/written_line.dart';

class PointsEditor extends StatelessWidget {
  const new({required this.writing, required this.onLeave, super.key});

  static const double _height = 396;
  static const double _radius = 12;

  final PointsWriting writing;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => TextFieldTapRegion(
    child: Container(
      height: _height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.palette.background,
        borderRadius: BorderRadius.circular(_radius),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: context.palette.fieldBorder),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WritingToolbar(writing: writing),
            const Divider(),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: writing.focusActive,
                child: SingleChildScrollView(
                  primary: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: Spacing.medium - 2,
                  ),
                  child: Column(
                    children: [
                      for (final (index, line) in writing.lines.indexed)
                        WrittenLineField(
                          key: ValueKey(line.id),
                          writing: writing,
                          index: index,
                          onLeave: onLeave,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
