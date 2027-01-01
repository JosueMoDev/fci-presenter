import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/bible/verse_focus_notifier.dart';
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
    final lastNumber = _numberOf(content, content.fragments.length - 1);
    if (number < 1 || number > lastNumber) return;

    final canStartLargerNumber = number * 10 <= lastNumber;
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
    final index = content.fragments.lastIndexWhere(
      (fragment) =>
          _numberOf(content, content.fragments.indexOf(fragment)) <= number,
    );
    if (index < 0) return;
    if (content.origin.module == BibleChapter.module) {
      ref.read(verseFocusProvider.notifier).clear();
    }
    ref
        .read(projectionProvider.notifier)
        .project(content, content.fragments[index]);
  }

  int _numberOf(ProjectableContent content, int index) => index < 0
      ? 0
      : BibleChapter.verseOf(content.fragments[index]) ?? index + 1;

  void _cancelTimer() => _timer?.cancel();
}
