import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  test('CA-17 an announcement is a notice unless it says otherwise', () {
    const announcement = Announcement(id: 'a', title: 'Retiro', text: 'Pronto');

    expect(announcement.kind, AnnouncementKind.notice);
  });

  test('CA-18 only the occasions have an animation ready for later', () {
    expect(
      {for (final kind in AnnouncementKind.values) kind: kind.animation},
      {
        AnnouncementKind.offering: null,
        AnnouncementKind.notice: null,
        AnnouncementKind.birthday: OccasionAnimation.confetti,
        AnnouncementKind.christmas: OccasionAnimation.snow,
      },
    );
  });

  test('CA-15 the offering is fixed and nobody can create another', () {
    expect(offeringAnnouncement.title, 'Ofrendas y diezmos');
    expect(offeringAnnouncement.kind, AnnouncementKind.offering);
    expect(AnnouncementKind.selectable, [
      AnnouncementKind.notice,
      AnnouncementKind.birthday,
      AnnouncementKind.christmas,
    ]);
  });

  test('CA-18 the kind only adds its animation to what is projected', () {
    const notice = Announcement(id: 'a', title: 'Ana', text: 'Felicidades');

    expect(
      notice.copyWith(kind: AnnouncementKind.birthday).toProjectable(),
      notice.toProjectable().copyWith(animation: OccasionAnimation.confetti),
    );
  });
}
