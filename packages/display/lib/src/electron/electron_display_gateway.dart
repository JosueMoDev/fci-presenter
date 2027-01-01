import 'dart:async';
import 'dart:convert';

import 'package:core/core.dart';
import 'package:display/src/electron/shell.dart';
import 'package:display/src/output_json.dart';

typedef OutputContentOf = Map<String, Object?> Function(String outputId);

class ElectronDisplayGateway implements DisplayGateway {
  new({required this._shell, required this._contentOf}) {
    _messages = _shell.messages.listen((message) {
      if (message.name == 'displaysChanged') _publish(message.argument);
    });
  }

  static const _maxWait = Duration(seconds: 5);

  final Shell _shell;
  final OutputContentOf _contentOf;
  final Map<String, String> _sentContents = {};
  late final StreamSubscription<ShellMessage> _messages;

  late final StreamController<List<Output>> _outputs = StreamController(
    onListen: () => unawaited(_loadOutputs()),
  );

  @override
  Stream<List<Output>> get outputs => _outputs.stream;

  @override
  Future<bool> open(String outputId) async {
    if (_sentContents.containsKey(outputId)) return true;
    final content = _contentOf(outputId);
    _sentContents[outputId] = jsonEncode(content);
    final hasOpened = await _succeeds('outputs.open', {
      'id': outputId,
      'content': content,
    });
    if (!hasOpened) await close(outputId);
    return hasOpened;
  }

  @override
  Future<bool> close(String outputId) async {
    if (_sentContents.remove(outputId) == null) return true;
    return await _succeeds('outputs.close', outputId);
  }

  void refresh() {
    for (final outputId in _sentContents.keys.toList()) {
      final content = _contentOf(outputId);
      final encoded = jsonEncode(content);
      if (_sentContents[outputId] == encoded) continue;
      _sentContents[outputId] = encoded;
      unawaited(
        _succeeds('outputs.update', {'id': outputId, 'content': content}),
      );
    }
  }

  void dispose() {
    unawaited(_messages.cancel());
    unawaited(_outputs.close());
  }

  Future<void> _loadOutputs() async {
    try {
      _publish(await _shell.request('displays.list'));
    } on Object {
      _publish(null);
    }
  }

  void _publish(Object? json) {
    if (!_outputs.isClosed) _outputs.add(externalOutputsFromJson(json));
  }

  Future<bool> _succeeds(String name, Object argument) async {
    try {
      return await _shell.request(name, argument).timeout(_maxWait) != false;
    } on Object {
      return false;
    }
  }
}
