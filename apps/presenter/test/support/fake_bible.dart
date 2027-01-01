import 'package:core/core.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/settings/settings_notifier.dart';

class FakeBible implements BibleProvider, SettingsStore {
  new({
    this.settings = const AppSettings(),
    this.available = const [version, other],
  });

  static const version = BibleVersion(
    id: '7',
    abbreviation: 'ABC',
    title: 'Versión de prueba',
    publisher: 'Editorial',
    copyright: '© Editorial',
  );
  static const other = BibleVersion(
    id: '8',
    abbreviation: 'XYZ',
    title: 'Otra versión',
  );
  static const genesis = BibleBook(
    id: 'GEN',
    name: 'Génesis',
    testament: Testament.old,
    chapterCount: 50,
  );
  static const mark = BibleBook(
    id: 'MRK',
    name: 'Marcos',
    testament: Testament.newer,
    chapterCount: 16,
  );
  static const john = BibleBook(
    id: 'JHN',
    name: 'Juan',
    testament: Testament.newer,
    chapterCount: 21,
  );
  static const ready = AppSettings(defaultVersionId: '7');

  final List<BibleVersion> available;
  AppSettings settings;
  BibleFailure? failure;
  bool failsToSaveSettings = false;
  final damaged = <String>{};
  final omittedVerses = <String, Set<int>>{};
  final versionsWithoutGroups = <String>{};

  List<Override> get overrides => [
    bibleSourceProvider.overrideWithValue(this),
    settingsStoreProvider.overrideWithValue(this),
  ];

  static BibleChapter chapterOf(
    BibleVersion version,
    BibleBook book,
    int number,
  ) => BibleChapter(
    version: version,
    book: book,
    number: number,
    blocks: [
      const ChapterBlock(heading: 'Un título'),
      ChapterBlock(
        verses: [
          for (final (verse, label) in [(1, '1'), (2, '2-3'), (4, '4')])
            VerseText(
              verse: verse,
              label: label,
              text: '${book.name} $number, texto $label.',
            ),
        ],
      ),
    ],
  );

  @override
  Future<Result<List<BibleVersion>, BibleFailure>> versions() =>
      _answer(() => available);

  @override
  Future<Result<List<BibleBook>, BibleFailure>> books(BibleVersion version) =>
      damaged.contains(version.id)
      ? Future.value(const Failure(BibleFailure.unavailable))
      : _answer(() => [genesis, mark, john]);

  @override
  Future<Result<BibleChapter, BibleFailure>> chapter(
    BibleVersion version,
    BibleBook book,
    int number,
  ) => _answer(() {
    final chapter = chapterOf(version, book, number);
    final omitted = omittedVerses[version.id] ?? const {};
    return chapter.copyWith(
      blocks: [
        for (final block in chapter.blocks)
          block.copyWith(
            verses: [
              for (final part in block.verses)
                if (!omitted.contains(part.verse))
                  if (versionsWithoutGroups.contains(version.id))
                    for (var n = part.verse; n <= part.lastVerse; n++)
                      VerseText(
                        verse: n,
                        label: '$n',
                        text: '${book.name} $number, texto $n.',
                      )
                  else
                    part,
            ],
          ),
      ],
    );
  });

  @override
  Future<Result<BibleMatches, BibleFailure>> search(
    BibleVersion version,
    String query,
  ) => _answer(() {
    final found = [
      for (final chapter in [3, 4])
        for (final verse in chapterOf(version, john, chapter).verses)
          if (matchesWords(verse.text, searchWords(query)))
            VerseMatch(book: john, chapter: chapter, verse: verse),
    ];
    return BibleMatches(shown: found, total: found.length);
  });

  Future<Result<T, BibleFailure>> _answer<T>(T Function() value) async {
    return switch (failure) {
      final failure? => Failure(failure),
      null => Success(value()),
    };
  }

  @override
  Future<AppSettings> load() async => settings;

  @override
  Future<void> save(AppSettings settings) async {
    if (failsToSaveSettings) throw const FormatException('full');
    this.settings = settings;
  }
}
