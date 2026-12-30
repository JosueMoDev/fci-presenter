import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/features/bible/widgets/chapter_text.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/settings/widgets/theme_sample.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/fake_bible.dart';
import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

class _FailingStore implements SettingsStore {
  @override
  Future<AppSettings> load() => throw const FormatException('damaged');

  @override
  Future<void> save(AppSettings settings) =>
      throw const FormatException('full');
}

void main() {
  late FakeBible bible;

  setUp(() => bible = FakeBible());

  Future<void> openApp(WidgetTester tester) => pumpLibraryApp(
    tester,
    bible: bible,
    songs: FakeSongRepository([shortSongEntity]),
  );

  ProjectionTheme liveTheme(WidgetTester tester) =>
      tester.widget<OutputView>(find.byType(OutputView).first).theme;

  ProjectionTheme sampleTheme(WidgetTester tester) =>
      tester.widget<ThemeSample>(find.byType(ThemeSample)).theme;

  bool canApply(WidgetTester tester) => tester
      .widget<FilledButton>(find.widgetWithText(FilledButton, 'Aplicar'))
      .enabled;

  Finder chapterTitle(String title) =>
      find.descendant(of: find.byType(ChapterText), matching: find.text(title));

  testWidgets('CA-01 the tabs keep what they had open', (tester) async {
    await openApp(tester);
    await openContent(tester, shortSong);

    await openSection(tester, 'settings');
    expect(find.byType(ThemeSample), findsOneWidget);
    await openSection(tester, 'songs');

    expect(lineTile(1), findsOneWidget);
  });

  testWidgets('CA-02 CA-07 trying a theme only changes the sample', (
    tester,
  ) async {
    await openApp(tester);
    await openContent(tester, shortSong);
    await tapOn(tester, lineTile(2));
    final live = shownState(tester);
    await openSection(tester, 'settings');

    for (final option in [
      'Con serifa',
      'Gruesa',
      'Pequeño',
      'Amarillo',
      'Izquierda',
      'Con sombra',
    ]) {
      await tapText(tester, option);
    }

    expect(
      sampleTheme(tester),
      const ProjectionTheme(
        family: TextFamily.serif,
        thickness: TextThickness.bold,
        scale: TextScale.small,
        tone: TextTone.yellow,
        placement: TextPlacement.left,
        hasShadow: true,
      ),
    );
    expect(liveTheme(tester), const ProjectionTheme());

    await openSection(tester, 'songs');
    await openSection(tester, 'settings');
    expect(sampleTheme(tester), const ProjectionTheme());
    expect(shownState(tester), live);
    expect(bible.settings, const AppSettings());
  });

  for (final mode in ['Pantalla negra', 'Solo fondo']) {
    testWidgets('CA-08 applying keeps the live line and $mode', (tester) async {
      await openApp(tester);
      await openContent(tester, shortSong);
      await tapOn(tester, lineTile(2));
      await tapText(tester, mode);
      final live = shownState(tester);
      await openSection(tester, 'settings');

      await tapText(tester, 'Crema');
      await tapText(tester, 'Aplicar');

      expect(shownState(tester), live);
      expect(liveTheme(tester).tone, TextTone.cream);
      expect(bible.settings.theme.tone, TextTone.cream);
    });
  }

  testWidgets('CA-08 the output windows use the applied theme', (tester) async {
    const theme = ProjectionTheme(tone: TextTone.yellow);
    bible.settings = const AppSettings(theme: theme);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ProviderScope(
          overrides: bible.overrides,
          child: const LiveOutput(),
        ),
      ),
    );
    await tester.pump();

    expect(liveTheme(tester), theme);
  });

  testWidgets('CA-10 resetting needs to be applied too', (tester) async {
    bible.settings = const AppSettings(
      theme: ProjectionTheme(tone: TextTone.yellow),
    );
    await openApp(tester);
    await openSection(tester, 'settings');
    expect(sampleTheme(tester).tone, TextTone.yellow);

    await tapText(tester, 'Restablecer');
    expect(sampleTheme(tester), const ProjectionTheme());
    expect(liveTheme(tester).tone, TextTone.yellow);

    await tapText(tester, 'Aplicar');
    expect(liveTheme(tester), const ProjectionTheme());
  });

  testWidgets('CA-03 CA-11 the Bible starts in the chosen version', (
    tester,
  ) async {
    bible.settings = const AppSettings(defaultVersionId: '8');
    await openApp(tester);
    await openSection(tester, 'bible');

    expect(chapterTitle('Génesis 1'), findsOneWidget);
    final button = find.byKey(const ValueKey('version-8'));
    expect(tester.widget<ChoiceButton>(button).isSelected, isTrue);
  });

  testWidgets('CA-05 the version of the Bible tab is not the default', (
    tester,
  ) async {
    bible.settings = FakeBible.ready;
    await openApp(tester);
    await openSection(tester, 'bible');

    await tester.tap(find.byKey(const ValueKey('version-8')));
    await tester.pumpAndSettle();
    await openSection(tester, 'settings');

    expect(bible.settings.defaultVersionId, '7');
    final button = find.byKey(const ValueKey('default-version-7'));
    expect(tester.widget<ChoiceButton>(button).isSelected, isTrue);
  });

  testWidgets('CA-02 leaving without applying forgets the version', (
    tester,
  ) async {
    bible.settings = FakeBible.ready;
    await openApp(tester);
    await openSection(tester, 'settings');
    await tester.tap(find.byKey(const ValueKey('default-version-8')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('default-version-7')));
    await tester.pumpAndSettle();
    expect(canApply(tester), isFalse);

    await tester.tap(find.byKey(const ValueKey('default-version-8')));
    await openSection(tester, 'bible');
    final button = find.byKey(const ValueKey('version-7'));
    expect(tester.widget<ChoiceButton>(button).isSelected, isTrue);
    expect(bible.settings, FakeBible.ready);
  });

  testWidgets('CA-05 choosing a version moves the Bible, never what is live', (
    tester,
  ) async {
    bible.settings = FakeBible.ready;
    await openApp(tester);
    await openSection(tester, 'bible');
    await tester.tap(find.byTooltip('Capítulo siguiente'));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('Génesis 2, texto 1.'));
    await tester.pump(const Duration(milliseconds: 300));
    await openSection(tester, 'settings');
    final live = shownState(tester);
    expect(live.liveFragment, isNotNull);

    expect(canApply(tester), isFalse);
    await tester.tap(find.byKey(const ValueKey('default-version-8')));
    await tester.pumpAndSettle();
    expect(canApply(tester), isTrue);
    expect(bible.settings.defaultVersionId, '7');

    await tapText(tester, 'Aplicar');
    expect(canApply(tester), isFalse);
    expect(bible.settings.defaultVersionId, '8');
    expect(shownState(tester), live);
    await openSection(tester, 'bible');
    expect(chapterTitle('Génesis 2'), findsOneWidget);
    final button = find.byKey(const ValueKey('version-8'));
    expect(tester.widget<ChoiceButton>(button).isSelected, isTrue);
  });

  for (final (reason, id) in [('damaged', '8'), ('missing', 'NVI')]) {
    testWidgets('CA-06 a $reason choice opens another and is kept', (
      tester,
    ) async {
      bible
        ..settings = AppSettings(defaultVersionId: id)
        ..damaged.add('8');
      await openApp(tester);
      await openSection(tester, 'bible');

      expect(chapterTitle('Génesis 1'), findsOneWidget);
      expect(bible.settings.defaultVersionId, id);
    });
  }

  test('CA-12 damaged settings give the initial ones', () async {
    final container = ProviderContainer(
      overrides: [settingsStoreProvider.overrideWithValue(_FailingStore())],
    );
    addTearDown(container.dispose);
    final settings = container.read(settingsProvider.notifier);
    await settings.ready;
    expect(container.read(settingsProvider), const AppSettings());

    expect(
      await settings.apply(const AppSettings(defaultVersionId: '8')),
      isFalse,
    );
    expect(container.read(settingsProvider).defaultVersionId, '8');
  });

  testWidgets('CA-12 the operator knows when settings were not saved', (
    tester,
  ) async {
    bible.failsToSaveSettings = true;
    await openApp(tester);
    await openSection(tester, 'settings');

    await tapText(tester, 'Crema');
    await tapText(tester, 'Aplicar');

    expect(
      find.textContaining('No se pudieron guardar los ajustes'),
      findsOneWidget,
    );
    expect(liveTheme(tester).tone, TextTone.cream);
  });

  testWidgets('CA-13 numbers do nothing, arrows and T still work', (
    tester,
  ) async {
    await openApp(tester);
    await openContent(tester, shortSong);
    await tapOn(tester, lineTile(1));
    await openSection(tester, 'settings');
    await tapText(tester, 'Crema');

    await typeDigits(tester, '3');
    await press(tester, LogicalKeyboardKey.enter);
    expect(liveText(tester), 'Tres, texto 1');
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(liveText(tester), 'Tres, texto 2');
    await press(tester, LogicalKeyboardKey.keyT, character: 't');
    expect(shownState(tester).mode, ProjectionMode.textHidden);
  });

  testWidgets('the settings fit a narrow window', (tester) async {
    await openApp(tester);
    tester.view.physicalSize = const Size(800, 700);
    await openSection(tester, 'settings');

    expect(tester.takeException(), isNull);
    expect(find.text('Aplicar').hitTestable(), findsOneWidget);
    expect(find.text('Mi servicio'), findsOneWidget);
  });
}
