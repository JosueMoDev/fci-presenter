import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';

const _song = Song(id: 'song', title: 'Canta', lyrics: 'Uno\n\nDos');

void main() {
  late FakeSongRepository songs;

  Future<void> save(WidgetTester tester) =>
      tapKey(tester, LogicalKeyboardKey.keyS, holding: command);

  Future<void> editSong(WidgetTester tester) async {
    songs = FakeSongRepository([_song]);
    await pumpLibraryApp(tester, songs: songs);
    await tapText(tester, 'Canta');
    await tapText(tester, 'Editar');
    await tapOn(tester, find.byKey(const ValueKey('editor-title')));
  }

  testWidgets('028 CA-11 the command saves a song', (tester) async {
    await editSong(tester);
    await fillEditor(tester, {'title': 'Nuevo'});

    await save(tester);

    expect(find.byType(Dialog), findsNothing);
    expect((await songs.find('song'))?.title, 'Nuevo');
  });

  testWidgets('028 CA-11 the command saves an announcement', (tester) async {
    final announcements = FakeAnnouncementRepository();
    await pumpLibraryApp(tester, announcements: announcements);
    await openSection(tester, 'announcements');
    await tapText(tester, 'Nuevo anuncio');
    await fillEditor(tester, {'title': 'Ayuno', 'text': 'El viernes'});

    await save(tester);

    expect(find.byType(Dialog), findsNothing);
    expect(announcements.all.single.title, 'Ayuno');
  });

  testWidgets('028 CA-11 what is missing is explained', (tester) async {
    await editSong(tester);
    await fillEditor(tester, {'title': ' '});

    await save(tester);

    expect(find.text('Escribe el título.'), findsOneWidget);
    expect((await songs.find('song'))?.title, 'Canta');
  });

  testWidgets('028 CA-11 Escape closes a form without changes', (tester) async {
    await editSong(tester);

    await tapKey(tester, escapeKey);

    expect(find.byType(Dialog), findsNothing);
    expect(lineTile(1), findsOneWidget);
  });

  testWidgets('028 CA-11 no number of Escapes loses the changes', (
    tester,
  ) async {
    await editSong(tester);
    await fillEditor(tester, {'title': 'Otro'});

    for (var time = 0; time < 5; time++) {
      await tapKey(tester, escapeKey);
      expect(find.text('Otro'), findsOneWidget);
      expect(
        find.text('Hay cambios sin guardar.'),
        time.isEven ? findsOneWidget : findsNothing,
      );
    }
  });
}
