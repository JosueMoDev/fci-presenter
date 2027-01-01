import 'dart:js_interop';
import 'dart:typed_data';

@JS('fetch')
external JSPromise<_JsResponse> _fetch(String url);

extension type _JsResponse(JSObject _) implements JSObject {
  external bool get ok;
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

Future<Uint8List?> fetchBytes(String url) async {
  final response = await _fetch(url).toDart;
  if (!response.ok) return null;
  return (await response.arrayBuffer().toDart).toDart.asUint8List();
}
