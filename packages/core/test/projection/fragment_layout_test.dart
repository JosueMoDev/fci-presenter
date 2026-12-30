import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  test('CA-03 a live sermon card comes back as a card', () {
    final card = const Sermon(topic: 'La fe', preacher: 'Ana').toProjectable();
    final state = ProjectionState(
      liveContent: card,
      liveFragment: card.fragments.single,
    );

    expect(ProjectionState.fromJson(state.toJson()), state);
  });

  test('CA-26 a session saved before the cards is still read', () {
    final state = ProjectionState.fromJson(const {
      'mode': 'normal',
      'liveFragmentId': 'line-1',
      'liveContent': {
        'module': 'songs',
        'id': 'song',
        'title': 'Canta',
        'fragments': [
          {
            'id': 'line-1',
            'text': 'Uno',
            'citation': null,
            'attribution': null,
          },
        ],
      },
    });

    expect(state.liveFragment?.layout, FragmentLayout.full);
  });
}
