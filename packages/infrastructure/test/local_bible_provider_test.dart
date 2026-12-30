import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:test/test.dart';

class _Files implements BibleFiles {
  final contents = <String, Object?>{};
  int reads = 0;

  @override
  Future<Set<String>> names() async => contents.keys.toSet();

  @override
  Future<Uint8List> read(String name) async {
    reads++;
    return utf8.encode(jsonEncode(contents[name]));
  }
}

class _Folder implements BibleFiles {
  static const _path = '../../apps/presenter/assets/bibles';

  @override
  Future<Set<String>> names() async => {
    for (final file in Directory(_path).listSync()) file.uri.pathSegments.last,
  };

  @override
  Future<Uint8List> read(String name) => File('$_path/$name').readAsBytes();
}

Map<String, Object?> _item(
  List<int> verses,
  List<String> lines, {
  String type = 'verse',
  bool startsParagraph = false,
}) => {
  'type': type,
  'verse_numbers': verses,
  'lines': lines,
  'np': startsParagraph,
};

T _valueOf<T>(Result<T, BibleFailure> result) =>
    (result as Success<T, BibleFailure>).value;

void main() {
  late _Files files;
  late LocalBibleProvider provider;

  setUp(() {
    files = _Files();
    provider = LocalBibleProvider(files);
  });

  test('offers only the versions whose file is present', () async {
    files.contents.addAll({'rv1909.json': null, 'other.json': null});

    expect(_valueOf(await provider.versions()).map((version) => version.id), [
      'RVR1909',
    ]);
  });

  test('reads paragraphs, headings, joined and split verses', () async {
    files.contents['ntv.json'] = {
      'books': [
        {
          'usfm': 'JHN',
          'chapters': [
            {
              'usfm': 'JHN.1',
              'items': [
                _item([], ['Un título'], type: 'heading1'),
                _item([1], ['Uno,', 'sigue'], startsParagraph: true),
                _item([2, 3], ['Dos<note caller="+"></note>.']),
                _item([4], ['Cuatro'], startsParagraph: true),
                _item([], ['Selah'], type: 'label'),
                _item([4], ['termina']),
              ],
            },
          ],
        },
      ],
    };
    final version = _valueOf(await provider.versions()).single;
    final book = _valueOf(await provider.books(version)).single;
    final chapter = _valueOf(await provider.chapter(version, book, 1));

    expect(book.name, 'Juan');
    expect(book.testament, Testament.newer);
    expect(chapter.blocks.map((block) => block.heading), [
      'Un título',
      '',
      '',
      'Selah',
      '',
    ]);
    expect(chapter.verses, const [
      VerseText(verse: 1, label: '1', text: 'Uno, sigue'),
      VerseText(verse: 2, label: '2-3', text: 'Dos.'),
      VerseText(verse: 4, label: '4', text: 'Cuatro termina'),
    ]);
    expect(files.reads, 1);
  });

  test('finds verses by words, with the exact phrase first', () async {
    files.contents['rv1909.json'] = {
      'books': [
        {
          'id': 'JHN',
          'chapters': [
            {
              'number': 3,
              'verses': [
                {'number': 1, 'text': 'Amó Dios de tal modo y manera'},
                {'number': 2, 'text': 'Porque de tal manera amó Dios al mundo'},
                {'number': 3, 'text': 'El mundo'},
              ],
            },
          ],
        },
      ],
    };
    final version = _valueOf(await provider.versions()).single;
    Future<List<String>> found(String query) async => [
      for (final match in _valueOf(await provider.search(version, query)).shown)
        match.citation,
    ];

    expect(await found('de tal manera amo'), ['Juan 3:2', 'Juan 3:1']);
    expect(await found('MUND'), ['Juan 3:2', 'Juan 3:3']);
    expect(await found('undo'), isEmpty);
    expect(await found(' ,'), isEmpty);
  });

  test(
    'CA-02 a version is read once, even when asked at the same time',
    () async {
      files.contents['rv1909.json'] = {
        'books': [
          {
            'usfm': 'JHN',
            'chapters': [
              {
                'usfm': 'JHN.1',
                'items': [
                  _item([1], ['En el principio']),
                ],
              },
            ],
          },
        ],
      };
      final version = _valueOf(await provider.versions()).single;

      final loaded = await Future.wait([
        provider.books(version),
        provider.books(version),
      ]);
      final book = _valueOf(loaded.first).single;
      await provider.chapter(version, book, 1);
      await provider.search(version, 'principio');

      expect(files.reads, 1);
    },
  );

  test('a damaged file is explained and can be read again', () async {
    files.contents['ntv.json'] = {'books': <Object>[]};
    final version = _valueOf(await provider.versions()).single;

    for (var attempt = 1; attempt <= 2; attempt++) {
      final result = await provider.books(version);
      expect(
        (result as Failure<List<BibleBook>, BibleFailure>).reason,
        BibleFailure.unavailable,
      );
      expect(files.reads, attempt);
    }
  });

  test('CA-02 every Bible in the app has all books and chapters', () async {
    final folder = LocalBibleProvider(_Folder());
    final versions = _valueOf(await folder.versions());
    expect(versions.map((version) => version.id), contains('RVR1909'));
    final chapterCounts = {
      for (final book in _valueOf(await folder.books(versions.first)))
        book.id: book.chapterCount,
    };
    expect(chapterCounts.keys, spanishBookNames.keys);
    expect(chapterCounts.values.reduce((total, count) => total + count), 1189);

    final missing = <String>[];
    final countsByVersion = <String, Map<String, int>>{};
    for (final version in versions) {
      final books = {
        for (final book in _valueOf(await folder.books(version))) book.id: book,
      };
      countsByVersion[version.id] = {
        for (final book in books.values) book.id: book.chapterCount,
      };
      for (final MapEntry(key: id, value: count) in chapterCounts.entries) {
        final book = books[id];
        for (var number = 1; number <= count; number++) {
          final chapter = book == null
              ? null
              : await folder.chapter(version, book, number);
          final isReadable = switch (chapter) {
            Success(:final value) =>
              value.verses.isNotEmpty &&
                  value.verses.every((verse) => verse.text.isNotEmpty),
            _ => false,
          };
          if (!isReadable) missing.add('${version.id} $id $number');
        }
      }
    }

    expect(missing, isEmpty);
    expect(countsByVersion, {
      for (final version in versions) version.id: chapterCounts,
    });
  });
}
