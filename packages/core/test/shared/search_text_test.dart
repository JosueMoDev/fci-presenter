import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  test('ignores case, accents and punctuation', () {
    expect(searchWords('¡Mi CORAZÓN, Señor!'), ['mi', 'corazon', 'senor']);
    expect(searchWords('corazo\u0301n'), ['corazon']);
  });

  test('accepts unfinished words', () {
    expect(matchesWords('Mi corazón canta', ['cor', 'can']), isTrue);
    expect(matchesWords('Mi corazón canta', ['razon']), isFalse);
  });

  test('finds the line with the words, or where a longer phrase starts', () {
    const lines = ['Canta mi alma', 'Con todo el corazón', 'Para siempre'];

    expect(matchingLineIndex(lines, ['corazon']), 1);
    expect(matchingLineIndex(lines, ['corazon', 'para']), 1);
    expect(matchingLineIndex(lines, ['alma', 'siempre']), isNull);
  });
}
