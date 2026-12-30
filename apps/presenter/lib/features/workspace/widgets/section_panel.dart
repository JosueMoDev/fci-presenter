import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/features/announcements/announcement_library.dart';
import 'package:presenter/features/bible/bible_library.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/widgets/content_panel.dart';
import 'package:presenter/features/projection/widgets/outputs_panel.dart';
import 'package:presenter/features/service_plan/widgets/service_plan_panel.dart';
import 'package:presenter/features/settings/widgets/settings_panel.dart';
import 'package:presenter/features/songs/song_library.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

class SectionPanel extends ConsumerWidget {
  const new({required this.searchFocus, super.key});

  final FocusNode searchFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(
      workspaceProvider.select((workspace) => workspace.section),
    );
    final content = ref.watch(openContentProvider);
    if (section == LibrarySection.service && content == null) {
      return const Align(
        alignment: Alignment.topCenter,
        child: PanelCard(child: ServicePlanPanel()),
      );
    }
    return PanelCard(
      child: content != null && section != LibrarySection.bible
          ? ContentPanel(content: content)
          : switch (section) {
              LibrarySection.songs => SongLibrary(searchFocus: searchFocus),
              LibrarySection.bible => BibleLibrary(searchFocus: searchFocus),
              LibrarySection.announcements => AnnouncementLibrary(
                searchFocus: searchFocus,
              ),
              LibrarySection.service => const ServicePlanPanel(),
              LibrarySection.outputs => const OutputsPanel(),
              LibrarySection.settings => const SettingsPanel(),
            },
    );
  }
}
