import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/features/assets/widgets/image_gallery_dialog.dart';
import 'package:presenter/features/projection/projection_screen.dart';
import 'package:presenter/features/projection/session_keeper.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/widgets/background_swatch.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_bible.dart';
import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

class _MemorySession implements SessionStore {
  Session? session;

  @override
  Future<Session?> load() async => session;

  @override
  Future<void> save(Session session) async => this.session = session;
}

void main() {
  late FakeAssets assets;

  setUpAll(FakeAssets.prepare);
  setUp(() => assets = FakeAssets());

  Future<void> openApp(WidgetTester tester) => pumpLibraryApp(
    tester,
    assets: assets,
    songs: FakeSongRepository([shortSongEntity]),
  );

  Future<void> openGallery(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('background-image')));
    await tester.pumpAndSettle();
  }

  Finder tile(String name) => find.byKey(ValueKey('image-$name'));

  Finder trashOf(String name) =>
      find.descendant(of: tile(name), matching: find.byType(IconButton));

  Future<void> use(WidgetTester tester, String name) async {
    await openGallery(tester);
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  OutputView shown(WidgetTester tester) =>
      tester.widget<OutputView>(find.byType(OutputView).first);

  BackgroundImage? chosen(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ProjectionScreen)))
          .read(backgroundImageProvider);

  testWidgets('CA-01 the image button takes the place of black', (
    tester,
  ) async {
    await openApp(tester);
    expect(find.byTooltip('Negro'), findsNothing);
    expect(
      find.byType(BackgroundSwatch),
      findsNWidgets(OutputBackgroundStyle.values.length + 1),
    );

    await openGallery(tester);
    expect(tile('cielo.jpg'), findsOneWidget);
    expect(tile('mar.png'), findsOneWidget);
  });

  testWidgets('CA-02 CA-03 CA-10 adds images and explains the rejected', (
    tester,
  ) async {
    assets
      ..folders[FakeAssets.defaultFolder] = {}
      ..damaged.add('rota.jpg')
      ..nextFiles = [
        pickedFile('sol.jpg'),
        pickedFile('rota.jpg'),
        pickedFile('carta.pdf'),
      ];
    await openApp(tester);
    await openGallery(tester);
    expect(find.text('Todavía no hay imágenes.'), findsOneWidget);

    await tapText(tester, 'Agregar imágenes');

    expect(assets.current, {'sol.jpg'});
    expect(tile('sol.jpg'), findsOneWidget);
    expect(
      find.textContaining('No se pudo agregar: rota.jpg, carta.pdf'),
      findsOneWidget,
    );
    expect(chosen(tester), isNull);
  });

  testWidgets('CA-04 choosing an image shows it and closes', (tester) async {
    await openApp(tester);
    await openContent(tester, shortSong);
    await tapOn(tester, lineTile(2));
    final live = shownState(tester);

    await use(tester, 'mar.png');

    expect(find.byType(ImageGalleryDialog), findsNothing);
    expect(shown(tester).image, isNotNull);
    expect(shownState(tester), live);
    expect(find.text('Imagen'), findsOneWidget);
    expect(find.text('mar.png'), findsNothing);

    await tester.tap(find.byTooltip('Noche'));
    await tester.pumpAndSettle();
    expect(shown(tester).image, isNull);
    expect(shown(tester).background, OutputBackgroundStyle.night);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CA-07 moving through the lines never loads it again', (
    tester,
  ) async {
    await openApp(tester);
    await openContent(tester, shortSong);
    await tapOn(tester, lineTile(1));
    await use(tester, 'mar.png');
    final image = shown(tester).image;

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);

    expect(shown(tester).image, same(image));
    expect(assets.calls.where((call) => call.startsWith('read')), hasLength(1));
  });

  testWidgets('CA-09 a damaged image keeps the one in use', (tester) async {
    assets.damaged.add('mar.png');
    await openApp(tester);
    await use(tester, 'cielo.jpg');
    final image = shown(tester).image;

    await use(tester, 'mar.png');

    expect(find.text('No se pudo abrir mar.png.'), findsOneWidget);
    expect(shown(tester).image, same(image));
    expect(chosen(tester)?.name, 'cielo.jpg');
  });

  testWidgets('CA-11 the keys do not project under the gallery', (
    tester,
  ) async {
    await openApp(tester);
    await openContent(tester, shortSong);
    await tapOn(tester, lineTile(1));
    final live = shownState(tester);
    await openGallery(tester);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.keyT, character: 't');

    expect(shownState(tester), live);
  });

  testWidgets('CA-12 deletes after confirming, never the one in use', (
    tester,
  ) async {
    await openApp(tester);
    await use(tester, 'cielo.jpg');
    await openGallery(tester);

    expect(tester.widget<IconButton>(trashOf('cielo.jpg')).onPressed, isNull);
    await tester.tap(trashOf('mar.png'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Cancelar');
    expect(assets.current, contains('mar.png'));

    await tester.tap(trashOf('mar.png'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Borrar');
    expect(assets.current, {'cielo.jpg'});
    expect(tile('mar.png'), findsNothing);
  });

  testWidgets('CA-02 an unavailable folder is explained', (tester) async {
    assets.unavailable.add(FakeAssets.defaultFolder);
    await openApp(tester);

    await openGallery(tester);

    expect(find.textContaining('Revísala en Ajustes'), findsOneWidget);
  });

  testWidgets('CA-08 the image keeps showing after moving the folder', (
    tester,
  ) async {
    assets
      ..nextLocation = const AssetLocation(path: '/Volumes/USB')
      ..renames = {'mar.png': 'mar (2).png'};
    await openApp(tester);
    await use(tester, 'mar.png');
    final image = shown(tester).image;

    await openSection(tester, 'settings');
    await tapText(tester, 'Cambiar ubicación');
    await tapText(tester, 'Aplicar');
    await tapText(tester, 'Mover');

    expect(shown(tester).image, same(image));
    expect(chosen(tester)?.name, 'mar (2).png');
  });

  group('Reopening the app', () {
    late _MemorySession session;

    setUp(() => session = _MemorySession());

    Future<ProviderContainer> open() async {
      final container = ProviderContainer(
        overrides: [
          ...assets.overrides,
          ...FakeBible().overrides,
          sessionStoreProvider.overrideWithValue(session),
        ],
      );
      addTearDown(container.dispose);
      await keepSession(container);
      await pumpEventQueue();
      return container;
    }

    test('CA-08 the image comes back', () async {
      final before = await open();
      expect(
        await before.read(backgroundImageProvider.notifier).use('mar.png'),
        isTrue,
      );
      await pumpEventQueue();

      final after = (await open()).read(backgroundImageProvider);

      expect(after?.name, 'mar.png');
      expect(after?.image, isNotNull);
    });

    test('CA-09 a missing image is reported and remembered', () async {
      session.session = const Session(
        projection: ProjectionState(),
        background: 'image:borrada.jpg',
      );

      final state = (await open()).read(backgroundImageProvider);

      expect(state?.isMissing, isTrue);
      expect(state?.image, isNull);
      expect(session.session?.background, 'image:borrada.jpg');
    });

    test('CA-01 the old black background becomes purple', () async {
      session.session = const Session(
        projection: ProjectionState(),
        background: 'black',
      );

      expect((await open()).read(backgroundImageProvider), isNull);
    });
  });
}
