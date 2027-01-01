import 'package:core/core.dart';
import 'package:presenter/features/library/library_section.dart';

class Workspace {
  const new({this.section = LibrarySection.service, this.opened = const {}});

  final LibrarySection section;
  final Map<LibrarySection, ProjectableContent> opened;

  ProjectableContent? get content => opened[section];
}
