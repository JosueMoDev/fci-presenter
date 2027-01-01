import 'dart:convert';

class SyncMessage {
  const new({
    required this.video,
    required this.isPlaying,
    required this.position,
    required this.sentAt,
  });

  factory fromText(String text) {
    final json = jsonDecode(text) as Map<String, Object?>;
    return SyncMessage(
      video: json['video'] as String?,
      isPlaying: json['isPlaying'] == true,
      position: (json['position'] as num? ?? 0).toInt(),
      sentAt: (json['sentAt'] as num? ?? 0).toInt(),
    );
  }

  final String? video;
  final bool isPlaying;
  final int position;
  final int sentAt;

  int positionAt(int now) => isPlaying ? position + now - sentAt : position;

  String toText() => jsonEncode({
    'video': video,
    'isPlaying': isPlaying,
    'position': position,
    'sentAt': sentAt,
  });
}
