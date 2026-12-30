import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/features/projection/projection_screen.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/fake_bible.dart';
import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

double _contrast(Color one, Color other) {
  final lights = [one.computeLuminance(), other.computeLuminance()]..sort();
  return (lights.last + 0.05) / (lights.first + 0.05);
}

void main() {
  late FakeBible bible;

  setUp(() => bible = FakeBible());

  Future<void> openApp(WidgetTester tester) => pumpLibraryApp(
    tester,
    bible: bible,
    songs: FakeSongRepository([shortSongEntity]),
  );

  AppPalette shownPalette(WidgetTester tester) =>
      tester.element(find.byType(ProjectionScreen)).palette;

  bool canApply(WidgetTester tester) => tester
      .widget<FilledButton>(find.widgetWithText(FilledButton, 'Aplicar'))
      .enabled;

  Future<void> useSystem(WidgetTester tester, Brightness brightness) async {
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpAndSettle();
  }

  testWidgets('CA-01 follows the computer until something is chosen', (
    tester,
  ) async {
    await useSystem(tester, Brightness.dark);
    await openApp(tester);
    expect(shownPalette(tester), AppPalette.dark);

    await useSystem(tester, Brightness.light);
    expect(shownPalette(tester), AppPalette.light);
  });

  testWidgets('CA-02 CA-04 the saved choice wins over the computer', (
    tester,
  ) async {
    bible.settings = const AppSettings(appearance: Appearance.dark);
    await useSystem(tester, Brightness.light);
    await openApp(tester);

    expect(shownPalette(tester), AppPalette.dark);
  });

  testWidgets('CA-03 CA-05 changes on apply and never what is live', (
    tester,
  ) async {
    await useSystem(tester, Brightness.dark);
    await openApp(tester);
    await openContent(tester, shortSong);
    await tapOn(tester, lineTile(2));
    final live = shownState(tester);
    final output = tester.widget<OutputView>(find.byType(OutputView).first);
    await openSection(tester, 'settings');
    expect(canApply(tester), isFalse);

    await tapText(tester, 'Claro');
    expect(shownPalette(tester), AppPalette.dark);
    await tapText(tester, 'Aplicar');

    expect(shownPalette(tester), AppPalette.light);
    expect(bible.settings.appearance, Appearance.light);
    expect(canApply(tester), isFalse);
    expect(shownState(tester), live);
    final after = tester.widget<OutputView>(find.byType(OutputView).first);
    expect(after.background, output.background);
    expect(after.theme, output.theme);
  });

  testWidgets('CA-03 resetting goes back to the computer', (tester) async {
    bible.settings = const AppSettings(appearance: Appearance.light);
    await useSystem(tester, Brightness.dark);
    await openApp(tester);
    await openSection(tester, 'settings');

    await tapText(tester, 'Restablecer');
    await tapText(tester, 'Aplicar');

    expect(shownPalette(tester), AppPalette.dark);
    expect(bible.settings.appearance, Appearance.system);
  });

  for (final (name, palette) in [
    ('light', AppPalette.light),
    ('dark', AppPalette.dark),
  ]) {
    test('CA-06 everything can be read in $name', () {
      for (final surface in [
        palette.background,
        palette.panel,
        palette.raised,
        palette.accentSurface,
      ]) {
        for (final ink in [palette.text, palette.mutedText, palette.accent]) {
          expect(_contrast(ink, surface), greaterThan(4.5));
        }
      }
      expect(_contrast(palette.onAccent, palette.accent), greaterThan(4.5));
    });
  }

  for (final section in [
    'songs',
    'bible',
    'announcements',
    'service',
    'outputs',
    'settings',
  ]) {
    testWidgets('CA-07 no dark color is left in $section', (tester) async {
      await useSystem(tester, Brightness.light);
      await openApp(tester);
      await openSection(tester, section);

      const dark = AppPalette.dark;
      final old = {
        dark.background,
        dark.panel,
        dark.raised,
        dark.border,
        dark.text,
        dark.mutedText,
        dark.accent,
        dark.accentSurface,
      };
      for (final material in tester.widgetList<Material>(
        find.byType(Material),
      )) {
        expect(old, isNot(contains(material.color)));
      }
      for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
        expect(old, isNot(contains(text.text.style?.color)));
      }
      for (final box in tester.widgetList<DecoratedBox>(
        find.byType(DecoratedBox),
      )) {
        if (box.decoration case BoxDecoration(:final color)) {
          expect(old, isNot(contains(color)));
        }
      }
    });
  }
}
