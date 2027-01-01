import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/songs/song_import_providers.dart';

import '../../support/fake_assets.dart';
import '../../support/focus.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/real_fonts.dart';
import '../../support/service_app.dart';

Map<String, Object?> _song(String id, {String? lyrics}) => {
  'id': id,
  'title': 'Canción $id',
  'lyrics': lyrics ?? 'Letra de $id',
};

Uint8List _bytes(List<Object?> songs) => utf8.encode(
  jsonEncode({'format': 'fci-songs', 'version': 1, 'songs': songs}),
);

void main() {
  late ServiceApp app;

  setUpAll(() async {
    await FakeAssets.prepare();
    await loadRealFonts();
  });
  setUp(() => app = ServiceApp());

  final button = keyed('import-songs');
  final dialog = keyed('song-import');

  Future<int> count() async => (await app.songs.all()).length;

  Future<void> openFile(
    WidgetTester tester,
    Uint8List bytes, {
    Size window = const Size(1440, 900),
  }) async {
    app.songFiles = [XFile.fromData(bytes, name: 'canciones.json')];
    await app.open(tester, window: window);
    await openSection(tester, 'songs');
    await tapAndSettle(tester, button);
  }

  testWidgets('044 CA-02 CA-03 it shows a summary before saving', (
    tester,
  ) async {
    final before = await count();
    await openFile(
      tester,
      _bytes([
        _song('uno'),
        _song('dos'),
        {
          'id': praise.id,
          'title': praise.title,
          'lyrics': 'Otra versión de la letra',
        },
        _song('mala', lyrics: ''),
      ]),
    );
    final shown = app.live;
    expect(find.text('2 canciones nuevas.'), findsOneWidget);
    expect(
      find.text('1 ya está en tu biblioteca. No se cambia.'),
      findsOneWidget,
    );
    expect(find.text('Canción mala: le falta la letra'), findsOneWidget);
    await tapAndSettle(tester, inside(dialog, find.text('Cancelar')));
    expect(await count(), before);

    await tapAndSettle(tester, button);
    await tapAndSettle(tester, inside(dialog, find.text('Importar')));
    expect(dialog, findsNothing);
    expect(find.text('Se importaron 2 canciones.'), findsOneWidget);
    expect(await count(), before + 2);
    expect(app.live, shown);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tapAndSettle(tester, button);
    expect(find.text('No hay canciones nuevas.'), findsOneWidget);
    expect(inside(dialog, find.text('Importar')), findsNothing);
    await tapAndSettle(tester, inside(dialog, find.text('Cerrar')));
    expect(await count(), before + 2);

    await openSection(tester, 'songs');
    expect(keyed('open-uno'), findsOneWidget);
  });

  testWidgets('044 CA-07 another file is explained', (tester) async {
    await openFile(tester, utf8.encode('hola'));
    expect(dialog, findsNothing);
    expect(
      find.textContaining('no es un archivo de canciones de esta app.'),
      findsOneWidget,
    );
    expect(tester.widget<OutlinedButton>(button).onPressed, isNotNull);
  });

  testWidgets('044 choosing no file changes nothing', (tester) async {
    await app.open(tester);
    await openSection(tester, 'songs');
    await tapAndSettle(tester, button);
    expect(dialog, findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('044 a failure while saving is said and can be retried', (
    tester,
  ) async {
    await openFile(tester, _bytes([_song('uno')]));
    app.songs.failsToSave = true;
    await tapAndSettle(tester, inside(dialog, find.text('Importar')));
    expect(
      find.text('No se pudieron guardar. Tu biblioteca quedó como estaba.'),
      findsOneWidget,
    );
    app.songs.failsToSave = false;
    await tapAndSettle(tester, inside(dialog, find.text('Importar')));
    expect(find.text('Se importó 1 canción.'), findsOneWidget);
  });

  testWidgets('044 the keyboard is enough, also in a small window', (
    tester,
  ) async {
    final before = await count();
    app.songFiles = [
      XFile.fromData(
        _bytes([
          _song('uno'),
          for (var index = 0; index < 60; index++) _song('$index', lyrics: ''),
        ]),
        name: 'canciones.json',
      ),
    ];
    await app.open(tester, window: const Size(800, 700));
    await openSection(tester, 'songs');
    await tabTo(tester, button);
    await tapKey(tester, enter);
    expect(find.text('60 no se pueden leer:'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tapKey(tester, LogicalKeyboardKey.enter);
    expect(await count(), before + 1);
  });

  test('044 CA-08 the file is read away from the panel', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final songs = await container.read(readSongImportProvider)(
      _bytes([_song('uno')]),
      const [],
    );
    expect(songs?.newSongs.single.title, 'Canción uno');
  });
}
