import 'dart:js_interop';

import 'package:web/web.dart' as web;

int now() => DateTime.now().millisecondsSinceEpoch;

void listenTo(web.BroadcastChannel channel, void Function(String) onText) {
  channel.onmessage = ((web.MessageEvent event) {
    onText((event.data! as JSString).toDart);
  }).toJS;
}

({int total, int dropped}) videoFrames() {
  var total = 0;
  var dropped = 0;
  void visit(web.Element element) {
    if (element.isA<web.HTMLVideoElement>()) {
      final quality = (element as web.HTMLVideoElement)
          .getVideoPlaybackQuality();
      total += quality.totalVideoFrames;
      dropped += quality.droppedVideoFrames;
    }
    for (final children in [element.children, ?element.shadowRoot?.children]) {
      for (var index = 0; index < children.length; index++) {
        final child = children.item(index);
        if (child != null) visit(child);
      }
    }
  }

  final page = web.document.documentElement;
  if (page != null) visit(page);
  return (total: total, dropped: dropped);
}
