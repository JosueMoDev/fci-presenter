import 'dart:convert';
import 'dart:js_interop';

@JS('spikeBridge')
external _SpikeBridge get _bridge;

extension type _SpikeBridge(JSObject _) implements JSObject {
  external JSPromise<JSString> request(String name, String? argument);
  external void send(String message);
  external void listen(JSFunction callback);
}

typedef Message = Map<String, Object?>;

Future<Object?> requestShell(String name, [String? argument]) async {
  final response = await _bridge.request(name, argument).toDart;
  return jsonDecode(response.toDart);
}

void sendMessage(Message message) => _bridge.send(jsonEncode(message));

void listenMessages(void Function(Message message) onMessage) {
  void receive(JSString text) {
    final decoded = jsonDecode(text.toDart);
    if (decoded is Message) onMessage(decoded);
  }

  _bridge.listen(receive.toJS);
}
