import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/command_activators.dart';
import 'package:presenter/design_system/focus_arrows.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/design_system/reading_position.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/book_picker.dart';
import 'package:presenter/features/bible/widgets/verse_shortcuts.dart';
import 'package:presenter/features/bible/widgets/version_shortcuts.dart';
import 'package:presenter/features/clock/widgets/clock_card.dart';
import 'package:presenter/features/files/file_import_notifier.dart';
import 'package:presenter/features/help/keyboard_help.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/marking/mark_notifier.dart';
import 'package:presenter/features/marking/mark_shortcuts.dart';
import 'package:presenter/features/projection/widgets/live_panel.dart';
import 'package:presenter/features/projection/widgets/projection_shortcuts.dart';
import 'package:presenter/features/projection/widgets/screen_shortcuts.dart';
import 'package:presenter/features/service_plan/choose_passage.dart';
import 'package:presenter/features/service_plan/live_sermon.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/service_step_notifier.dart';
import 'package:presenter/features/songs/song_editor.dart';
import 'package:presenter/features/themes/widgets/background_picker.dart';
import 'package:presenter/features/video/video_notifier.dart';
import 'package:presenter/features/video/widgets/unplayable_video_dialog.dart';
import 'package:presenter/features/workspace/widgets/section_panel.dart';
import 'package:presenter/features/workspace/widgets/section_shortcuts.dart';
import 'package:presenter/features/workspace/widgets/section_tabs.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

class ProjectionScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ProjectionScreen> createState() => _ProjectionScreenState();
}

class _ProjectionScreenState extends ConsumerState<ProjectionScreen> {
  static const double _panelBase = 560;
  static const double _contentBase = 620;
  static const double _minWidthSideBySide =
      _panelBase + _contentBase + Spacing.medium;
  static const double _minWidthSplit = 1000;
  static const double _stackedPanelShare = 0.6;
  static const double _tallPanelShare = 0.7;

  final _searchFocus = FocusNode();
  final Map<LibrarySection, FocusNode> _tabFocus = {
    for (final section in LibrarySection.values) section: FocusNode(),
  };

  @override
  void dispose() {
    _searchFocus.dispose();
    for (final node in _tabFocus.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(livePointsFollowerProvider, (_, _) {})
      ..listen(
        servicePlanProvider.select((service) => service.hasFailed),
        (_, hasFailed) => _warnAboutService(hasFailed: hasFailed),
      )
      ..listen(
        fileImportProvider.select((files) => files.unplayable.firstOrNull),
        (_, video) {
          if (video != null) unawaited(askAboutVideo(context, ref, video));
        },
      );
    return CallbackShortcuts(
      bindings: {
        for (final MapEntry(:key, value: action) in {
          LogicalKeyboardKey.keyK: _search,
          LogicalKeyboardKey.keyL: _openBooks,
          LogicalKeyboardKey.keyN: _create,
          LogicalKeyboardKey.keyP: _projectTo,
        }.entries)
          for (final activator in commandActivators(key)) activator: action,
        const SingleActivator(LogicalKeyboardKey.f1, includeRepeats: false):
            _showHelp,
      },
      child: SectionShortcuts(
        child: ScreenShortcuts(
          child: VersionShortcuts(
            child: VerseShortcuts(
              child: MarkShortcuts(
                child: FocusArrows(
                  onStart: _focusTab,
                  child: Scaffold(
                    body: ProjectionShortcuts(
                      child: Padding(
                        padding: const EdgeInsets.all(Spacing.medium),
                        child: FocusTraversalGroup(
                          policy: OrderedTraversalPolicy(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: Spacing.medium,
                            children: [
                              ReadingPosition(
                                1,
                                child: SectionTabs(focusNodes: _tabFocus),
                              ),
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (_, constraints) =>
                                      constraints.maxWidth >=
                                          _minWidthSideBySide
                                      ? _sideBySide(constraints.maxWidth)
                                      : _stacked(constraints.biggest),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sideBySide(double width) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.medium,
    children: [
      SizedBox(
        width: _panelBase + (width - _minWidthSideBySide) / 2,
        child: const _Preview(),
      ),
      Expanded(child: _content()),
    ],
  );

  Widget _stacked(Size area) {
    final isSplit = area.width >= _minWidthSplit;
    final hasVideo = ref.watch(
      videoProvider.select((video) => video.clip != null),
    );
    final share = isSplit || hasVideo ? _tallPanelShare : _stackedPanelShare;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.medium,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: area.height * share),
          child: _Preview(isSplit: isSplit),
        ),
        Expanded(child: _content()),
      ],
    );
  }

  Widget _content() =>
      ReadingPosition(2, child: SectionPanel(searchFocus: _searchFocus));

  void _focusTab() =>
      _tabFocus[ref.read(workspaceProvider).section]?.requestFocus();

  void _search() {
    KeyboardState.focusedControl?.unfocus();
    final workspace = ref.read(workspaceProvider);
    switch (workspace.section) {
      case LibrarySection.settings:
        return;
      case LibrarySection.service:
        if (workspace.content != null) {
          ref.read(workspaceProvider.notifier).close();
        }
        if (ref.read(serviceStepProvider) == ServiceStep.reading) {
          unawaited(_openBooks());
          return;
        }
      case LibrarySection.songs:
        if (workspace.content != null) {
          ref.read(workspaceProvider.notifier).close();
        }
      case LibrarySection.bible:
        break;
    }
    _searchFocus.requestFocus();
  }

  void _create() => switch (ref.read(workspaceProvider).section) {
    LibrarySection.songs => unawaited(showSongEditor(context)),
    LibrarySection.bible ||
    LibrarySection.service ||
    LibrarySection.settings => null,
  };

  void _projectTo() =>
      ref.read(markProvider.notifier).marked?.onProjectTo?.call();

  void _showHelp() =>
      unawaited(showKeyboardHelp(context, ref.read(workspaceProvider).section));

  Future<void> _openBooks() async {
    final workspace = ref.read(workspaceProvider);
    final isArranging =
        workspace.section == LibrarySection.service &&
        workspace.content == null;
    final choosing = isArranging
        ? choosePassageFor(context, ref.read(serviceStepProvider))
        : null;
    if (choosing != null) {
      await choosing;
      return;
    }
    ref.read(workspaceProvider.notifier).show(LibrarySection.bible);
    await ref.read(bibleProvider.notifier).ready;
    if (!mounted || ref.read(bibleProvider).books.isEmpty) return;
    final isStillHere =
        ref.read(workspaceProvider).section == LibrarySection.bible &&
        (ModalRoute.of(context)?.isCurrent ?? false);
    if (isStillHere) await showBookPicker(context);
  }

  void _warnAboutService({required bool hasFailed}) {
    final section = ref.read(workspaceProvider).section;
    if (!hasFailed || section == LibrarySection.service) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No se pudo guardar Mi servicio.')),
    );
  }
}

class _Preview extends StatelessWidget {
  const new({this.isSplit = false});

  static const double _minTallHeight = 560;
  static const _liveShare = 6;
  static const _toolsShare = 5;

  final bool isSplit;

  @override
  Widget build(BuildContext context) =>
      ReadingPosition(3, child: isSplit ? _split() : _column());

  Widget _split() => const Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Spacing.medium,
    children: [
      Expanded(flex: _liveShare, child: LivePanel()),
      Expanded(
        flex: _toolsShare,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: Spacing.medium,
          children: [BackgroundPicker(), ClockCard()],
        ),
      ),
    ],
  );

  Widget _column() => LayoutBuilder(
    builder: (_, constraints) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: Spacing.medium,
      children: [
        const Flexible(child: LivePanel()),
        const BackgroundPicker(),
        ClockCard(isCompact: constraints.maxHeight < _minTallHeight),
      ],
    ),
  );
}
