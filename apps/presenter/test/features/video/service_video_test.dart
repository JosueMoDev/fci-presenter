import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/video/widgets/video_player_bar.dart';
import 'package:presenter/output/output_text.dart';
import 'package:presenter/output/output_video.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_display_gateway.dart';
import '../../support/fake_videos.dart';
import '../../support/focus.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/service_app.dart';

const _side = Output(id: 'side', name: 'Lateral', width: 1920, height: 1080);

void main() {
  setUpAll(FakeAssets.prepare);

  Finder card(int index) => planRow(ServiceSection.files, index);
  String? textOf(WidgetTester tester, String key) =>
      tester.widget<Text>(keyed(key)).data;

  Future<ServiceApp> openVideos(
    WidgetTester tester, {
    List<String> ids = const ['uno', 'dos'],
  }) async {
    final assets = FakeAssets();
    final app = ServiceApp(
      assets: assets,
      plan: ids.fold(
        const ServicePlan(),
        (plan, id) => plan.add(storedVideo(assets, id)),
      ),
    );
    await app.open(tester);
    app.gateway.connect([hall, _side]);
    await tester.pumpAndSettle();
    await app.container.read(outputsProvider.notifier).toggle(hall);
    await tester.pumpAndSettle();
    await openStep(tester, ServiceStep.files);
    return app;
  }

  Future<FakeClip> play(WidgetTester tester, ServiceApp app, int index) async {
    await tapAndSettle(tester, inside(card(index), find.text('Reproducir')));
    return app.assets.videos.playing.single;
  }

  Future<void> pick(
    WidgetTester tester,
    ServiceApp app,
    List<String> names,
  ) async {
    app.assets.nextFiles = names.map(videoFile).toList();
    await tapAndSettle(tester, keyed('add-files'));
  }

  group('034 CA-01', () {
    testWidgets('each video is a card and nothing is projected', (
      tester,
    ) async {
      final app = await openVideos(tester, ids: const []);
      final live = app.live;
      await pick(tester, app, ['Boda.mp4', 'Clip.mp4']);
      expect(inside(card(0), find.text('Boda.mp4')), findsOneWidget);
      expect(inside(card(1), find.text('Video')), findsOneWidget);
      expect(inside(card(0), lineIcon(LineIcons.film)), findsWidgets);
      expect(app.live, live);
      expect(app.assets.videos.alive, isEmpty);
      expect(app.assets.saved, hasLength(2));
    });
  });

  group('034 CA-02', () {
    testWidgets('it is shown whole on every screen', (tester) async {
      final app = await openVideos(tester);
      final clip = await play(tester, app, 0);
      expect(clip.name, 'servicio-uno.mp4');
      expect(app.liveText, 'uno.mp4');
      for (final id in ['hall', 'side']) {
        final shown = find.descendant(
          of: outputStage(id),
          matching: find.byType(OutputVideo),
        );
        expect(shown, findsOneWidget);
        final ratio = find.descendant(
          of: shown,
          matching: find.byType(AspectRatio),
        );
        expect(tester.widget<AspectRatio>(ratio).aspectRatio, 9 / 16);
        expect(
          find.descendant(
            of: outputStage(id),
            matching: find.byType(OutputText),
          ),
          findsNothing,
        );
      }
    });

    testWidgets('an unreadable video changes nothing', (tester) async {
      final app = await openVideos(tester);
      final live = app.live;
      app.assets.saved.clear();
      await tapAndSettle(tester, inside(card(0), find.text('Reproducir')));
      expect(find.text('No se puede abrir uno.mp4.'), findsOneWidget);
      expect(app.live, live);
    });

    testWidgets('playing it again starts over', (tester) async {
      final app = await openVideos(tester);
      final clip = await play(tester, app, 0)
        ..move(position: const Duration(seconds: 50));
      await tester.pump(const Duration(seconds: 1));
      await tapAndSettle(tester, inside(card(0), find.text('Detener')));
      expect(app.live, const ProjectionState());
      final again = await play(tester, app, 0);
      expect(again, isNot(clip));
      expect(again.moment.value.position, Duration.zero);
      expect(app.assets.videos.alive, [again]);
    });

    testWidgets('its card opens it without projecting', (tester) async {
      final app = await openVideos(tester);
      final live = app.live;
      await tapAndSettle(tester, inside(card(0), find.text('uno.mp4')));
      expect(find.text('Volver'), findsOneWidget);
      expect(app.live, live);
      await tapAndSettle(tester, find.text('Reproducir'));
      expect(app.liveText, 'uno.mp4');
    });
  });

  group('034 CA-03 CA-04', () {
    testWidgets('the panel controls it and shows its time', (tester) async {
      final app = await openVideos(tester);
      expect(
        inside(find.byType(VideoPlayerBar), find.byType(Slider)),
        findsNothing,
      );
      final clip = await play(tester, app, 0)
        ..move(position: const Duration(seconds: 65));
      await tester.pump();
      expect(textOf(tester, 'video-elapsed'), '1:05');
      expect(textOf(tester, 'video-remaining'), '-0:55');
      expect(
        inside(find.byType(VideoPlayerBar), find.byType(OutputVideo)),
        findsOneWidget,
      );

      await tapAndSettle(tester, find.byTooltip('Adelantar 10 segundos (→)'));
      expect(clip.seeks.last, const Duration(seconds: 75));
      await tapAndSettle(tester, find.byTooltip('Atrasar 10 segundos (←)'));
      expect(clip.seeks.last, const Duration(seconds: 65));
      await tapAndSettle(tester, find.byTooltip('Pausar (Espacio)'));
      expect(clip.moment.value.isPlaying, isFalse);
      await tapAndSettle(tester, find.byTooltip('Seguir (Espacio)'));
      expect(clip.moment.value.isPlaying, isTrue);
      await tapAndSettle(tester, find.byTooltip('Volver al inicio'));
      expect(clip.seeks.last, Duration.zero);

      await tester.tap(keyed('video-position'));
      await tester.pumpAndSettle();
      expect(clip.seeks.last.inSeconds, closeTo(60, 2));
    });

    testWidgets('it never jumps past its start or its end', (tester) async {
      final app = await openVideos(tester);
      final clip = await play(tester, app, 0);
      await tapAndSettle(tester, find.byTooltip('Atrasar 10 segundos (←)'));
      expect(clip.seeks.last, Duration.zero);
      clip.move(position: const Duration(seconds: 115));
      await tapAndSettle(tester, find.byTooltip('Adelantar 10 segundos (→)'));
      expect(clip.seeks.last, lessThan(FakeClip.length));
      expect(app.liveText, 'uno.mp4');
    });

    testWidgets('the volume is kept for the next video', (tester) async {
      final app = await openVideos(tester);
      final clip = await play(tester, app, 0);
      await tapAndSettle(tester, keyed('video-volume'));
      expect(clip.volume, closeTo(0.5, 0.05));
      await tapAndSettle(tester, find.byTooltip('Quitar el sonido'));
      expect(clip.volume, 0);
      expect((await play(tester, app, 1)).volume, 0);
      await tapAndSettle(tester, find.byTooltip('Devolver el sonido'));
      expect(app.assets.videos.playing.single.volume, closeTo(0.5, 0.05));
    });

    testWidgets('the controls fit in a narrow window', (tester) async {
      final app = await openVideos(tester);
      await play(tester, app, 0);
      tester.view.physicalSize = narrowWindow;
      await tester.pumpAndSettle();
      expect(find.byTooltip('Pausar (Espacio)').hitTestable(), findsOneWidget);
      expect(keyed('video-position').hitTestable(), findsOneWidget);
    });

    testWidgets('the controls stay when the tab changes', (tester) async {
      final app = await openVideos(tester);
      await play(tester, app, 0);
      await openSection(tester, 'songs');
      expect(find.byTooltip('Pausar (Espacio)'), findsOneWidget);
    });
  });

  testWidgets('034 CA-05 one player feeds every screen', (tester) async {
    final app = await openVideos(tester);
    await play(tester, app, 0);
    expect(app.assets.videos.clips, hasLength(1));
  });

  testWidgets('034 CA-06 at the end only the background is left', (
    tester,
  ) async {
    final app = await openVideos(tester);
    (await play(tester, app, 0)).end();
    await tester.pumpAndSettle();
    expect(app.liveText, isNull);
    expect(find.byType(OutputVideo), findsNothing);
    expect(app.assets.videos.alive, isEmpty);
  });

  group('034 CA-07', () {
    testWidgets('another content stops it', (tester) async {
      final app = await openVideos(tester);
      final clip = await play(tester, app, 0);
      app.container
          .read(projectionProvider.notifier)
          .project(longSong, longSong.fragments.first);
      await tester.pumpAndSettle();
      expect(clip.isDisposed, isTrue);
      expect(find.byTooltip('Pausar (Espacio)'), findsNothing);
    });

    testWidgets('another video replaces it', (tester) async {
      final app = await openVideos(tester);
      final first = await play(tester, app, 0);
      final second = await play(tester, app, 1);
      expect(second.name, 'servicio-dos.mp4');
      expect(first.isDisposed, isTrue);
    });

    testWidgets('only the background pauses it and brings it back', (
      tester,
    ) async {
      final app = await openVideos(tester);
      final clip = await play(tester, app, 0);
      await tapAndSettle(tester, find.text('Solo fondo'));
      expect(clip.moment.value.isPlaying, isFalse);
      expect(
        find.descendant(
          of: outputStage('hall'),
          matching: find.byType(OutputVideo),
        ),
        findsNothing,
      );
      await tapAndSettle(tester, find.text('Solo fondo'));
      expect(clip.moment.value.isPlaying, isTrue);
      await tapAndSettle(tester, find.byTooltip('Pausar (Espacio)'));
      await tapAndSettle(tester, find.text('Solo fondo'));
      await tapAndSettle(tester, find.text('Solo fondo'));
      expect(clip.moment.value.isPlaying, isFalse);
    });

    testWidgets('one screen apart replaces the video of the others', (
      tester,
    ) async {
      final app = await openVideos(tester);
      final outputs = app.container.read(outputsProvider.notifier);
      await outputs.toggle(hall);
      await outputs.toggle(_side);
      await tester.pumpAndSettle();
      final first = await play(tester, app, 0);
      final other = storedVideo(app.assets, 'dos');
      app.container
          .read(apartOutputsProvider.notifier)
          .project('side', other, other.fragments.single);
      await tester.pumpAndSettle();
      expect(first.isDisposed, isTrue);
      expect(app.liveText, isNull);
      final second = app.assets.videos.playing.single..end();
      await tester.pumpAndSettle();
      expect(second.isDisposed, isTrue);
      final apart = app.container.read(apartOutputsProvider)['side'];
      expect(apart?.projection, const ProjectionState());
    });
  });

  group('034 CA-08 CA-09', () {
    Future<ServiceApp> pickUnplayable(
      WidgetTester tester, {
      bool canConvert = true,
    }) async {
      final app = await openVideos(tester, ids: const []);
      app.assets.videos
        ..canOpenAll = false
        ..canConvertAll = canConvert;
      await pick(tester, app, ['Boda.mp4']);
      expect(find.text('No se puede abrir "Boda.mp4"'), findsOneWidget);
      return app;
    }

    testWidgets('OK leaves nothing behind', (tester) async {
      final app = await pickUnplayable(tester);
      await tapAndSettle(tester, find.text('OK'));
      expect(card(0), findsNothing);
      expect(app.assets.saved, isEmpty);
    });

    testWidgets('it does not offer what it cannot convert', (tester) async {
      await pickUnplayable(tester, canConvert: false);
      expect(find.text('Convertir para reproducir'), findsNothing);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('it converts while the panel keeps working', (tester) async {
      final app = await pickUnplayable(tester);
      final gate = app.assets.videos.gate = Completer<void>();
      await tester.tap(find.text('Convertir para reproducir'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Convirtiendo Boda.mp4…'), findsOneWidget);
      final add = tester.widget<FilledButton>(keyed('add-files'));
      expect(add.onPressed, isNotNull);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Convirtiendo Boda.mp4…'), findsNothing);
      expect(inside(card(0), find.text('Boda.mp4')), findsOneWidget);
    });

    testWidgets('it can be cancelled', (tester) async {
      final app = await pickUnplayable(tester);
      app.assets.videos.gate = Completer<void>();
      await tester.tap(find.text('Convertir para reproducir'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(card(0), findsNothing);
      expect(find.textContaining('no se pudo convertir'), findsNothing);
      expect(app.assets.saved, isEmpty);
    });

    testWidgets('it says when the conversion fails', (tester) async {
      final app = await pickUnplayable(tester);
      app.assets.videos.convertsWell = false;
      await tapAndSettle(tester, find.text('Convertir para reproducir'));
      expect(
        find.textContaining('Boda.mp4: no se pudo convertir.'),
        findsOneWidget,
      );
    });
  });

  group('034 CA-11', () {
    testWidgets('the keyboard plays, pauses and moves it', (tester) async {
      final app = await openVideos(tester);
      await tapKey(tester, down, holding: command);
      await tapKey(tester, LogicalKeyboardKey.enter, holding: option);
      final clip = app.assets.videos.playing.single;
      await tapKey(tester, LogicalKeyboardKey.space);
      expect(clip.moment.value.isPlaying, isFalse);
      await tapKey(tester, LogicalKeyboardKey.space);
      expect(clip.moment.value.isPlaying, isTrue);
      await tapKey(tester, LogicalKeyboardKey.arrowRight);
      expect(clip.seeks.last, videoStep);
      await tapKey(tester, LogicalKeyboardKey.arrowLeft);
      expect(clip.seeks.last, Duration.zero);
    });

    testWidgets('Tab reaches its controls', (tester) async {
      final app = await openVideos(tester);
      await play(tester, app, 0);
      await tabTo(tester, find.byTooltip('Volver al inicio'));
      await tabTo(tester, keyed('video-volume'));
      await tabTo(tester, keyed('video-position'));
    });
  });

  testWidgets('034 CA-12 it does not play by itself after reopening', (
    tester,
  ) async {
    final app = await openVideos(tester);
    await play(tester, app, 0);
    await app.open(tester);
    expect(app.liveText, isNot('uno.mp4'));
    expect(app.assets.videos.clips, hasLength(1));
  });

  testWidgets('034 CA-13 the previews show an icon where it cannot repeat', (
    tester,
  ) async {
    final assets = FakeAssets();
    assets.videos.canRepeat = false;
    final video = storedVideo(assets, 'uno');
    final app = ServiceApp(
      assets: assets,
      plan: const ServicePlan().add(video),
    );
    await app.open(tester);
    app.gateway.connect([hall]);
    await tester.pumpAndSettle();
    app.container
        .read(projectionProvider.notifier)
        .project(video, video.fragments.single);
    await tester.pumpAndSettle();
    expect(find.byType(OutputVideo), findsOneWidget);
    expect(
      inside(outputStage('hall'), lineIcon(LineIcons.film)),
      findsOneWidget,
    );
  });
}
