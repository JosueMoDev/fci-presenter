import 'package:core/core.dart';
import 'package:test/test.dart';

Map<String, Object?> _json({
  Object? mode = 'normal',
  Object? liveFragmentId = 'line-1',
  Object? fragments = const [
    {'id': 'line-1', 'text': 'Texto', 'citation': null, 'attribution': null},
  ],
}) => {
  'mode': mode,
  'liveFragmentId': liveFragmentId,
  'liveContent': {
    'module': 'songs',
    'id': 'song-1',
    'title': 'Canción',
    'fragments': fragments,
  },
};

void main() {
  test('reads valid data', () {
    expect(ProjectionState.fromJson(_json()).liveFragment?.text, 'Texto');
  });

  final damaged = <String, Map<String, Object?>>{
    'an unknown mode': _json(mode: 'other'),
    'a live fragment that does not exist': _json(liveFragmentId: 'other'),
    'a content without fragments': _json(fragments: null),
    'an incomplete fragment': _json(
      fragments: [
        {'id': 'line-1'},
      ],
    ),
  };

  for (final MapEntry(key: name, value: json) in damaged.entries) {
    test('rejects $name', () {
      expect(() => ProjectionState.fromJson(json), throwsFormatException);
    });
  }
}
