import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/library/library_tile.dart';
import 'package:presenter/features/service_plan/widgets/song_result.dart';

import '../../support/fake_repositories.dart';
import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

final List<Song> _many = [
  for (var index = 0; index < 600; index++)
    Song(
      id: 'song-$index',
      title: 'Santo número $index',
      lyrics: 'Digno\n\nCanta la frase $index',
    ),
];

class _SlowSongs extends FakeSongRepository {
  new() : super(_many);

  final waiting = <String, Completer<void>>{};
  bool failsToSearch = false;

  @override
  Stream<List<SongMatch>> search(String query) async* {
    if (query.isNotEmpty) {
      await waiting.putIfAbsent(query, Completer.new).future;
      if (failsToSearch) throw Exception('disk');
    }
    yield* super.search(query);
  }
}

class _SlowApp extends ServiceApp {
  final _SlowSongs _slow = _SlowSongs();

  @override
  FakeSongRepository get songs => _slow;
}

void main() {
  final field = find.byType(EditableText).first;
  final results = find.byType(SongResult);

  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.pump();
  }

  Future<void> settle(WidgetTester tester, String text) async {
    await type(tester, field, text);
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, _SlowApp app, String query) async {
    app._slow.waiting[query]?.complete();
    await tester.pumpAndSettle();
  }

  testWidgets('052 CA-05 only the visible rows are prepared', (tester) async {
    final app = ServiceApp(songs: _many);
    await app.open(tester);
    await openSection(tester, 'songs');
    for (final query in ['', 's', 'sant', 'digno']) {
      await settle(tester, query);
      expect(find.textContaining('· 600'), findsOneWidget, reason: query);
      expect(
        find.byType(LibraryTile, skipOffstage: false).evaluate().length,
        inInclusiveRange(5, 40),
      );
    }
  });

  testWidgets('052 CA-02 CA-03 a mistake is understood and the line projects', (
    tester,
  ) async {
    final app = ServiceApp(songs: _many);
    await app.open(tester);
    await openSection(tester, 'songs');
    await settle(tester, 'canta la farse 7');
    expect(find.textContaining('Parecidas · '), findsOneWidget);
    await settle(tester, 'la frase 599');
    expect(find.text('Canciones · 1'), findsOneWidget);
    expect(find.text('Canta la frase 599'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Proyectar esta línea'));
    expect(app.liveText, 'Canta la frase 599');
  });

  testWidgets('052 CA-06 CA-11 the results stay while the next ones arrive', (
    tester,
  ) async {
    final app = _SlowApp();
    await app.open(tester);
    await openStep(tester, ServiceStep.music);
    final search = keyed('song-search');
    await type(tester, search, 'san');
    expect(find.text('Buscando…'), findsOneWidget);
    await answer(tester, app, 'san');
    expect(results, findsWidgets);

    await type(tester, search, 'sant');
    await type(tester, search, 'santo numero 12');
    expect(results, findsWidgets);
    await answer(tester, app, 'sant');
    await answer(tester, app, 'santo numero 12');
    expect(tester.widget<SongResult>(results.first).match.song.id, 'song-12');
    await type(tester, search, '');
    expect(results, findsNothing);
  });

  testWidgets('052 CA-11 a failure is said', (tester) async {
    final app = _SlowApp();
    await app.open(tester);
    await openStep(tester, ServiceStep.music);
    final search = keyed('song-search');
    app._slow.failsToSearch = true;
    await type(tester, search, 'otra');
    app._slow.waiting['otra']?.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('No se pudo buscar. Intenta de nuevo.'), findsOneWidget);
  });

  testWidgets('052 CA-11 a song that is already added says so', (tester) async {
    await ServiceApp().open(tester);
    await openStep(tester, ServiceStep.music);
    await write(tester, 'song-search', 'cantare');
    await tapAndSettle(tester, results);
    await write(tester, 'song-search', 'cantare');
    expect(results, findsNothing);
    expect(find.text('Ya está en este servicio.'), findsOneWidget);
  });
}
