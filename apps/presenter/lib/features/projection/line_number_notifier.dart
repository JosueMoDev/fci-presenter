import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

final NotifierProvider<LineNumberNotifier, int?> pendingLineNumberProvider =
    NotifierProvider(LineNumberNotifier.new);

class LineNumberNotifier extends Notifier<int?> {
  static const _expiration = Duration(seconds: 3);

  Timer? _timer;

  @override
  int? build() {
    ref
      ..watch(openContentProvider)
      ..onDispose(_cancelTimer);
    return null;
  }

  void addDigit(int digit) {
    final content = ref.read(openContentProvider);
    if (content == null) return;

    final number = (state ?? 0) * 10 + digit;
    final lineCount = content.fragments.length;
    if (number < 1 || number > lineCount) return;

    final canStartLargerNumber = number * 10 <= lineCount;
    if (canStartLargerNumber) {
      _wait(number);
    } else {
      _project(content, number);
    }
  }

  void confirm() {
    final content = ref.read(openContentProvider);
    final number = state;
    if (content == null || number == null) return;
    _project(content, number);
  }

  void discard() {
    _cancelTimer();
    state = null;
  }

  void _wait(int number) {
    _cancelTimer();
    state = number;
    _timer = Timer(_expiration, discard);
  }

  void _project(ProjectableContent content, int number) {
    discard();
    ref
        .read(projectionProvider.notifier)
        .project(content, content.fragments[number - 1]);
  }

  void _cancelTimer() => _timer?.cancel();
}
