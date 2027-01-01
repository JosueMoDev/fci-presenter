import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/workspace/workspace.dart';

final NotifierProvider<WorkspaceNotifier, Workspace> workspaceProvider =
    NotifierProvider(WorkspaceNotifier.new);

class WorkspaceNotifier extends Notifier<Workspace> {
  @override
  Workspace build() => const Workspace();

  void show(LibrarySection section) =>
      state = Workspace(section: section, opened: state.opened);

  void move(int step) {
    const sections = LibrarySection.values;
    show(sections[(state.section.index + step) % sections.length]);
  }

  void open(ProjectableContent content) => _keep({
    for (final MapEntry(key: section, value: shown) in state.opened.entries)
      section: shown.origin == content.origin ? content : shown,
    state.section: content,
  });

  void openChapter(
    ProjectableContent chapter, {
    required LibrarySection from,
    required bool isRevealed,
  }) {
    final isSearching =
        from == LibrarySection.bible &&
        !isRevealed &&
        state.opened[LibrarySection.bible] == null;
    _keep({
      for (final MapEntry(key: section, value: shown) in state.opened.entries)
        if (shown.origin.module != BibleChapter.module) section: shown,
      if (!isSearching) LibrarySection.bible: chapter,
      if (isRevealed) from: chapter,
    });
  }

  void close() => _keep({...state.opened}..remove(state.section));

  void closeWhere(bool Function(ContentOrigin origin) test) => _keep(
    {...state.opened}..removeWhere((_, content) => test(content.origin)),
  );

  void _keep(Map<LibrarySection, ProjectableContent> opened) =>
      state = Workspace(section: state.section, opened: opened);
}
