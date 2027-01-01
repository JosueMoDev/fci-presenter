import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/electron/output_content.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/assets/widgets/image_gallery_dialog.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/themes/background_group_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/fake_assets.dart';
import '../../support/focus.dart';
import '../../support/marks.dart';
import '../../support/service_app.dart';

const _names = {'a.jpg', 'b.jpg', 'c.jpg', 'd.jpg'};
const _minute = Duration(minutes: 1);

void main() {
  late FakeAssets assets;
  late ServiceApp app;

  setUpAll(FakeAssets.prepare);
  setUp(() {
    assets = FakeAssets()..folders[FakeAssets.defaultFolder] = {..._names};
    app = ServiceApp(assets: assets);
  });

  BackgroundGroupNotifier groups() =>
      app.container.read(backgroundGroupProvider.notifier);

  BackgroundGroup? group() => app.container.read(backgroundGroupProvider);

  BackgroundImage? background() => app.container.read(backgroundImageProvider);

  String? shown() => background()?.name;

  Future<void> wait(WidgetTester tester, Duration duration) async {
    await tester.pump(duration);
    await tester.pump();
  }

  Future<void> useGroup(
    WidgetTester tester, {
    Iterable<String> names = _names,
    BackgroundPace pace = BackgroundPace.oneMinute,
  }) async {
    final isShown = groups().use(
      BackgroundGroup(images: [...names], pace: pace),
    );
    await tester.pumpAndSettle();
    expect(await isShown, isTrue);
  }

  void project(ProjectableContent content, [int line = 0]) => app.container
      .read(projectionProvider.notifier)
      .project(content, content.fragments[line]);

  Future<void> openGallery(WidgetTester tester) =>
      tapAndSettle(tester, keyed('background-image'));

  Finder tile(String name) => keyed('image-$name');

  FilledButton useButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, 'Usar como fondo'),
  );

  testWidgets('043 CA-01 without Elegir varias one click uses one', (
    tester,
  ) async {
    await app.open(tester);
    await openGallery(tester);
    expect(find.text('Usar como fondo'), findsNothing);
    await tapAndSettle(tester, tile('b.jpg'));
    expect(find.byType(ImageGalleryDialog), findsNothing);
    expect(shown(), 'b.jpg');
    expect(group(), isNull);
    await wait(tester, _minute * 20);
    expect(shown(), 'b.jpg');
  });

  testWidgets('043 CA-02 CA-10 marks several and remembers them', (
    tester,
  ) async {
    await app.open(tester);
    final live = app.live;
    await openGallery(tester);
    await tapAndSettle(tester, find.text('Elegir varias'));
    expect(useButton(tester).onPressed, isNull);
    await tapAndSettle(tester, tile('a.jpg'));
    expect(useButton(tester).onPressed, isNull);
    await tapAndSettle(tester, tile('b.jpg'));
    await tapAndSettle(tester, tile('c.jpg'));
    expect(find.text('3 elegidas'), findsOneWidget);
    await tapAndSettle(tester, tile('a.jpg'));
    expect(find.text('2 elegidas'), findsOneWidget);
    await tapAndSettle(tester, keyed('pace-fiveMinutes'));
    expect(shown(), isNull);

    await tapAndSettle(tester, find.text('Usar como fondo'));
    expect(find.byType(ImageGalleryDialog), findsNothing);
    expect(
      group(),
      const BackgroundGroup(
        images: ['b.jpg', 'c.jpg'],
        pace: BackgroundPace.fiveMinutes,
      ),
    );
    expect(shown(), isIn(['b.jpg', 'c.jpg']));
    expect(find.text('2 imágenes'), findsOneWidget);
    expect(app.live, live);

    await openGallery(tester);
    expect(find.text('2 elegidas'), findsOneWidget);
    expect(
      tester.widget<ChoiceButton>(keyed('pace-fiveMinutes')).isSelected,
      isTrue,
    );
    for (final name in ['b.jpg', 'c.jpg']) {
      final trash = inside(tile(name), find.byType(IconButton));
      expect(tester.widget<IconButton>(trash).onPressed, isNull);
    }
  });

  testWidgets('043 CA-03 cancelling changes nothing', (tester) async {
    await app.open(tester);
    await useGroup(tester);
    final before = (group(), shown());
    await openGallery(tester);
    await tapAndSettle(tester, tile('a.jpg'));
    await tapAndSettle(tester, keyed('pace-halfMinute'));
    await tapAndSettle(tester, find.text('Cancelar'));
    expect(find.text('Elegir varias'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Cerrar'));
    expect((group(), shown()), before);
  });

  for (final pace in BackgroundPace.values) {
    final duration = pace.duration;
    if (duration == null) continue;
    testWidgets('043 CA-04 it changes every ${duration.inSeconds} s', (
      tester,
    ) async {
      await app.open(tester);
      await useGroup(tester, pace: pace);
      final first = shown();
      await wait(tester, duration - const Duration(seconds: 2));
      expect(shown(), first);
      await wait(tester, const Duration(seconds: 2));
      expect(shown(), isNot(first));
    });
  }

  testWidgets('043 CA-05 CA-11 all come out and old ones are freed', (
    tester,
  ) async {
    await app.open(tester);
    int? handles() =>
        FakeAssets.picture.debugGetOpenHandleStackTraces()?.length;
    await useGroup(tester);
    await wait(tester, Duration.zero);
    final open = handles();
    final seen = [shown()];
    for (var turn = 0; turn < 11; turn++) {
      await wait(tester, _minute);
      seen.add(shown());
      expect(seen[turn + 1], isNot(seen[turn]));
    }
    expect(seen.take(4).toSet(), _names);
    for (final name in _names) {
      expect(seen.where((it) => it == name).length, inInclusiveRange(2, 4));
    }
    await tester.pumpAndSettle();
    expect(handles(), open);
  });

  testWidgets('043 CA-06 it waits for the next image without going empty', (
    tester,
  ) async {
    await app.open(tester);
    project(praise.toProjectable());
    await useGroup(tester);
    final live = app.live;
    final first = shown();
    final gate = assets.readGate = Completer<void>();
    await wait(tester, _minute * 3);
    expect(shown(), first);
    expect(background()?.image, isNotNull);
    gate.complete();
    await tester.pumpAndSettle();
    expect(shown(), isNot(first));
    expect(background()?.image, isNotNull);
    expect(app.live, live);
  });

  testWidgets('043 CA-07 CA-13 every output shows the same and fades', (
    tester,
  ) async {
    await app.open(tester);
    await useGroup(tester);
    await wait(tester, _minute);
    for (final id in ['hall', 'side']) {
      final content = OutputContent.of(app.container, id);
      expect(content.imageName, shown());
      expect(content.fadesImage, isTrue);
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Expanded(child: LiveOutput(outputId: 'hall')),
              Expanded(child: LiveOutput(outputId: 'side')),
            ],
          ),
        ),
      ),
    );
    final views = tester.widgetList<OutputView>(find.byType(OutputView));
    expect(views, hasLength(2));
    for (final view in views) {
      expect(view.image, same(background()?.image));
      expect(view.fadesImage, isTrue);
    }
  });

  testWidgets('043 CA-08 a file on screen holds the background', (
    tester,
  ) async {
    assets.saved['servicio-informe.pdf'] = Uint8List(1);
    await app.open(tester);
    await useGroup(tester);
    final first = shown();
    await wait(tester, const Duration(seconds: 50));
    project(sampleFile);
    await wait(tester, _minute * 10);
    expect(shown(), first);
    app.container.read(projectionProvider.notifier).clear();
    await wait(tester, const Duration(seconds: 50));
    expect(shown(), first);
    await wait(tester, const Duration(seconds: 10));
    expect(shown(), isNot(first));
  });

  testWidgets('043 CA-09 damaged or deleted images are skipped', (
    tester,
  ) async {
    await app.open(tester);
    assets.damaged.add('b.jpg');
    await useGroup(tester);
    for (var turn = 0; turn < 10; turn++) {
      final before = shown();
      await wait(tester, _minute);
      expect(shown(), isNot(before));
      expect(shown(), isNot('b.jpg'));
    }
    final last = shown();
    assets.current.removeWhere((name) => name != last);
    await wait(tester, _minute * 5);
    expect(shown(), last);
    expect(background()?.image, isNotNull);
    assets.current.addAll(_names);
    await wait(tester, _minute);
    expect(shown(), isNot(last));
  });

  testWidgets('043 CA-09 if none opens, it explains and keeps the one in use', (
    tester,
  ) async {
    await app.open(tester);
    await openGallery(tester);
    await tapAndSettle(tester, tile('d.jpg'));
    assets.damaged.addAll(['a.jpg', 'b.jpg']);
    await openGallery(tester);
    await tapAndSettle(tester, find.text('Elegir varias'));
    await tapAndSettle(tester, tile('a.jpg'));
    await tapAndSettle(tester, tile('b.jpg'));
    await tapAndSettle(tester, find.text('Usar como fondo'));
    expect(
      find.text('No se pudo abrir ninguna de las elegidas.'),
      findsOneWidget,
    );
    expect(shown(), 'd.jpg');
    expect(group(), isNull);
  });

  testWidgets('043 one image or a color ends the group', (tester) async {
    await app.open(tester);
    await useGroup(tester);
    await openGallery(tester);
    await tapAndSettle(tester, find.text('Cancelar'));
    await tapAndSettle(tester, tile('a.jpg'));
    expect(group(), isNull);
    await wait(tester, _minute * 3);
    expect(shown(), 'a.jpg');

    await useGroup(tester);
    await tapAndSettle(tester, find.byTooltip('Noche'));
    expect(group(), isNull);
    await wait(tester, _minute * 3);
    expect(background(), isNull);
  });

  testWidgets('043 CA-06 a turn never replaces what the operator chooses', (
    tester,
  ) async {
    await app.open(tester);
    await useGroup(tester);
    final gate = assets.readGate = Completer<void>();
    await wait(tester, _minute);
    final chosen = groups().useOnly('a.jpg');
    project(sampleFile);
    await wait(tester, _minute * 2);
    app.container.read(projectionProvider.notifier).clear();
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();
    expect(await chosen, isTrue);
    expect(shown(), 'a.jpg');
    expect(group(), isNull);
  });

  testWidgets('043 CA-14 it changes with each new song', (tester) async {
    await app.open(tester);
    final song = praise.toProjectable();
    project(song);
    await useGroup(tester, pace: BackgroundPace.eachSong);
    final first = shown();
    Future<void> expectSame(String? name) async {
      await tester.pumpAndSettle();
      expect(shown(), name);
    }

    await wait(tester, _minute * 20);
    project(song, 1);
    await expectSame(first);
    project(passageWithVerse);
    await expectSame(first);
    app.container.read(projectionProvider.notifier).clear();
    await expectSame(first);
    project(song);
    await expectSame(first);

    project(faithful.toProjectable());
    await tester.pumpAndSettle();
    final second = shown();
    expect(second, isNot(first));
    project(faithful.toProjectable(), 1);
    await expectSame(second);

    project(sampleFile);
    await expectSame(second);
    project(forever.toProjectable());
    await tester.pumpAndSettle();
    expect(shown(), isNot(second));
  });

  testWidgets('043 CA-10 the group comes back and keeps changing', (
    tester,
  ) async {
    await app.open(tester);
    await useGroup(tester, pace: BackgroundPace.halfMinute);
    final before = app.container;
    final chosen = group();
    final name = shown();
    await app.open(tester);
    before.dispose();
    expect(group(), chosen);
    expect(shown(), name);
    await wait(tester, const Duration(seconds: 30));
    expect(shown(), isNot(name));
  });

  testWidgets('043 CA-09 CA-10 a lost image gives way to another', (
    tester,
  ) async {
    app.session.session = const Session(
      projection: ProjectionState(),
      background: 'image:borrada.jpg',
      backgroundGroup: BackgroundGroup(images: ['borrada.jpg', 'a.jpg']),
    );
    await app.open(tester);
    expect(shown(), 'a.jpg');
    expect(background()?.image, isNotNull);

    app.session.session = const Session(
      projection: ProjectionState(),
      background: 'image:borrada.jpg',
      backgroundGroup: BackgroundGroup(images: ['borrada.jpg', 'otra.jpg']),
    );
    await app.open(tester);
    expect(background()?.isMissing, isTrue);
    expect(find.textContaining('No se pudo abrir la imagen'), findsOneWidget);
  });

  testWidgets('043 CA-10 moving the folder keeps the group', (tester) async {
    await app.open(tester);
    await useGroup(tester, names: ['a.jpg', 'b.jpg']);
    assets.renames = {'a.jpg': 'a (2).jpg', 'b.jpg': 'b (2).jpg'};
    final moved = app.container
        .read(assetFolderProvider.notifier)
        .moveTo(
          const AppSettings(assetLocation: AssetLocation(path: '/Volumes/USB')),
          (_) {},
        );
    await tester.pumpAndSettle();
    expect(await moved, MoveOutcome.moved);
    expect(group()?.images, ['a (2).jpg', 'b (2).jpg']);
    final first = shown();
    expect(first, endsWith('(2).jpg'));
    await wait(tester, _minute);
    expect(shown(), isNot(first));
    expect(shown(), endsWith('(2).jpg'));
  });

  testWidgets('043 CA-12 the keyboard is enough', (tester) async {
    await app.open(tester);
    final live = app.live;
    Future<void> activate(Finder finder) async {
      await tabTo(tester, finder);
      await tapKey(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }

    await activate(keyed('background-image'));
    await activate(find.widgetWithText(OutlinedButton, 'Elegir varias'));
    await activate(inside(tile('a.jpg'), find.byType(InkWell)).first);
    await activate(inside(tile('b.jpg'), find.byType(InkWell)).first);
    expect(find.text('2 elegidas'), findsOneWidget);
    await activate(keyed('pace-eachSong'));
    await activate(find.widgetWithText(FilledButton, 'Usar como fondo'));
    expect(
      group(),
      const BackgroundGroup(
        images: ['a.jpg', 'b.jpg'],
        pace: BackgroundPace.eachSong,
      ),
    );
    expect(app.live, live);
  });

  testWidgets('043 CA-02 the controls fit in the smallest window', (
    tester,
  ) async {
    await app.open(tester, window: const Size(800, 700));
    await openGallery(tester);
    await tapAndSettle(tester, find.text('Elegir varias'));
    await tapAndSettle(tester, tile('a.jpg'));
    expect(find.text('1 elegida. Falta otra'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

const passageWithVerse = ProjectableContent(
  origin: ContentOrigin(module: BibleChapter.module, id: '7/JHN.3.16'),
  title: 'Juan 3:16 · ABC',
  fragments: [Fragment(id: '16', text: 'Porque de tal manera amó Dios')],
);
