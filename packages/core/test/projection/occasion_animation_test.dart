import 'package:core/core.dart';
import 'package:test/test.dart';

Announcement _of(AnnouncementKind kind) =>
    Announcement(id: 'a', title: 'Fiesta', text: 'Hoy', kind: kind);

void main() {
  test('CA-35 only a birthday brings confetti', () {
    expect(
      [
        for (final kind in AnnouncementKind.values)
          if (_of(kind).toProjectable().animation == OccasionAnimation.confetti)
            kind,
      ],
      [AnnouncementKind.birthday],
    );
  });

  test('CA-35 the animation survives a saved session', () {
    final content = _of(AnnouncementKind.birthday).toProjectable();
    final state = ProjectionState(
      liveContent: content,
      liveFragment: content.fragments.first,
    );
    final json = state.toJson();
    expect(ProjectionState.fromJson(json), state);

    if (json['liveContent'] case final Map<String, Object?> saved) {
      saved.remove('animation');
    }
    expect(ProjectionState.fromJson(json).liveContent?.animation, isNull);
  });
}
