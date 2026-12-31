import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';

import '../../support/focus.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

const _open = Song(
  id: 'open',
  title: 'Abierta',
  artists: ['Marcos Witt'],
  genres: ['Adoración'],
  lyrics: 'Uno\n\nGrande es tu fidelidad',
);
const _artist = Song(
  id: 'artist',
  title: 'Del artista',
  artists: ['Marcos Witt'],
  genres: ['adoracion'],
  lyrics: 'Otra cosa',
);
const _lyric = Song(
  id: 'lyric',
  title: 'De la letra',
  lyrics: 'Señor, grande es tu fidelidad',
);
const _other = Song(id: 'other', title: 'Distinta', lyrics: 'Nada igual');

void main() {
  final section = keyed('related-songs');
  final artist = keyed('related-artist');
  final lyric = keyed('related-lyric');
  final adding = find.byTooltip('Agregar al servicio');

  Future<ServiceApp> openSong(
    WidgetTester tester, {
    List<Song> songs = const [_open, _artist, _lyric, _other],
    ServicePlan plan = const ServicePlan(),
  }) async {
    final app = ServiceApp(songs: songs, plan: plan);
    await app.open(tester, window: const Size(1440, 1200));
    await openSection(tester, 'songs');
    await tapAndSettle(tester, keyed('open-open'));
    return app;
  }

  String? openTitle(ServiceApp app) =>
      app.container.read(openContentProvider)?.title;

  testWidgets('035 CA-01 CA-04 they are below the lines with what they share', (
    tester,
  ) async {
    await openSong(tester);

    expect(
      tester.getTopLeft(artist).dy,
      greaterThan(tester.getBottomLeft(lineTile(2)).dy),
    );
    expect(
      inside(artist, find.text('Marcos Witt · Adoración')),
      findsOneWidget,
    );
    expect(
      inside(lyric, find.text('Letra: «Grande es tu fidelidad»')),
      findsOneWidget,
    );
    expect(tester.getTopLeft(artist).dy, lessThan(tester.getTopLeft(lyric).dy));
    expect(keyed('related-other'), findsNothing);
    expect(keyed('related-open'), findsNothing);
  });

  testWidgets('035 CA-05 opening or adding one keeps what is live', (
    tester,
  ) async {
    final app = await openSong(tester);
    await tapAndSettle(tester, lineTile(1));
    final live = app.live;

    await tapAndSettle(tester, inside(lyric, adding));
    expect(app.service.plan.items.single.content.title, 'De la letra');
    expect(openTitle(app), 'Abierta');
    await tapAndSettle(tester, artist);
    expect(openTitle(app), 'Del artista');
    expect(app.live, live);
  });

  testWidgets('035 CA-06 one in the service says so', (tester) async {
    await openSong(
      tester,
      plan: const ServicePlan().add(_artist.toProjectable()),
    );

    expect(inside(artist, find.text('En Mi servicio')), findsOneWidget);
    expect(inside(artist, adding), findsNothing);
    expect(inside(lyric, adding), findsOneWidget);
  });

  testWidgets('035 CA-01 they also show from Mi servicio', (tester) async {
    final app = ServiceApp(
      songs: const [_open, _artist],
      plan: const ServicePlan().add(_open.toProjectable()),
    );
    await app.open(tester);
    await openStep(tester, ServiceStep.music);
    await tapAndSettle(
      tester,
      inside(planRow(ServiceSection.music, 0), find.text('Abierta')),
    );

    expect(artist, findsOneWidget);
  });

  testWidgets('035 CA-07 with nothing in common it is not there', (
    tester,
  ) async {
    await openSong(tester, songs: const [_open, _other]);

    expect(lineTile(1), findsOneWidget);
    expect(section, findsNothing);
  });

  testWidgets('035 CA-08 it follows the changes of the songs', (tester) async {
    final app = await openSong(tester);
    await app.songs.save(_other.copyWith(artists: ['Marcos Witt']));
    await app.songs.delete('lyric');
    await tester.pumpAndSettle();

    expect(keyed('related-other'), findsOneWidget);
    expect(lyric, findsNothing);
  });

  testWidgets('035 CA-09 everything is done with the keyboard', (tester) async {
    final app = await openSong(tester);
    await tapAndSettle(tester, lineTile(1));
    await tapKey(tester, down);
    expect(app.liveText, 'Grande es tu fidelidad');

    await tabTo(tester, artist);
    await tab(tester);
    await tapKey(tester, enter);
    expect(app.service.plan.items.single.content.title, 'Del artista');
    expect(isFocused(artist), isTrue);
    expect(app.liveText, 'Grande es tu fidelidad');

    await tapKey(tester, down, holding: LogicalKeyboardKey.shiftLeft);
    expect(isFocused(lyric), isTrue);
    await tapKey(tester, enter);
    expect(openTitle(app), 'De la letra');
    expect(app.liveText, 'Grande es tu fidelidad');
  });

  testWidgets('035 CA-10 with 2000 songs the lines are there at once', (
    tester,
  ) async {
    final app = await openSong(
      tester,
      songs: [
        _open,
        for (var number = 0; number < 2000; number++)
          Song(
            id: 's$number',
            title: 'Canto $number',
            genres: const ['Adoración'],
            lyrics: 'Letra $number',
          ),
      ],
    );
    await goBack(tester);
    await tester.tap(keyed('open-open'));
    await tester.pump();
    expect(lineTile(1), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('Adoración'), findsNWidgets(5));
    expect(openTitle(app), 'Abierta');
  });
}
