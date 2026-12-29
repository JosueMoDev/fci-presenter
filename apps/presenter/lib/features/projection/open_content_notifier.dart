import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final NotifierProvider<OpenContentNotifier, ProjectableContent?>
openContentProvider = NotifierProvider(OpenContentNotifier.new);

class OpenContentNotifier extends Notifier<ProjectableContent?> {
  @override
  ProjectableContent? build() => null;

  void open(ProjectableContent content) {
    if (content == state) return;
    state = content;
  }

  void close() => state = null;
}
