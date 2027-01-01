import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final NotifierProvider<VerseFocusNotifier, int?> verseFocusProvider =
    NotifierProvider(VerseFocusNotifier.new);

class VerseFocusNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void focus(VerseText part) => state = part.verse;

  void clear() => state = null;
}
