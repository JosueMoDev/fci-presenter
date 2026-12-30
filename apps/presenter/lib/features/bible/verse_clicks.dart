import 'dart:async';

import 'package:flutter/foundation.dart';

class VerseClicks {
  new({required this.onClick, required this.onDoubleClick});

  static const wait = Duration(milliseconds: 250);

  final ValueChanged<int> onClick;
  final ValueChanged<int> onDoubleClick;
  Timer? _timer;
  int? _pending;
  int? _settled;

  void click(int verse) {
    final isWaiting = _timer?.isActive ?? false;
    if (isWaiting && _settled == verse) return;
    final isSecond = isWaiting && _pending == verse;
    cancel();
    if (isSecond) {
      _settled = verse;
      _timer = Timer(wait, cancel);
      onDoubleClick(verse);
      return;
    }
    _pending = verse;
    _timer = Timer(wait, () {
      cancel();
      onClick(verse);
    });
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _pending = null;
    _settled = null;
  }
}
