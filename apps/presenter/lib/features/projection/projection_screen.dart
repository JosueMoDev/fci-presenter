import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/book_picker.dart';
import 'package:presenter/features/bible/widgets/verse_shortcuts.dart';
import 'package:presenter/features/bible/widgets/version_shortcuts.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/projection/widgets/live_panel.dart';
import 'package:presenter/features/projection/widgets/projection_shortcuts.dart';
import 'package:presenter/features/projection/widgets/screen_shortcuts.dart';
import 'package:presenter/features/service_plan/choose_passage.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/service_step_notifier.dart';
import 'package:presenter/features/themes/widgets/background_picker.dart';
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
  static const double _stackedPanelShare = 0.5;

  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      servicePlanProvider.select((service) => service.hasFailed),
      (_, hasFailed) => _warnAboutService(hasFailed: hasFailed),
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _search,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _search,
        const SingleActivator(LogicalKeyboardKey.keyL, meta: true): _openBooks,
        const SingleActivator(LogicalKeyboardKey.keyL, control: true):
            _openBooks,
      },
      child: SectionShortcuts(
        child: ScreenShortcuts(
          child: VersionShortcuts(
            child: VerseShortcuts(
              child: Scaffold(
                body: ProjectionShortcuts(
                  child: Padding(
                    padding: const EdgeInsets.all(Spacing.medium),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: Spacing.medium,
                      children: [
                        const SectionTabs(),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (_, constraints) =>
                                constraints.maxWidth >= _minWidthSideBySide
                                ? _sideBySide(constraints.maxWidth)
                                : _stacked(constraints.maxHeight),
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
      Expanded(child: SectionPanel(searchFocus: _searchFocus)),
    ],
  );

  Widget _stacked(double height) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.medium,
    children: [
      ConstrainedBox(
        constraints: BoxConstraints(maxHeight: height * _stackedPanelShare),
        child: const _Preview(),
      ),
      Expanded(child: SectionPanel(searchFocus: _searchFocus)),
    ],
  );

  void _search() {
    final workspace = ref.read(workspaceProvider);
    switch (workspace.section) {
      case LibrarySection.service || LibrarySection.settings:
        return;
      case LibrarySection.songs || LibrarySection.announcements:
        if (workspace.content != null) {
          ref.read(workspaceProvider.notifier).close();
        }
      case LibrarySection.bible:
        break;
    }
    _searchFocus.requestFocus();
  }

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
  const new();

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: Spacing.medium,
      children: [
        Flexible(child: LivePanel()),
        BackgroundPicker(),
      ],
    ),
  );
}
