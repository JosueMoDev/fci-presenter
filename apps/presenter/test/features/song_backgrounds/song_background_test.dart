import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/electron/output_content.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/song_backgrounds/song_backgrounds_notifier.dart';
import 'package:presenter/features/song_backgrounds/widgets/motion_card.dart';
import 'package:presenter/features/song_backgrounds/widgets/song_background_dialog.dart';
import 'package:presenter/features/themes/background_group_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_display_gateway.dart';
import '../../support/focus.dart';
import '../../support/library_app.dart';
import '../../support/marks.dart';
import '../../support/real_fonts.dart';
import '../../support/service_app.dart';

const _names = {'a.jpg', 'b.jpg', 'c.jpg'};
const _half = Duration(seconds: 30);
const _side = Output(id: 'side', name: 'Lateral', width: 1920, height: 1080);
const _passage = ProjectableContent(
  origin: ContentOrigin(module: BibleChapter.module, id: '7/JHN.3.16'),
  title: 'Juan 3:16 · ABC',
  fragments: [Fragment(id: '16', text: 'Porque de tal manera amó Dios')],
);

void main() {
  late DateTime now;
  late FakeAssets assets;
  late ServiceApp app;

  setUpAll(() async {
    await FakeAssets.prepare();
    await loadRealFonts();
  });
  setUp(() {
    now = DateTime(2027, 1, 1, 10);
    assets = FakeAssets()
      ..folders[FakeAssets.defaultFolder] = {..._names, 'general.jpg'};
    app = ServiceApp(assets: assets, time: () => now);
  });

  final button = keyed('song-background');
  final save = keyed('save-song-background');
  final song = praise.toProjectable();
  final other = faithful.toProjectable();

  final motion = SongBackground.motion(
    MotionBackground(
      motion: BackgroundMotion.circle,
      tempo: Tempo(startedAt: DateTime(2027), beatsPerMinute: 120),
    ),
  );

  SongBackground images({
    Iterable<String> names = _names,
    BackgroundPace pace = BackgroundPace.halfMinute,
  }) => SongBackground.images(BackgroundGroup(images: [...names], pace: pace));

  Future<void> open(
    WidgetTester tester, {
    Size window = const Size(1440, 900),
  }) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await app.open(tester, window: window);
  }

  SongBackground? chosen([Song song = praise]) =>
      app.container.read(songBackgroundsProvider)[song.id];

  OutputContent output([String id = 'hall']) =>
      OutputContent.of(app.container, id);

  String? shown([String id = 'hall']) => output(id).imageName;

  Future<void> wait(WidgetTester tester, Duration duration) async {
    await tester.pump(duration);
    await tester.pump();
  }

  Future<void> project(
    WidgetTester tester,
    ProjectableContent content, [
    int line = 0,
  ]) async {
    app.container
        .read(projectionProvider.notifier)
        .project(content, content.fragments[line]);
    await tester.pumpAndSettle();
  }

  Future<void> clear(WidgetTester tester) async {
    app.container.read(projectionProvider.notifier).clear();
    await tester.pumpAndSettle();
  }

  Future<void> useGeneral(WidgetTester tester) async {
    final isShown = app.container
        .read(backgroundGroupProvider.notifier)
        .useOnly('general.jpg');
    await tester.pumpAndSettle();
    expect(await isShown, isTrue);
  }

  Future<void> choose(
    WidgetTester tester,
    SongBackground? background, [
    Song song = praise,
  ]) async {
    final isSaved = app.container
        .read(songBackgroundsProvider.notifier)
        .choose(song.id, background);
    await tester.pumpAndSettle();
    expect(await isSaved, isTrue);
  }

  Future<void> openWindow(
    WidgetTester tester, [
    ProjectableContent? content,
  ]) async {
    app.container.read(openContentProvider.notifier).open(content ?? song);
    await tester.pumpAndSettle();
    await tapAndSettle(tester, button);
  }

  Future<void> select(WidgetTester tester, String kind) =>
      tapAndSettle(tester, keyed('song-background-$kind'));

  testWidgets('050 CA-01 each option shows only its own', (tester) async {
    await open(tester);
    await openWindow(tester);
    final cards = find.byType(MotionCard);
    expect(find.text('Fondo de la canción'), findsOneWidget);
    expect(find.textContaining('usa el fondo general'), findsOneWidget);
    expect(cards, findsNothing);
    expect(keyed('image-a.jpg'), findsNothing);

    await select(tester, 'motion');
    expect(cards, findsNWidgets(4));
    for (final name in ['Barras', 'Onda', 'Círculo', 'Espejo']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(keyed('rhythm-tap'), findsOneWidget);
    expect(keyed('image-a.jpg'), findsNothing);
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await select(tester, 'media');
    expect(cards, findsNothing);
    for (final name in _names) {
      expect(keyed('image-$name'), findsOneWidget);
    }
    expect(find.text('Agregar imágenes'), findsOneWidget);
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
  });

  testWidgets('050 CA-02 CA-08 each song saves its own', (tester) async {
    await open(tester);
    await useGeneral(tester);
    final live = app.live;
    await openWindow(tester);
    await select(tester, 'media');
    await tapAndSettle(tester, keyed('image-a.jpg'));
    expect(keyed('pace-eachLine'), findsNothing);
    await tapAndSettle(tester, keyed('image-b.jpg'));
    await tapAndSettle(tester, keyed('pace-eachLine'));
    expect(chosen(), isNull);
    await tapAndSettle(tester, save);
    expect(find.byType(SongBackgroundDialog), findsNothing);
    final saved = images(
      names: ['a.jpg', 'b.jpg'],
      pace: BackgroundPace.eachLine,
    );
    expect(chosen(), saved);

    await openWindow(tester, other);
    await select(tester, 'motion');
    await tapAndSettle(tester, keyed('motion-mirror'));
    await tapAndSettle(tester, save);
    expect(chosen(faithful), isA<SongMotion>());
    expect(chosen(), saved);
    expect(app.live, live);

    await openWindow(tester);
    expect(find.text('2 elegidas'), findsOneWidget);
    await select(tester, 'none');
    await tapAndSettle(tester, find.text('Cancelar'));
    expect(chosen(), saved);
    await tapAndSettle(tester, button);
    await select(tester, 'none');
    await tapAndSettle(tester, save);
    expect(chosen(), isNull);
    expect(chosen(faithful), isNotNull);
    await project(tester, song);
    expect(shown(), 'general.jpg');
  });

  testWidgets('050 CA-08 if it cannot be saved it stays open', (tester) async {
    await open(tester);
    await openWindow(tester);
    await select(tester, 'motion');
    await tapAndSettle(tester, keyed('motion-bars'));
    app.songs.failsToSave = true;
    await tapAndSettle(tester, save);
    expect(find.text('No se pudo guardar. Intenta de nuevo.'), findsOneWidget);
    expect(chosen(), isNull);
  });

  testWidgets('050 CA-03 CA-06 without a choice it uses the general one', (
    tester,
  ) async {
    await open(tester);
    await choose(tester, motion, faithful);
    await project(tester, song);
    expect(shown(), isNull);
    expect(output().motion, isNull);
    app.container
        .read(outputBackgroundProvider.notifier)
        .select(OutputBackgroundStyle.night);
    expect(output().background, OutputBackgroundStyle.night);
    await useGeneral(tester);
    expect(shown(), 'general.jpg');
  });

  testWidgets('050 CA-04 CA-06 the drawing comes and goes with the song', (
    tester,
  ) async {
    await open(tester);
    await useGeneral(tester);
    await choose(tester, motion);
    expect(output().motion, isNull);
    await project(tester, song);
    expect(output().motion?.motion, BackgroundMotion.circle);
    expect(output().motion?.tempo.beatsPerMinute, 120);
    expect(shown(), 'general.jpg');
    final live = app.live;
    await choose(tester, images(names: ['a.jpg']));
    expect(output().motion, isNull);
    expect(shown(), 'a.jpg');
    expect(app.live, live);
    await project(tester, _passage);
    expect(shown(), 'general.jpg');
    await project(tester, song);
    expect(shown(), 'a.jpg');
    await clear(tester);
    expect(shown(), 'general.jpg');
  });

  testWidgets('050 CA-04 the rhythm is tapped and kept', (tester) async {
    await open(tester);
    await openWindow(tester);
    await select(tester, 'motion');
    await tapAndSettle(tester, keyed('motion-wave'));
    expect(find.text('Ritmo tranquilo'), findsOneWidget);
    for (var tap = 1; tap <= 4; tap++) {
      now = now.add(const Duration(milliseconds: 600));
      await tapAndSettle(tester, keyed('rhythm-tap'));
      if (tap < 4) expect(find.text('$tap de 4'), findsOneWidget);
    }
    expect(find.text('100 pulsos por minuto'), findsOneWidget);
    await tapAndSettle(tester, save);
    final saved = switch (chosen()) {
      SongMotion(:final motion) => motion,
      _ => null,
    };
    expect(saved?.motion, BackgroundMotion.wave);
    expect(saved?.tempo.beatsPerMinute, closeTo(100, 0.01));

    await tapAndSettle(tester, button);
    expect(find.text('100 pulsos por minuto'), findsOneWidget);
    await tapAndSettle(tester, keyed('rhythm-calm'));
    expect(find.text('Ritmo tranquilo'), findsOneWidget);
  });

  testWidgets('050 CA-05 several change only while the song is live', (
    tester,
  ) async {
    await open(tester);
    await choose(tester, images());
    await project(tester, song);
    final live = app.live;
    final seen = [shown()];
    for (var turn = 0; turn < 5; turn++) {
      await wait(tester, _half);
      seen.add(shown());
      expect(seen[turn + 1], isNot(seen[turn]));
    }
    expect(seen.take(3).toSet(), _names);
    expect(app.live, live);
    await clear(tester);
    await wait(tester, _half * 4);
    expect(shown(), isNull);
  });

  testWidgets('050 CA-05 with each line, and a single one stays', (
    tester,
  ) async {
    await open(tester);
    await choose(tester, images(pace: BackgroundPace.eachLine));
    await project(tester, song);
    final first = shown();
    expect(first, isIn(_names));
    await wait(tester, _half * 10);
    expect(shown(), first);
    await project(tester, song, 1);
    expect(shown(), isNot(first));

    await choose(
      tester,
      images(names: ['a.jpg'], pace: BackgroundPace.eachLine),
    );
    await project(tester, song);
    expect(shown(), 'a.jpg');
    await project(tester, song, 1);
    expect(shown(), 'a.jpg');
  });

  testWidgets('050 CA-07 a new song opens the window, an edited one does not', (
    tester,
  ) async {
    await pumpLibraryApp(tester);
    await tapText(tester, 'Nueva canción');
    await fillEditor(tester, {'title': 'Gracias', 'text': 'Uno'});
    await tapText(tester, 'Guardar');
    expect(find.byType(SongBackgroundDialog), findsOneWidget);
    expect(find.textContaining('usa el fondo general'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Cerrar'));
    expect(find.byType(SongBackgroundDialog), findsNothing);

    await tapText(tester, 'Editar');
    await fillEditor(tester, {'title': 'Muchas gracias'});
    await tapText(tester, 'Guardar');
    expect(find.byType(SongBackgroundDialog), findsNothing);
  });

  testWidgets('050 CA-09 it comes back, also after moving the folder', (
    tester,
  ) async {
    await open(tester);
    await choose(tester, images(names: ['a.jpg', 'b.jpg']));
    await choose(tester, motion, faithful);
    final before = app.container;
    await app.open(tester);
    before.dispose();
    expect(chosen(), images(names: ['a.jpg', 'b.jpg']));
    expect(chosen(faithful), motion);

    assets.renames = {'a.jpg': 'a (2).jpg', 'b.jpg': 'b (2).jpg'};
    await project(tester, song);
    final moved = app.container
        .read(assetFolderProvider.notifier)
        .moveTo(
          const AppSettings(assetLocation: AssetLocation(path: '/Volumes/USB')),
          (_) {},
        );
    await tester.pumpAndSettle();
    expect(await moved, MoveOutcome.moved);
    expect(chosen(), images(names: ['a (2).jpg', 'b (2).jpg']));
    expect(app.songs.savedBackgrounds[praise.id], chosen());
    await wait(tester, _half);
    expect(shown(), endsWith('(2).jpg'));
  });

  testWidgets('050 a damaged image gives way to the general one', (
    tester,
  ) async {
    await open(tester);
    await useGeneral(tester);
    assets.damaged.addAll(['a.jpg', 'b.jpg']);
    await choose(tester, images());
    await project(tester, song);
    expect(shown(), 'c.jpg');
    await choose(tester, images(names: ['a.jpg', 'b.jpg']));
    expect(shown(), 'general.jpg');
    app.container.read(openContentProvider.notifier).open(song);
    await tester.pumpAndSettle();
    expect(find.textContaining('No se pudo abrir el fondo'), findsOneWidget);
  });

  testWidgets('050 an image of a song says who uses it', (tester) async {
    await open(tester);
    await choose(tester, images(names: ['a.jpg']));
    await tapAndSettle(tester, keyed('background-image'));
    final trash = inside(keyed('image-a.jpg'), find.byType(IconButton));
    expect(tester.widget<IconButton>(trash).onPressed, isNull);
    expect(find.byTooltip(RegExp('La usa «${praise.title}»')), findsOneWidget);
    final free = inside(keyed('image-b.jpg'), find.byType(IconButton));
    expect(tester.widget<IconButton>(free).onPressed, isNotNull);
  });

  testWidgets('050 CA-11 apart, each screen has the one of its song', (
    tester,
  ) async {
    await open(tester);
    app.gateway.connect([hall, _side]);
    await tester.pumpAndSettle();
    await app.container.read(outputsProvider.notifier).toggle(_side);
    await tester.pumpAndSettle();
    await choose(tester, images());
    await choose(tester, images(names: ['general.jpg']), faithful);
    await project(tester, other);
    app.container
        .read(apartOutputsProvider.notifier)
        .project('side', song, song.fragments.first);
    await tester.pumpAndSettle();
    final first = shown('side');
    expect(first, isIn(_names));
    expect(shown(), 'general.jpg');
    await wait(tester, _half);
    expect(shown('side'), isNot(first));
    expect(shown(), 'general.jpg');
  });

  testWidgets('051 CA-02 CA-07 the drawing goes over the general image', (
    tester,
  ) async {
    await open(tester);
    await useGeneral(tester);
    await choose(tester, motion);
    await project(tester, song);
    expect(output().motion?.motion, BackgroundMotion.circle);
    expect(shown(), 'general.jpg');

    assets.damaged.add('a.jpg');
    await choose(
      tester,
      SongBackground.motion(
        switch (motion) {
          SongMotion(:final motion) => motion,
          _ => throw StateError('No motion'),
        },
        behind: const BackgroundGroup(
          images: ['a.jpg'],
          pace: BackgroundPace.halfMinute,
        ),
      ),
    );
    expect(output().motion, isNotNull);
    expect(shown(), 'general.jpg');
  });

  testWidgets('051 CA-03 CA-04 a drawing over the images of the song', (
    tester,
  ) async {
    await open(tester);
    await openWindow(tester);
    await select(tester, 'motion');
    await tapAndSettle(tester, keyed('motion-mirror'));
    await tapAndSettle(tester, keyed('behind-images'));
    await tapAndSettle(tester, keyed('image-a.jpg'));
    await tapAndSettle(tester, keyed('image-b.jpg'));
    expect(find.text('2 elegidas'), findsOneWidget);
    await tapAndSettle(tester, keyed('behind-done'));
    expect(find.text('2 imágenes'), findsOneWidget);
    await tapAndSettle(tester, save);
    expect(chosen()?.imageNames, ['a.jpg', 'b.jpg']);
    expect(SongBackground.tryFromJson(chosen()?.toJson()), chosen());

    await project(tester, song);
    final first = shown();
    final tempo = output().motion?.tempo;
    expect(first, isIn(_names));
    expect(tempo, isNotNull);
    await wait(tester, _half);
    expect(shown(), isNot(first));
    expect(output().motion?.tempo, tempo);

    await openWindow(tester);
    await tapAndSettle(tester, keyed('behind-general'));
    await tapAndSettle(tester, save);
    expect(chosen()?.imageNames, isEmpty);
    expect(output().motion, isNotNull);
    expect(shown(), isNull);
  });

  testWidgets('050 CA-12 the keyboard is enough', (tester) async {
    await open(tester);
    app.container.read(openContentProvider.notifier).open(song);
    await tester.pumpAndSettle();
    Future<void> activate(Finder finder) async {
      await tabTo(tester, finder);
      await tapKey(tester, enter);
      await tester.pumpAndSettle();
    }

    await activate(button);
    await activate(keyed('song-background-motion'));
    await activate(inside(keyed('motion-bars'), find.byType(InkWell)));
    await activate(save);
    expect(chosen(), isA<SongMotion>());
  });

  for (final window in const [Size(800, 700), Size(1032, 700)]) {
    testWidgets('050 CA-12 everything fits in $window', (tester) async {
      await open(tester, window: window);
      await openWindow(tester);
      for (final kind in ['motion', 'media', 'none']) {
        await select(tester, kind);
        expect(save.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      await select(tester, 'motion');
      await tapAndSettle(tester, keyed('behind-images'));
      expect(keyed('behind-done').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
