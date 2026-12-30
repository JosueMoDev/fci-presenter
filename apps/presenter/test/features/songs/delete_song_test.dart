import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

const _song = Song(id: 'song', title: 'Canta', lyrics: 'Uno\n\nDos');

Future<void> _tapDelete(WidgetTester tester) async {
  await goBack(tester);
  await tester.tap(find.byTooltip('Borrar'));
  await tester.pumpAndSettle();
}

void main() {
  late FakeSongRepository songs;

  Future<void> openLive(WidgetTester tester) async {
    songs = FakeSongRepository([_song]);
    await pumpLibraryApp(tester, songs: songs);
    await tapOn(tester, find.byTooltip('Agregar al servicio'));
    await tapOn(tester, find.byKey(const ValueKey('open-song')));
    await tapOn(tester, lineTile(1));
  }

  Finder confirmButton() => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.text('Borrar'),
  );

  testWidgets('cancelling keeps the song', (tester) async {
    await openLive(tester);

    await _tapDelete(tester);
    expect(find.text('¿Borrar "Canta"?'), findsOneWidget);
    await tapText(tester, 'Cancelar');

    expect(await songs.find('song'), _song);
  });

  testWidgets('deletes from the library and the service, not from the screen', (
    tester,
  ) async {
    await openLive(tester);
    final before = shownState(tester);

    await _tapDelete(tester);
    await tester.tap(confirmButton());
    await tester.pumpAndSettle();

    expect(await songs.find('song'), isNull);
    expect(find.byKey(const ValueKey('open-song')), findsNothing);
    expect(shownState(tester), before);
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.music);
    expect(find.byKey(const ValueKey('plan-music-0')), findsNothing);
  });

  testWidgets('says when it could not be deleted', (tester) async {
    await openLive(tester);
    songs.failsToSave = true;

    await _tapDelete(tester);
    await tester.tap(confirmButton());
    await tester.pumpAndSettle();

    expect(find.textContaining('No se pudo borrar'), findsOneWidget);
    expect(find.byKey(const ValueKey('open-song')), findsOneWidget);
  });
}
