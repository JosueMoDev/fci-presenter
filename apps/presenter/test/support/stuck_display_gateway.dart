import 'dart:async';

import 'fake_display_gateway.dart';

class StuckDisplayGateway extends FakeDisplayGateway {
  final Map<String, Completer<bool>> stuck = {};
  final Set<String> broken = {};

  @override
  Future<bool> open(String outputId) =>
      _answer(outputId, () => super.open(outputId));

  @override
  Future<bool> close(String outputId) =>
      _answer(outputId, () => super.close(outputId));

  Future<bool> _answer(String outputId, Future<bool> Function() normal) {
    if (broken.contains(outputId)) throw StateError('broken');
    return stuck[outputId]?.future ?? normal();
  }
}
