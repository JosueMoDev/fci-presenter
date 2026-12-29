import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/announcements/announcement_library.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/projection/widgets/outputs_panel.dart';
import 'package:presenter/features/songs/song_library.dart';

class LibraryPanel extends ConsumerStatefulWidget {
  const new({required this.searchFocus, super.key});

  final FocusNode searchFocus;

  @override
  ConsumerState<LibraryPanel> createState() => _LibraryPanelState();
}

class _LibraryPanelState extends ConsumerState<LibraryPanel> {
  LibrarySection _section = LibrarySection.songs;

  @override
  Widget build(BuildContext context) => PanelCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: Text(
            'Biblioteca',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const Divider(),
        for (final row in [
          [LibrarySection.songs, LibrarySection.bible],
          [LibrarySection.announcements, LibrarySection.outputs],
        ])
          Row(
            children: [
              for (final section in row) Expanded(child: _tab(section)),
            ],
          ),
        const Divider(),
        Expanded(
          child: switch (_section) {
            LibrarySection.outputs => const OutputsPanel(),
            LibrarySection.bible => const Center(
              child: Text('La Biblia llegará con su nuevo diseño'),
            ),
            LibrarySection.songs => SongLibrary(
              searchFocus: widget.searchFocus,
            ),
            LibrarySection.announcements => AnnouncementLibrary(
              searchFocus: widget.searchFocus,
            ),
          },
        ),
      ],
    ),
  );

  Widget _tab(LibrarySection section) {
    final isSelected = section == _section;
    final color = isSelected ? AppColors.accent : AppColors.mutedText;
    return InkWell(
      key: ValueKey('section-${section.name}'),
      onTap: () => setState(() => _section = section),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: Spacing.medium),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 2,
              color: isSelected ? AppColors.accent : Colors.transparent,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Spacing.small,
          children: [
            Icon(section.icon, size: 20, color: color),
            Flexible(
              child: Text(
                section.label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
