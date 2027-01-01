import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  final books = [
    for (final MapEntry(key: id, value: name) in spanishBookNames.entries)
      BibleBook(
        id: id,
        name: name,
        testament: Testament.newer,
        chapterCount: 21,
      ),
  ];

  List<String> found(String text) => [
    for (final it in citationsIn(text, books))
      '${it.book.id} ${it.chapter}:${it.firstVerse}-${it.lastVerse}',
  ];

  test('053 RF-7 citations are found inside a text', () {
    expect(found('Antes de que lo buscáramos. 1 Juan 4:19'), ['1JN 4:19-19']);
    expect(found('Hebreos 11:1-3 y Génesis 1:1, genesis 2:3'), [
      'HEB 11:1-3',
      'GEN 1:1-1',
      'GEN 2:3-3',
    ]);
    expect(found('Salmo 19:1 (Jn 3:16)'), ['PSA 19:1-1', 'JHN 3:16-16']);
    expect(found('Cantar de los Cantares 2:4'), ['SNG 2:4-4']);
    expect(found('Juan 3:16, Juan 3:16'), ['JHN 3:16-16']);
  });

  test('053 RF-7 what is not a citation is left alone', () {
    for (final text in [
      'Nos vemos a las 10:30',
      'Juan 99:1',
      'Juan 3:5-2',
      'Juan capítulo 3',
      'El amor 4:19',
      '3:16',
      'Juan 3:16:20',
    ]) {
      expect(found(text), isEmpty, reason: text);
    }
  });
}
