import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/features/assets/widgets/image_tile.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';
import 'package:presenter/features/projection/projection_screen.dart';
import 'package:presenter/features/themes/widgets/background_swatch.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_bible.dart';
import '../../support/fake_display_gateway.dart';
import '../../support/fake_repositories.dart';
import '../../support/focus.dart';
import '../../support/library_app.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';

const LogicalKeyboardKey _space = LogicalKeyboardKey.space;
const _sections = ['songs', 'bible', 'service', 'settings'];

double _contrast(Color one, Color other) {
  final [light, dark] = [one.computeLuminance(), other.computeLuminance()]
    ..sort((first, second) => second.compareTo(first));
  return (light + 0.05) / (dark + 0.05);
}

class _SlowGateway extends FakeDisplayGateway {
  final gate = Completer<void>();

  @override
  Future<bool> open(String outputId) async {
    await gate.future;
    return await super.open(outputId);
  }
}

void main() {
  setUpAll(FakeAssets.prepare);

  Future<FakeDisplayGateway> open(
    WidgetTester tester, {
    FakeSongRepository? songs,
    FakeAnnouncementRepository? announcements,
    FakeBible? bible,
  }) async {
    final gateway = FakeDisplayGateway()..connect([hall]);
    await pumpLibraryApp(
      tester,
      gateway: gateway,
      songs: songs ?? FakeSongRepository([longSongEntity, shortSongEntity]),
      announcements: announcements,
      bible: bible,
    );
    return gateway;
  }

  Finder tabOf(String name) => find.byKey(ValueKey('section-$name'));

  for (final section in _sections) {
    testWidgets('031 CA-01 CA-02 CA-03 Tab goes around $section', (
      tester,
    ) async {
      await open(tester);
      await openContent(tester, longSong);
      await tapOn(tester, lineTile(2));
      final live = shownState(tester);
      await openSection(tester, section);

      final visited = <FocusNode>[];
      final areas = <Rect>[];
      for (var step = 0; step < 120; step++) {
        await tab(tester);
        final focused = FocusManager.instance.primaryFocus;
        if (focused == null || visited.contains(focused)) break;
        visited.add(focused);
        final area = ringArea(tester);
        expect(area, isNotNull, reason: 'step $step has no border');
        areas.add(area ?? Rect.zero);
      }
      expect(visited.length, greaterThan(_sections.length + 2));
      for (final (index, name) in _sections.indexed) {
        expect(areas[index].overlaps(tester.getRect(tabOf(name))), isTrue);
      }
      expect(shownState(tester), live);

      final last = FocusManager.instance.primaryFocus;
      expect(last, visited.first);
      for (final expected in visited.reversed.take(visited.length - 1)) {
        await tab(tester, isBackwards: true);
        expect(FocusManager.instance.primaryFocus, expected);
      }
    });
  }

  testWidgets('031 CA-01 the panel comes after the content', (tester) async {
    await open(tester);
    final content = tester.getRect(find.byKey(const ValueKey('open-song')));
    final isInPanel = [
      for (final node in (await tabAround(tester)).skip(_sections.length + 1))
        node.rect.right < content.left,
    ];
    final firstInPanel = isInPanel.indexOf(true);
    expect(firstInPanel, isPositive);
    expect(isInPanel.skip(firstInPanel).take(4), everyElement(isTrue));
  });

  testWidgets('031 CA-01 the lines and rows are left to their own keys', (
    tester,
  ) async {
    await open(tester);
    await tabTo(tester, find.byTooltip('Borrar').first);
    await openContent(tester, longSong);
    for (final node in await tabAround(tester)) {
      expect(node.rect.overlaps(tester.getRect(lineTile(1))), isFalse);
    }
  });

  testWidgets('031 CA-05 Enter and Space act once while held', (tester) async {
    for (final key in [enter, _space]) {
      final gateway = await open(tester);
      await tabTo(tester, find.text('Proyectar'));
      await tapKey(tester, key, repeats: 5);
      expect(gateway.calls, ['open hall']);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('031 CA-06 CA-07 the keys that project keep working', (
    tester,
  ) async {
    await open(tester);
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(2));
    await tabTo(tester, tabOf('bible'));

    await press(tester, down);
    expect(liveText(tester), 'Doce, texto 3');
    await typeDigits(tester, '1');
    await tapKey(tester, enter);
    expect(liveText(tester), 'Doce, texto 1');
    expect(lineTile(1), findsOneWidget);
  });

  testWidgets('031 CA-08 Escape only leaves the control', (tester) async {
    await open(tester);
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(2));
    final live = shownState(tester);
    await tabTo(tester, tabOf('bible'));

    await tapKey(tester, escapeKey);
    expect(ringArea(tester), isNull);
    expect(lineTile(1), findsOneWidget);
    expect(shownState(tester), live);

    await tapKey(tester, escapeKey);
    expect(lineTile(1), findsNothing);
  });

  testWidgets('031 CA-09 a song is written without the mouse', (tester) async {
    final songs = FakeSongRepository();
    await open(tester, songs: songs);
    await tabTo(tester, find.text('Nueva canción'));
    await tapKey(tester, enter);
    tester.testTextInput.enterText('Sublime gracia');
    await tabTo(tester, find.byKey(const ValueKey('editor-text')));
    tester.testTextInput.enterText('Primera línea');
    await tabTo(tester, find.text('Guardar'));
    await tapKey(tester, enter);

    final saved = (await songs.search('').first).single.song;
    expect((saved.title, saved.lyrics), ('Sublime gracia', 'Primera línea'));
  });

  testWidgets('031 CA-09 an announcement is written without the mouse', (
    tester,
  ) async {
    final announcements = FakeAnnouncementRepository();
    await open(tester, announcements: announcements);
    await openSection(tester, 'service');
    await tapOn(
      tester,
      find.byKey(const ValueKey('service-step-announcements')),
    );
    await tester.pumpAndSettle();
    await tabTo(tester, find.byKey(const ValueKey('announcement-text')));
    tester.testTextInput.enterText('Vigilia');
    await tester.pumpAndSettle();
    await tabTo(tester, find.text('Agregar'));
    await tapKey(tester, enter);
    expect(announcements.all.single.text, 'Vigilia');
  });

  testWidgets('031 CA-10 a window keeps the focus and gives it back', (
    tester,
  ) async {
    await open(tester);
    final opener = find.byTooltip('Borrar').first;
    await tabTo(tester, opener);
    await tapKey(tester, enter);
    expect(find.byType(AlertDialog), findsOneWidget);

    for (final node in await tabAround(tester)) {
      final area = tester.getRect(find.byType(AlertDialog));
      expect(area.contains(node.rect.center), isTrue);
    }
    await tapKey(tester, escapeKey);
    expect(find.byType(AlertDialog), findsNothing);
    expect(isFocused(opener), isTrue);
    expect(ringArea(tester), isNotNull);
  });

  testWidgets('031 CA-10 without its opener the focus goes to the panel', (
    tester,
  ) async {
    await open(tester, songs: FakeSongRepository([shortSongEntity]));
    await tabTo(tester, find.byTooltip('Borrar'));
    await tapKey(tester, enter);
    await tabTo(tester, find.widgetWithText(FilledButton, 'Borrar'));
    await tapKey(tester, enter);

    expect(find.text('Tres'), findsNothing);
    expect(ringArea(tester), isNull);
    await tab(tester);
    expect(ringArea(tester), isNotNull);
  });

  testWidgets('031 CA-05 Enter presses the buttons of the book window', (
    tester,
  ) async {
    await open(tester, bible: FakeBible(settings: FakeBible.ready));
    await tapKey(tester, LogicalKeyboardKey.keyL, holding: command);
    final window = find.byType(PickerDialog);
    expect(window, findsOneWidget);
    await tabTo(tester, find.byKey(const ValueKey('chapter-3')));
    await tapKey(tester, enter);
    expect(window, findsNothing);
    expect(find.text('Génesis 3'), findsWidgets);
  });

  testWidgets('031 CA-11 a screen needs no mouse', (tester) async {
    final gateway = await open(tester);
    await tabTo(tester, find.text('Proyectar'));
    await tapKey(tester, enter);
    expect(gateway.calls, ['open hall']);
    expect(isFocused(find.text('Dejar de proyectar')), isTrue);
    await tapKey(tester, enter);
    expect(gateway.calls, ['open hall', 'close hall']);
  });

  testWidgets('031 CA-05 a slow screen does not lend its focus', (
    tester,
  ) async {
    final gateway = _SlowGateway()..connect([hall]);
    await pumpLibraryApp(tester, gateway: gateway);
    await tabTo(tester, find.text('Proyectar'));
    await tapKey(tester, enter);
    expect(KeyboardState.focusedControl, isNull);

    gateway.gate.complete();
    await tester.pumpAndSettle();
    expect(isFocused(find.text('Dejar de proyectar')), isTrue);
  });

  testWidgets('031 CA-13 the search is reached from a button that closes', (
    tester,
  ) async {
    await open(tester);
    await openContent(tester, longSong);
    await tabTo(tester, find.text('Volver'));
    await tapKey(tester, LogicalKeyboardKey.keyK, holding: command);
    expect(isWriting(tester), isTrue);
  });

  testWidgets('031 CA-11 the background needs no mouse', (tester) async {
    await open(tester);
    BackgroundSwatch swatch(OutputBackgroundStyle style) => tester.widget(
      find.byWidgetPredicate(
        (widget) => widget is BackgroundSwatch && widget.tooltip == style.label,
      ),
    );

    for (final style in OutputBackgroundStyle.values.reversed) {
      await tabTo(tester, find.byTooltip(style.label));
      await tapKey(tester, _space);
      expect(swatch(style).isSelected, isTrue);
    }
    await tabTo(tester, find.byKey(const ValueKey('background-image')));
    await tapKey(tester, enter);
    await tabTo(tester, find.byType(ImageTile).first);
    await tapKey(tester, enter);
    expect(
      tester
          .widget<BackgroundSwatch>(
            find.byKey(const ValueKey('background-image')),
          )
          .isSelected,
      isTrue,
    );
  });

  testWidgets('031 CA-11 the settings need no mouse', (tester) async {
    final bible = FakeBible();
    await open(tester, bible: bible);
    await openSection(tester, 'settings');
    for (final label in [
      'Con serifa',
      'Gruesa',
      'Pequeño',
      'Lila',
      'Justificado',
      'Con sombra',
      'XYZ',
      'Claro',
      'Aplicar',
    ]) {
      await tabTo(tester, find.text(label));
      await tapKey(tester, _space);
    }
    expect(bible.settings.appearance, Appearance.light);
    expect(bible.settings.versionId, FakeBible.other.id);
    expect(
      bible.settings.theme,
      const ProjectionTheme(
        family: TextFamily.serif,
        thickness: TextThickness.bold,
        scale: TextScale.small,
        tone: TextTone.lilac,
        placement: TextPlacement.justified,
        hasShadow: true,
      ),
    );
  });

  testWidgets('031 CA-12 a click does not show the border', (tester) async {
    await open(tester);
    await tab(tester);
    expect(ringArea(tester), isNotNull);
    await openSection(tester, 'songs');
    expect(ringArea(tester), isNull);
  });

  testWidgets('031 CA-03 the border hides with a control out of view', (
    tester,
  ) async {
    await open(
      tester,
      songs: FakeSongRepository([
        for (var number = 0; number < 60; number++)
          Song(id: '$number', title: 'Canción $number', lyrics: 'Una'),
      ]),
    );
    await tabTo(tester, find.byTooltip('Borrar').first);
    final list = find.descendant(
      of: find.byType(ProjectionScreen),
      matching: find.byKey(const ValueKey('open-0')),
    );
    final position = Scrollable.of(tester.element(list)).position;
    for (final (offset, isVisible) in [(120.0, false), (0.0, true)]) {
      position.jumpTo(offset);
      await tester.pumpAndSettle();
      expect(ringArea(tester) != null, isVisible);
    }
  });

  test('031 CA-03 CA-04 the border has its own visible colour', () {
    for (final palette in [AppPalette.dark, AppPalette.light]) {
      for (final surface in [
        palette.background,
        palette.panel,
        palette.raised,
      ]) {
        expect(_contrast(palette.focus, surface), greaterThanOrEqualTo(3));
      }
      expect({
        palette.focus,
        palette.accent,
        palette.positive,
        palette.text,
      }, hasLength(4));
    }
  });
}
