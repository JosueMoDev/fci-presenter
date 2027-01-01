import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

const _song = Song(id: 'song', title: 'Canta', lyrics: 'Uno\n\nDos');
final ServicePlan _saved = const ServicePlan().add(_song.toProjectable());

Finder get _planItem => find.byKey(const ValueKey('plan-music-0'));

void main() {
  testWidgets('the saved service comes back when the app opens', (
    tester,
  ) async {
    await pumpLibraryApp(tester, service: FakeServicePlanRepository(_saved));
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.music);

    expect(_planItem, findsOneWidget);
  });

  testWidgets('removing from the service keeps the song in the library', (
    tester,
  ) async {
    final songs = FakeSongRepository([_song]);
    final service = FakeServicePlanRepository();
    await pumpLibraryApp(tester, songs: songs, service: service);

    await tapOn(tester, find.byTooltip('Agregar al servicio'));
    expect(service.saved, _saved.items);

    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.music);
    await tapOn(tester, find.byTooltip('Quitar del servicio'));
    expect(service.saved, isEmpty);
    expect(await songs.find('song'), _song);
  });

  testWidgets('finishing asks first and can be recovered', (tester) async {
    final service = FakeServicePlanRepository(_saved);
    await pumpLibraryApp(tester, service: service);
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.music);

    await tapText(tester, 'Finalizar servicio');
    await tapText(tester, 'Cancelar');
    expect(service.finishedTimes, 0);
    expect(_planItem, findsOneWidget);

    await tapText(tester, 'Finalizar servicio');
    await tapText(tester, 'Finalizar');
    expect(service.finishedTimes, 1);
    expect(_planItem, findsNothing);

    await tapText(tester, 'Recuperar el anterior');
    expect(find.text('Recuperar el anterior'), findsNothing);
  });

  testWidgets('finishing leaves only the background', (tester) async {
    await pumpLibraryApp(
      tester,
      songs: FakeSongRepository([_song]),
      service: FakeServicePlanRepository(_saved),
    );
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.music);
    await tapOn(tester, _planItem);
    await tapOn(tester, lineTile(2));
    expect(liveText(tester), 'Dos');
    await goBack(tester);

    await tapText(tester, 'Finalizar servicio');
    await tapText(tester, 'Finalizar');

    expect(liveText(tester), isNull);
  });

  testWidgets('there is nothing to finish in an empty service', (tester) async {
    final service = FakeServicePlanRepository();
    await pumpLibraryApp(tester, service: service);
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.music);

    await tapText(tester, 'Finalizar servicio');

    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('says when the service could not be saved', (tester) async {
    final service = FakeServicePlanRepository()..fails = true;
    await pumpLibraryApp(
      tester,
      songs: FakeSongRepository([_song]),
      service: service,
    );

    await tapOn(tester, find.byTooltip('Agregar al servicio'));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo guardar Mi servicio.'), findsOneWidget);
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.music);
    expect(find.textContaining('guardar o abrir'), findsOneWidget);
    expect(_planItem, findsOneWidget);
  });
}
