import 'dart:async';

import 'package:core/core.dart';

import 'fake_bible.dart';

class SlowBible extends FakeBible {
  new() : super(settings: FakeBible.ready);

  final requested = <String>{};
  final damaged = <String>{};
  final _gates = <String, Completer<void>>{};

  Completer<void> _gateOf(BibleVersion version) =>
      _gates.putIfAbsent(version.id, Completer.new);

  void finish(BibleVersion version) => _gateOf(version).complete();

  void finishAll() => available.forEach(finish);

  @override
  Future<Result<List<BibleBook>, BibleFailure>> books(
    BibleVersion version,
  ) async {
    requested.add(version.id);
    await _gateOf(version).future;
    if (damaged.contains(version.id)) {
      return const Failure(BibleFailure.unavailable);
    }
    return await super.books(version);
  }
}
