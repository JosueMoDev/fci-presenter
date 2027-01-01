import 'package:flutter_riverpod/flutter_riverpod.dart';

final NotifierProvider<VisitorsOpenNotifier, bool> visitorsOpenProvider =
    NotifierProvider.autoDispose(VisitorsOpenNotifier.new);

class VisitorsOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void open() => state = true;
}
