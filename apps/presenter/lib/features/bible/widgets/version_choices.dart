import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/spacing.dart';

class VersionChoices extends StatelessWidget {
  const new({
    required this.versions,
    required this.current,
    required this.onChoose,
    super.key,
  });

  final List<BibleVersion> versions;
  final BibleVersion? current;
  final ValueChanged<BibleVersion> onChoose;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Spacing.small,
    runSpacing: Spacing.small,
    children: [
      for (final version in versions)
        Tooltip(
          message: version.title,
          child: ChoiceButton(
            key: ValueKey('version-${version.id}'),
            label: version.abbreviation,
            isSelected: version == current,
            onPressed: () => onChoose(version),
          ),
        ),
    ],
  );
}
