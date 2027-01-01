import 'dart:async';

import 'package:core/core.dart';

const hall = Output(id: 'hall', name: 'Salón', width: 1920, height: 1080);

class FakeDisplayGateway implements DisplayGateway {
  final _outputs = StreamController<List<Output>>();
  final List<String> calls = [];
  bool succeeds = true;

  void connect(List<Output> outputs) => _outputs.add(outputs);

  @override
  Stream<List<Output>> get outputs => _outputs.stream;

  @override
  Future<bool> open(String outputId) async {
    calls.add('open $outputId');
    return succeeds;
  }

  @override
  Future<bool> close(String outputId) async {
    calls.add('close $outputId');
    return succeeds;
  }
}
