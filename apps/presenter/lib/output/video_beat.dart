import 'package:flutter/foundation.dart';

@immutable
class VideoBeat {
  const new({
    required this.file,
    this.position = Duration.zero,
    this.playingSince,
  });

  final String file;
  final Duration position;
  final DateTime? playingSince;

  bool get isPlaying => playingSince != null;

  static VideoBeat? tryFromJson(Object? json) => switch (json) {
    {
      'file': final String file,
      'position': final int position,
      'playingSince': final int? playingSince,
    } =>
      VideoBeat(
        file: file,
        position: Duration(milliseconds: position),
        playingSince: playingSince == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(playingSince),
      ),
    _ => null,
  };

  Duration positionAt(DateTime now) => switch (playingSince) {
    null => position,
    final since => position + now.difference(since),
  };

  Map<String, Object?> toJson() => {
    'file': file,
    'position': position.inMilliseconds,
    'playingSince': playingSince?.millisecondsSinceEpoch,
  };

  @override
  bool operator ==(Object other) =>
      other is VideoBeat &&
      other.file == file &&
      other.position == position &&
      other.playingSince == playingSince;

  @override
  int get hashCode => Object.hash(file, position, playingSince);
}
