import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

import '../../support/fake_bible.dart';
import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';

final List<Song> _songs = [
  longSongEntity,
  shortSongEntity,
  const Song(
    id: 'grace',
    title: 'Gracia',
    lyrics: 'Primera frase\n\nSublime gracia\n\nFinal',
  ),
];
const _news = [
  Announcement(id: 'a1', title: 'Ayuno', text: 'El viernes\n\nA las seis'),
  Announcement(id: 'a2', title: 'Retiro', text: 'En marzo'),
];

void main() {
  final search = find.byType(TextField).first;
  late FakeSongRepository songs;

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(PresenterApp)));

  List<String> planned(WidgetTester tester) => [
    for (final item in container(tester).read(servicePlanProvider).items)
      item.content.title,
  ];

  Future<void> openPanel(WidgetTester tester, {List<Song>? all}) async {
    songs = FakeSongRepository(all ?? _songs);
    await pumpLibraryApp(
      tester,
      songs: songs,
      announcements: FakeAnnouncementRepository(_news),
      bible: FakeBible(settings: FakeBible.ready),
    );
  }

  Future<void> searchFor(WidgetTester tester, String text) async {
    await tapKey(tester, LogicalKeyboardKey.keyK, holding: command);
    await tester.enterText(search, text);
    await tester.pumpAndSettle();
  }

  Future<ProjectionState> projectThenGoBack(WidgetTester tester) async {
    await openPanel(tester);
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(3));
    await goBack(tester);
    return shownState(tester);
  }

  testWidgets('028 CA-01 the mark goes through the songs and stops', (
    tester,
  ) async {
    await openPanel(tester);
    expect(mark, findsNothing);

    for (final title in ['Doce', 'Tres', 'Gracia', 'Gracia']) {
      await tapKey(tester, down, holding: command);
      expectMarked(find.text(title));
    }
    for (final title in ['Tres', 'Doce', 'Doce']) {
      await tapKey(tester, up, holding: command);
      expectMarked(find.text(title));
    }
    await tapKey(tester, escapeKey);
    expect(mark, findsNothing);
    await tapKey(tester, up, holding: command);
    expectMarked(find.text('Gracia'));
  });

  testWidgets('028 CA-01 the mark goes through the announcements', (
    tester,
  ) async {
    await openPanel(tester);
    await openSection(tester, 'announcements');

    for (final title in ['Ayuno', 'Retiro', 'Retiro']) {
      await tapKey(tester, down, holding: command);
      expectMarked(find.text(title));
    }
  });

  testWidgets('028 CA-01 the results of the Bible open with Enter', (
    tester,
  ) async {
    await openPanel(tester);
    await openSection(tester, 'bible');
    await tester.enterText(find.byKey(const ValueKey('bible-search')), 'texto');
    await tester.pumpAndSettle();
    expectMarked(find.text('Juan 3:1'));

    await tapKey(tester, down);
    expectMarked(find.text('Juan 3:2-3'));
    await tapKey(tester, enter, holding: option);
    await tapKey(tester, enter, holding: command);
    expect(liveText(tester), isNull);
    expect(planned(tester), isEmpty);

    await tapKey(tester, enter);
    expect(container(tester).read(bibleProvider).chapter?.title, 'Juan 3');
    expect(liveText(tester), isNull);
  });

  testWidgets('028 CA-01 a held key keeps the marked row in sight', (
    tester,
  ) async {
    await openPanel(
      tester,
      all: [
        for (var number = 1; number <= 60; number++)
          Song(id: 's$number', title: 'Canto $number', lyrics: 'Letra'),
      ],
    );

    await tapKey(tester, down, holding: command, repeats: 44);
    expectMarked(find.text('Canto 45'));
    expect(find.text('Canto 45').hitTestable(), findsOneWidget);

    await tapKey(tester, up, holding: command, repeats: 43);
    expectMarked(find.text('Canto 1'));
    expect(find.text('Canto 1').hitTestable(), findsOneWidget);
  });

  testWidgets(
    '028 CA-01 a very long list jumps to its last row without a wait',
    (tester) async {
      await openPanel(
        tester,
        all: [
          for (var number = 1; number <= 5000; number++)
            Song(id: 's$number', title: 'Canto $number', lyrics: 'Letra'),
        ],
      );

      await tapKey(tester, up, holding: command);
      expectMarked(find.text('Canto 5000'));
      expect(find.text('Canto 5000').hitTestable(), findsOneWidget);

      await tapKey(tester, enter);
      await tapKey(tester, escapeKey);
      expectMarked(find.text('Canto 5000'));
      expect(find.text('Canto 5000').hitTestable(), findsOneWidget);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets('028 CA-01 a click elsewhere or another tab removes the mark', (
    tester,
  ) async {
    await openPanel(tester);
    await tapKey(tester, down, holding: command);
    expect(mark, findsOneWidget);
    await tester.tap(find.textContaining('Canciones ·'));
    await tester.pumpAndSettle();
    expect(mark, findsNothing);

    await tapKey(tester, down, holding: command);
    await openSection(tester, 'announcements');
    expect(mark, findsNothing);
    await openSection(tester, 'songs');
    expect(mark, findsNothing);
  });

  testWidgets('028 CA-02 the keys of the list keep what is live', (
    tester,
  ) async {
    final live = await projectThenGoBack(tester);

    await tapKey(tester, down, holding: command);
    await tapKey(tester, down, holding: command);
    expect(shownState(tester), live);
    await tapKey(tester, enter, holding: command);
    expect(shownState(tester), live);
    await tapKey(tester, delete);
    await tapText(tester, 'Cancelar');
    expect(shownState(tester), live);

    await tapKey(tester, enter);
    expect(lineTile(3), findsOneWidget);
    expect(lineTile(4), findsNothing);
    expect(shownState(tester), live);
  });

  testWidgets('028 CA-03 the plain arrows still move the live line', (
    tester,
  ) async {
    await projectThenGoBack(tester);
    await tapKey(tester, up, holding: command);
    expectMarked(find.text('Gracia'));

    await tapKey(tester, down);
    expect(liveText(tester), 'Doce, texto 4');
    await tapKey(tester, left);
    expect(liveText(tester), 'Doce, texto 3');
    expectMarked(find.text('Gracia'));
  });

  testWidgets('028 CA-04 a search marks the first result and Enter opens it', (
    tester,
  ) async {
    await openPanel(tester);
    await searchFor(tester, 'texto');
    expectMarked(find.text('Doce'));

    await tapKey(tester, down);
    expectMarked(find.text('Tres'));
    expect(isWriting(tester), isTrue);
    await tapKey(tester, up);
    expectMarked(find.text('Doce'));
    await tapKey(tester, down);

    await tapKey(tester, enter);
    expect(lineTile(3), findsOneWidget);
    expect(lineTile(4), findsNothing);
    expect(liveText(tester), isNull);
  });

  testWidgets('028 CA-04 a new search marks its first result', (tester) async {
    await openPanel(tester);
    await searchFor(tester, 'texto');
    await tapKey(tester, down);
    await tester.enterText(search, 'gracia');
    await tester.pumpAndSettle();
    expectMarked(find.text('Gracia'));

    await tester.enterText(search, 'zzz');
    await tester.pumpAndSettle();
    expect(mark, findsNothing);
    await tapKey(tester, enter);
    await tapKey(tester, enter, holding: option);
    expect(find.text('Sin resultados'), findsOneWidget);
    expect(liveText(tester), isNull);
  });

  testWidgets('028 CA-05 it projects the line that was found', (tester) async {
    await openPanel(tester);
    await searchFor(tester, 'sublime');

    await tapKey(tester, enter, holding: option);

    expect(liveText(tester), 'Sublime gracia');
  });

  testWidgets('028 CA-05 without a found line it projects the first', (
    tester,
  ) async {
    await openPanel(tester);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, enter, holding: option);
    expect(liveText(tester), 'Doce, texto 1');

    await openSection(tester, 'announcements');
    await tapKey(tester, down, holding: command);
    await tapKey(tester, enter, holding: option);
    expect(liveText(tester), 'El viernes');
  });

  testWidgets('028 CA-05 nothing is projected without a mark', (tester) async {
    await openPanel(tester);

    await tapKey(tester, enter, holding: option);
    await tapKey(tester, enter);

    expect(liveText(tester), isNull);
    expect(find.text('Doce'), findsOneWidget);
  });

  testWidgets('028 CA-06 it is added to the service with a notice', (
    tester,
  ) async {
    await openPanel(tester);
    await tapKey(tester, down, holding: command);

    await tapKey(tester, enter, holding: command);

    expect(planned(tester), ['Doce']);
    expect(find.text('En Mi servicio: Doce'), findsOneWidget);
    expect(liveText(tester), isNull);
    expectMarked(find.text('Doce'));
  });

  testWidgets('028 CA-07 deleting asks first', (tester) async {
    await openPanel(tester);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, delete);
    expect(find.text('¿Borrar "Doce"?'), findsOneWidget);
    await tapText(tester, 'Cancelar');
    expect(await songs.find('song'), isNotNull);

    await tapKey(tester, delete);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Borrar'),
      ),
    );
    await tester.pumpAndSettle();
    expect(await songs.find('song'), isNull);
    expect(find.text('Doce'), findsNothing);
  });

  testWidgets('028 CA-07 CA-15 in the search it only deletes text', (
    tester,
  ) async {
    await openPanel(tester);
    await searchFor(tester, 'texto');

    await tapKey(tester, delete);
    await tapKey(tester, delete, holding: option);

    expect(find.byType(AlertDialog), findsNothing);
    expect(await songs.find('song'), isNotNull);
  });

  for (final modifier in [command, LogicalKeyboardKey.controlLeft]) {
    testWidgets('028 CA-08 ${modifier.keyLabel} N writes a new one', (
      tester,
    ) async {
      await openPanel(tester);
      Future<void> create() =>
          tapKey(tester, LogicalKeyboardKey.keyN, holding: modifier);

      await create();
      expect(find.text('Nueva canción').hitTestable(), findsOneWidget);
      expect(find.byKey(const ValueKey('editor-artists')), findsOneWidget);
      await tapText(tester, 'Cancelar');

      await openSection(tester, 'announcements');
      await create();
      expect(find.byKey(const ValueKey('editor-last-day')), findsOneWidget);
      await tapText(tester, 'Cancelar');

      for (final section in ['bible', 'service', 'settings']) {
        await openSection(tester, section);
        await create();
        expect(find.byType(Dialog), findsNothing, reason: section);
      }
    });
  }

  testWidgets('028 CA-09 Escape goes back to the same search and row', (
    tester,
  ) async {
    await openPanel(tester);
    await searchFor(tester, 'texto');
    await tapKey(tester, down);
    await tapKey(tester, enter);
    expect(lineTile(1), findsOneWidget);

    await tapKey(tester, escapeKey);

    expect(lineTile(1), findsNothing);
    expect(tester.widget<TextField>(search).controller?.text, 'texto');
    expect(find.text('Gracia'), findsNothing);
    expectMarked(find.text('Tres'));
  });

  for (final brightness in Brightness.values) {
    testWidgets('028 CA-10 the mark is not the live one, ${brightness.name}', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await projectThenGoBack(tester);
      await tapKey(tester, down, holding: command);
      expectMarked(find.text('Doce'));

      final palette = tester.element(mark).palette;
      final color = markColor(tester);
      expect(color, isNotNull);
      expect(color, isNot(palette.accent));
      final lights = [
        color?.computeLuminance() ?? 0,
        palette.panel.computeLuminance(),
      ]..sort();
      expect((lights.last + 0.05) / (lights.first + 0.05), greaterThan(3));
      expect(
        tester
            .widget<ListTile>(
              find.descendant(
                of: find.byKey(const ValueKey('open-song')),
                matching: find.byType(ListTile),
              ),
            )
            .selected,
        isTrue,
      );
    });
  }

  testWidgets('028 CA-13 an open window keeps the list still', (tester) async {
    await openPanel(tester);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, delete);
    final question = find.text('¿Borrar "Doce"?');
    expect(question, findsOneWidget);

    await tapKey(tester, down, holding: command);
    await tapKey(tester, enter, holding: option);
    await tapKey(tester, enter, holding: command);
    await tapKey(tester, LogicalKeyboardKey.keyN, holding: command);

    expect(question, findsOneWidget);
    expect(find.byKey(const ValueKey('editor-title')), findsNothing);
    await tapText(tester, 'Cancelar');
    expectMarked(find.text('Doce'));
    expect(liveText(tester), isNull);
    expect(planned(tester), isEmpty);
  });

  testWidgets('028 CA-14 Enter and Escape are first for a written number', (
    tester,
  ) async {
    await openPanel(tester);
    await openContent(tester, longSong);

    await typeDigits(tester, '1');
    await tapKey(tester, escapeKey);
    expect(container(tester).read(pendingLineNumberProvider), isNull);
    expect(lineTile(1), findsOneWidget);
    await typeDigits(tester, '1');
    await tapKey(tester, enter);
    expect(liveText(tester), 'Doce, texto 1');

    await tapKey(tester, escapeKey);
    expect(lineTile(1), findsNothing);
    expectMarked(find.text('Doce'));
  });

  testWidgets('028 CA-15 in a search with text the cursor still moves', (
    tester,
  ) async {
    await openPanel(tester);
    await searchFor(tester, 'texto');
    int? cursor() =>
        tester.widget<TextField>(search).controller?.selection.extentOffset;
    expect(cursor(), 5);

    await tapKey(tester, up, holding: command);
    expect(cursor(), 0);
    await tapKey(tester, down, holding: command);
    expect(cursor(), 5);
    expectMarked(find.text('Doce'));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
