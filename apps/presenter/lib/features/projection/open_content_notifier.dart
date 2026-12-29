import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/projection/sample_providers.dart';

final NotifierProvider<OpenContentNotifier, ProjectableContent?>
openContentProvider = NotifierProvider(OpenContentNotifier.new);

class OpenContentNotifier extends Notifier<ProjectableContent?> {
  @override
  ProjectableContent? build() =>
      ref.watch(availableContentsProvider).firstOrNull;

  void open(ProjectableContent content) {
    if (content == state) return;
    state = content;
  }
}
