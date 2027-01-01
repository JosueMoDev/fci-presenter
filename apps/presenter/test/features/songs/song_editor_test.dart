import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

const _song = Song(
  id: 'song',
  title: 'Canta',
  lyrics: 'Uno\n\nDos',
  artists: ['Ana', 'Luis'],
);

Future<void> _editSong(WidgetTester tester) async {
  await tapText(tester, 'Canta');
  await tapText(tester, 'Editar');
}

void main() {
  testWidgets('writes, saves, finds and projects a new song', (tester) async {
    await pumpLibraryApp(tester);
    expect(find.textContaining('Aún no hay canciones'), findsOneWidget);

    await tapText(tester, 'Nueva canción');
    await fillEditor(tester, {
      'title': 'Mi canción',
      'artists': 'Ana, Luis',
      'text': 'Primera frase\nSegunda frase\n\nMi corazón canta',
    });
    expect(previewLine(2), findsOneWidget);
    expect(previewLine(3), findsNothing);
    await tapText(tester, 'Guardar');
    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(lineTile(2), findsOneWidget);
    expect(liveText(tester), isNull);
    await goBack(tester);
    expect(find.text('Ana, Luis'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'corazon');
    await tester.pumpAndSettle();
    await tapOn(tester, find.byTooltip('Proyectar esta línea'));
    expect(liveText(tester), 'Mi corazón canta');
  });

  testWidgets('an open song shows its artist, also after changing it', (
    tester,
  ) async {
    final artists = find.byKey(const ValueKey('open-song-artists'));
    await pumpLibraryApp(tester, songs: FakeSongRepository([_song]));
    await _editSong(tester);
    await fillEditor(tester, {'artists': 'Ana'});
    await tapText(tester, 'Guardar');
    expect(tester.widget<Text>(artists).data, 'Ana');

    await tapText(tester, 'Editar');
    await fillEditor(tester, {'artists': 'Luis'});
    await tapText(tester, 'Guardar');
    expect(tester.widget<Text>(artists).data, 'Luis');
    expect(
      find.textContaining(RegExp('línea', caseSensitive: false)),
      findsNothing,
    );
  });

  testWidgets('explains what is missing and keeps what was written', (
    tester,
  ) async {
    await pumpLibraryApp(tester);
    await tapText(tester, 'Nueva canción');

    await fillEditor(tester, {'text': 'Una letra'});
    await tapText(tester, 'Guardar');
    expect(find.text('Escribe el título.'), findsOneWidget);
    expect(previewLine(1), findsOneWidget);

    await fillEditor(tester, {'title': 'Título', 'text': ' '});
    await tapText(tester, 'Guardar');
    expect(find.text('Escribe o pega la letra.'), findsOneWidget);
  });

  testWidgets('a failure while saving does not lose the song', (tester) async {
    final songs = FakeSongRepository()..failsToSave = true;
    await pumpLibraryApp(tester, songs: songs);
    await tapText(tester, 'Nueva canción');
    await fillEditor(tester, {'title': 'Título', 'text': 'Letra'});

    await tapText(tester, 'Guardar');
    expect(find.textContaining('No se pudo guardar'), findsOneWidget);

    songs.failsToSave = false;
    await tapText(tester, 'Guardar');
    await tester.tap(find.byTooltip('Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(lineTile(1), findsOneWidget);
  });

  testWidgets('editing changes the panel and the plan, not what is live', (
    tester,
  ) async {
    await pumpLibraryApp(tester, songs: FakeSongRepository([_song]));
    await tapOn(tester, find.byTooltip('Agregar al servicio'));
    await tapOn(tester, find.byKey(const ValueKey('open-song')));
    await tapOn(tester, lineTile(1));
    final before = shownState(tester);

    await tapText(tester, 'Editar');
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Ana, Luis'),
      ),
      findsOneWidget,
    );
    await fillEditor(tester, {'title': 'Nuevo', 'text': 'Cero\n\nUno\n\nDos'});
    await tapText(tester, 'Guardar');

    expect(shownState(tester), before);
    expect(tester.widget<ListTile>(lineTile(1)).selected, isFalse);
    expect(lineTile(3), findsOneWidget);
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.music);
    expect(find.text('Nuevo'), findsOneWidget);
  });

  testWidgets('asks before discarding changes', (tester) async {
    await pumpLibraryApp(tester, songs: FakeSongRepository([_song]));

    await _editSong(tester);
    await tapText(tester, 'Cancelar');
    expect(find.byType(Dialog), findsNothing);

    await tapText(tester, 'Editar');
    await fillEditor(tester, {'title': 'Otro'});
    await tapText(tester, 'Cancelar');
    await tapText(tester, 'Seguir editando');
    expect(find.text('Otro'), findsOneWidget);

    await tapText(tester, 'Cancelar');
    await tapText(tester, 'Descartar cambios');
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Canta'), findsOneWidget);
  });

  testWidgets('keys typed in the editor never reach the screen', (
    tester,
  ) async {
    await pumpLibraryApp(tester, songs: FakeSongRepository([_song]));
    await tapOn(tester, find.byKey(const ValueKey('open-song')));
    await tapOn(tester, lineTile(1));
    final before = shownState(tester);
    await tapText(tester, 'Editar');

    await pressHideText(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.digit2, character: '2');

    expect(shownState(tester), before);
  });
}
