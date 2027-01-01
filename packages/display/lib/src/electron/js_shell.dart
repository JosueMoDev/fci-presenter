import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:display/src/electron/shell.dart';

@JS('fciShell')
external _JsBridge get _bridge;

extension type _JsBridge(JSObject _) implements JSObject {
  external JSPromise<JSString> request(String name, String argument);
  external void send(String name, String argument);
  external void listen(JSFunction callback);
}

class JsShell implements Shell {
  new() {
    _bridge.listen(_receive.toJS);
  }

  final StreamController<ShellMessage> _messages = StreamController.broadcast();

  @override
  Stream<ShellMessage> get messages => _messages.stream;

  @override
  Future<Object?> request(String name, [Object? argument]) async {
    final response = await _bridge.request(name, jsonEncode(argument)).toDart;
    return jsonDecode(response.toDart);
  }

  @override
  void send(String name, [Object? argument]) =>
      _bridge.send(name, jsonEncode(argument));

  void _receive(JSString name, JSString argument) =>
      _messages.add((name: name.toDart, argument: jsonDecode(argument.toDart)));
}
