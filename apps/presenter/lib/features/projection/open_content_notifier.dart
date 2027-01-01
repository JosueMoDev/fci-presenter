import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

final NotifierProvider<OpenContentNotifier, ProjectableContent?>
openContentProvider = NotifierProvider(OpenContentNotifier.new);

class OpenContentNotifier extends Notifier<ProjectableContent?> {
  WorkspaceNotifier get _workspace => ref.read(workspaceProvider.notifier);

  @override
  ProjectableContent? build() =>
      ref.watch(workspaceProvider.select((workspace) => workspace.content));

  void open(ProjectableContent content) => _workspace.open(content);

  void close() => _workspace.close();
}
