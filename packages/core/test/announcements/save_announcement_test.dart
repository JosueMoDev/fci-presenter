import 'package:core/core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _MockAnnouncementRepository extends Mock
    implements AnnouncementRepository;

void main() {
  late _MockAnnouncementRepository repository;
  late SaveAnnouncement saveAnnouncement;

  setUpAll(
    () =>
        registerFallbackValue(const Announcement(id: '', title: '', text: '')),
  );

  setUp(() {
    repository = _MockAnnouncementRepository();
    when(() => repository.save(any())).thenAnswer((_) async {});
    saveAnnouncement = SaveAnnouncement(repository);
  });

  test('saves an announcement with several lines and a last day', () async {
    final result = await saveAnnouncement(
      title: ' Retiro ',
      text: 'Uno\n\nDos',
      expiresOn: DateTime(2027, 1, 10),
    );

    final saved = (result as Success<Announcement, SaveFailure>).value;
    expect(saved.title, 'Retiro');
    expect(saved.expiresOn, DateTime(2027, 1, 10));
    expect(saved.toProjectable().fragments, hasLength(2));
    verify(() => repository.save(saved)).called(1);
  });

  test('rejects an announcement without title or text', () async {
    for (final (title, text, reason) in [
      ('', 'Texto', SaveFailure.missingTitle),
      ('Título', '', SaveFailure.missingText),
    ]) {
      final result = await saveAnnouncement(title: title, text: text);
      expect((result as Failure<Announcement, SaveFailure>).reason, reason);
    }
  });

  test('reports when the announcement could not be stored', () async {
    when(() => repository.save(any())).thenThrow(Exception('disk'));

    final result = await saveAnnouncement(title: 'A', text: 'B');

    expect(
      (result as Failure<Announcement, SaveFailure>).reason,
      SaveFailure.storage,
    );
  });

  test('expires after its last day, not during it', () {
    final announcement = Announcement(
      id: 'a',
      title: 'A',
      text: 'B',
      expiresOn: DateTime(2027, 1, 10),
    );

    expect(announcement.isExpired(DateTime(2027, 1, 10, 23, 59)), isFalse);
    expect(announcement.isExpired(DateTime(2027, 1, 11)), isTrue);
    expect(
      announcement.copyWith(expiresOn: null).isExpired(DateTime(2100)),
      isFalse,
    );
  });
}
