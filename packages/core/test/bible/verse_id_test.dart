import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  test('CA-10 loose verses are written and read the same way', () {
    for (final (text, verses) in [
      ('7/JHN.3.4', [4]),
      ('7/JHN.3.1-3', [1, 2, 3]),
      ('7/JHN.3.1-3,5,7-8', [1, 2, 3, 5, 7, 8]),
    ]) {
      final id = VerseId.tryParse(text);

      expect(id?.verses, verses);
      expect('$id', text);
    }
    for (final text in ['7/JHN.3.', '7/JHN.3.1,', '7/JHN.3.a', 'JHN.3.1']) {
      expect(VerseId.tryParse(text), isNull);
    }
  });

  test('CA-10 joining fills only the verses that were chosen', () {
    final loose = VerseId.tryParse('7/JHN.3.1,5');
    final middle = VerseId.tryParse('7/JHN.3.3');
    final far = VerseId.tryParse('7/JHN.3.9');

    expect(middle == null ? null : loose?.joinedWith(middle)?.label, '1,3,5');
    expect(far == null ? null : loose?.joinedWith(far), isNull);
  });
}
