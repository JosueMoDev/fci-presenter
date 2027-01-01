import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/song_backgrounds/song_background_kind.dart';

class SongBackgroundSwitch extends StatelessWidget {
  const new({required this.selected, required this.onSelect, super.key});

  static const double _inset = 3;

  final SongBackgroundKind selected;
  final ValueChanged<SongBackgroundKind> onSelect;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.palette.background,
      borderRadius: BorderRadius.circular(Spacing.controlRadius + _inset),
    ),
    child: Padding(
      padding: const EdgeInsets.all(_inset),
      child: Row(
        children: [
          for (final kind in SongBackgroundKind.values)
            Expanded(child: _option(context, kind)),
        ],
      ),
    ),
  );

  Widget _option(BuildContext context, SongBackgroundKind kind) {
    final palette = context.palette;
    final isSelected = kind == selected;
    return MergeSemantics(
      child: Semantics(
        selected: isSelected,
        inMutuallyExclusiveGroup: true,
        child: TextButton(
          key: ValueKey('song-background-${kind.name}'),
          style: TextButton.styleFrom(
            minimumSize: const Size.square(Spacing.controlHeight),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Spacing.controlRadius),
            ),
            backgroundColor: isSelected ? palette.accentSurface : null,
            foregroundColor: isSelected ? palette.accent : palette.mutedText,
          ),
          onPressed: () => onSelect(kind),
          child: Text(kind.label),
        ),
      ),
    );
  }
}
