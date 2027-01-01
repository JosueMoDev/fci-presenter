import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/passage_selection.dart';

class PassageFooter extends StatelessWidget {
  const new({
    required this.selection,
    required this.confirmLabel,
    required this.onConfirm,
    super.key,
  });

  final PassageSelection selection;
  final String confirmLabel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final label = selection.label;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.large),
      child: Row(
        spacing: Spacing.medium,
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: label == null
                  ? Text(
                      'Ningún versículo elegido',
                      style: TextStyle(color: context.palette.mutedText),
                    )
                  : Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
            ),
          ),
          FilledButton(
            key: const ValueKey('passage-confirm'),
            onPressed: label == null ? null : onConfirm,
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }
}
