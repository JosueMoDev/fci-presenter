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

  test('041 CA-02 its first line names the announcement', () async {
    final result = await saveAnnouncement(text: ' Retiro\nde jóvenes\n\nDos ');

    final saved = (result as Success<Announcement, SaveFailure>).value;
    expect(saved.title, 'Retiro de jóvenes');
    expect(saved.text, 'Retiro\nde jóvenes\n\nDos');
    expect(saved.toProjectable().fragments, hasLength(2));
    verify(() => repository.save(saved)).called(1);
  });

  test('041 CA-06 saving with an id keeps the same announcement', () async {
    final result = await saveAnnouncement(id: 'a', text: 'Retiro');

    expect((result as Success<Announcement, SaveFailure>).value.id, 'a');
  });

  test('041 CA-03 rejects an announcement without text', () async {
    final result = await saveAnnouncement(text: ' \n\n ');

    expect(
      (result as Failure<Announcement, SaveFailure>).reason,
      SaveFailure.missingText,
    );
    verifyNever(() => repository.save(any()));
  });

  test('reports when the announcement could not be stored', () async {
    when(() => repository.save(any())).thenThrow(Exception('disk'));

    final result = await saveAnnouncement(text: 'B');

    expect(
      (result as Failure<Announcement, SaveFailure>).reason,
      SaveFailure.storage,
    );
  });
}
