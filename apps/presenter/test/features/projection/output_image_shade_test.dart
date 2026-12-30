import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/output/output_view.dart';
import 'package:presenter/output/text_scrim.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_bible.dart';
import '../../support/image_shades.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';
import '../../support/text_sizes.dart';

const _warning = 'Con una imagen clara, el texto puede leerse peor';
const _notSaved = 'No se pudo guardar el degradado. Vale hasta cerrar la app.';

void main() {
  setUpAll(() async {
    await loadRealFonts();
    await FakeAssets.prepare();
  });

  bool hasFocus(WidgetTester tester, Finder finder) =>
      finder.evaluate().isNotEmpty &&
      Focus.of(tester.element(finder)).hasPrimaryFocus;

  Future<void> tabTo(WidgetTester tester, Finder finder) async {
    for (var step = 0; step < 40 && !hasFocus(tester, finder); step++) {
      await press(tester, LogicalKeyboardKey.tab);
    }
    expect(hasFocus(tester, finder), isTrue);
  }

  testWidgets('024 CA-01 only an image brings the button', (tester) async {
    await pumpTextSizes(tester);
    await pressInCard(tester, 'monitor', 'Proyectar');
    for (final id in ['monitor', 'tablet']) {
      expect(anyShadeButton(id), findsNothing);
    }

    await useImage(tester);
    for (final id in ['monitor', 'tablet']) {
      expect(shadeButton(id, 100).hitTestable(), findsOneWidget);
      expect(
        tester.getCenter(anyShadeButton(id)).dx,
        greaterThan(tester.getCenter(sizeButton(id, 100)).dx),
      );
    }

    await useColor(tester);
    for (final id in ['monitor', 'tablet']) {
      expect(anyShadeButton(id), findsNothing);
    }
  });

  testWidgets('024 CA-02 the window belongs to its output', (tester) async {
    await pumpShades(tester);
    await applySize(tester, 'tablet', OutputTextSize.seventy);
    await applyShade(tester, 'tablet', ImageShade.half);

    for (final (output, shade, size) in [
      (monitor, 100, OutputTextSize.normal),
      (tablet, 50, OutputTextSize.seventy),
    ]) {
      await openShade(tester, output.id);

      expect(inDialog(find.text('Degradado de la imagen')), findsOneWidget);
      expect(inDialog(find.text(output.name)), findsOneWidget);
      expect(chosenShade(tester), shade);
      expect(inDialog(find.text('$shade %')), findsOneWidget);
      expect(
        tester.getSize(sizeSample).aspectRatio,
        closeTo(output.width / output.height, 0.02),
      );
      final sample = tester.widget<OutputView>(sizeSample);
      expect(sample.image, isNotNull);
      expect(sample.textSize, size);
      expect(sample.imageShade.percent, shade);
      expect(sample.state.liveFragment, longSong.fragments.first);
      await pressInDialog(tester, 'Cancelar');
    }
  });

  testWidgets('024 CA-02 without live text the window has an example', (
    tester,
  ) async {
    await pumpShades(tester, isLive: false);

    await openShade(tester, 'monitor');

    expect(inDialog(find.byType(TextScrim)), findsOneWidget);
    expect(shownState(tester).liveFragment, isNull);
  });

  testWidgets('024 CA-03 choosing a shade only changes the example', (
    tester,
  ) async {
    final bible = FakeBible();
    await pumpShades(tester, bible: bible);
    await pressInCard(tester, 'monitor', 'Proyectar');
    final saved = bible.settings;
    await openShade(tester, 'monitor');

    for (final shade in ImageShade.values) {
      await chooseShade(tester, shade);
      expect(inDialog(find.text('${shade.percent} %')), findsOneWidget);
      expect(shadeIn(tester, sizeSample), shade);
    }
    await chooseShade(tester, ImageShade.quarter);

    expect(shadeIn(tester, cardDrawing('monitor')), ImageShade.full);
    expect(shadeIn(tester, preview(0)), ImageShade.full);
    expect(bible.settings, saved);
  });

  testWidgets('024 CA-04 CA-05 saving changes only that output', (
    tester,
  ) async {
    await pumpShades(tester);
    for (final id in ['monitor', 'tablet']) {
      await pressInCard(tester, id, 'Proyectar');
    }
    final live = shownState(tester);

    await applyShade(tester, 'monitor', ImageShade.half);

    expect(sizeDialog, findsNothing);
    for (final view in [cardDrawing('monitor'), preview(0)]) {
      expect(shadeIn(tester, view), ImageShade.half);
    }
    for (final view in [cardDrawing('tablet'), preview(1)]) {
      expect(shadeIn(tester, view), ImageShade.full);
    }
    expect(shownState(tester), live);
  });

  for (final isEscape in [false, true]) {
    final name = isEscape ? 'Esc' : 'Cancelar';
    testWidgets('024 CA-06 $name changes nothing', (tester) async {
      final bible = FakeBible();
      await pumpShades(tester, bible: bible);
      final saved = bible.settings;
      await openShade(tester, 'monitor');
      await chooseShade(tester, ImageShade.quarter);

      if (isEscape) {
        await press(tester, LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      } else {
        await pressInDialog(tester, 'Cancelar');
      }

      expect(sizeDialog, findsNothing);
      expect(shadeButton('monitor', 100), findsOneWidget);
      expect(bible.settings, saved);
    });
  }

  testWidgets('024 CA-09 the shade returns with its output', (tester) async {
    final bible = FakeBible();
    final gateway = await pumpShades(tester, bible: bible);
    await applyShade(tester, 'monitor', ImageShade.half);

    gateway.connect([tablet]);
    await tester.pumpAndSettle();
    gateway.connect([monitor, tablet]);
    await tester.pumpAndSettle();
    expect(shadeButton('monitor', 50), findsOneWidget);

    await useColor(tester);
    await useImage(tester);
    expect(shadeButton('monitor', 50), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpShades(tester, bible: bible);
    expect(shadeButton('monitor', 50), findsOneWidget);
    expect(shadeButton('tablet', 100), findsOneWidget);
  });

  testWidgets('024 CA-11 shades, sizes and settings keep each other', (
    tester,
  ) async {
    final bible = FakeBible();
    await pumpShades(tester, bible: bible);
    await applyShade(tester, 'monitor', ImageShade.half);
    await applySize(tester, 'monitor', OutputTextSize.eighty);

    await openSection(tester, 'settings');
    await tapText(tester, 'Lila');
    await tapText(tester, 'Aplicar');
    await openSection(tester, 'outputs');
    await applyShade(tester, 'tablet', ImageShade.threeQuarters);

    expect(shadeButton('monitor', 50), findsOneWidget);
    expect(shadeButton('tablet', 75), findsOneWidget);
    expect(sizeButton('monitor', 80), findsOneWidget);
    expect(bible.settings.theme.tone, TextTone.lilac);
    expect(bible.settings.imageShadeOf('monitor'), ImageShade.half);
  });

  testWidgets('024 CA-12 a shade that cannot be saved still applies', (
    tester,
  ) async {
    await pumpShades(tester, bible: FakeBible()..failsToSaveSettings = true);

    await applyShade(tester, 'monitor', ImageShade.half);

    expect(shadeButton('monitor', 50), findsOneWidget);
    expect(find.text(_notSaved), findsOneWidget);
  });

  testWidgets('024 CA-13 the keyboard is enough', (tester) async {
    await pumpShades(tester);
    final live = shownState(tester);
    await tabTo(tester, shadeButton('monitor', 100));
    await press(tester, LogicalKeyboardKey.space);
    await tester.pumpAndSettle();

    for (var step = 0; step < 2; step++) {
      await press(tester, LogicalKeyboardKey.arrowLeft);
    }
    expect(chosenShade(tester), 50);
    await tabTo(tester, inDialog(find.text('Guardar')));
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(sizeDialog, findsNothing);
    expect(hasFocus(tester, shadeButton('monitor', 50)), isTrue);
    expect(shownState(tester), live);
  });

  for (final window in [desktopWindow, narrowWindow]) {
    testWidgets('024 CA-14 nothing is cut in $window', (tester) async {
      await pumpShades(tester, window: window);
      await tester.ensureVisible(inCard('monitor', find.text('Proyectar')));
      await tester.pumpAndSettle();
      await pressInCard(tester, 'monitor', 'Proyectar');

      final card = tester.getRect(outputCard('monitor'));
      final buttons = [
        for (final finder in [
          inCard('monitor', find.text('Dejar de proyectar')),
          sizeButton('monitor', 100),
          anyShadeButton('monitor'),
        ])
          tester.getRect(finder),
      ];
      for (final rect in buttons) {
        expect(card.expandToInclude(rect), card);
        if (window == desktopWindow) {
          expect(rect.center.dy, closeTo(buttons.first.center.dy, 1));
        }
      }

      await tester.ensureVisible(anyShadeButton('monitor'));
      await tester.pumpAndSettle();
      await openShade(tester, 'monitor');
      await chooseShade(tester, ImageShade.half);
      expect(sizeSlider.hitTestable(), findsOneWidget);
      for (final label in [_warning, 'Restablecer', 'Cancelar', 'Guardar']) {
        expect(inDialog(find.text(label)).hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('024 CA-15 resetting waits for the save', (tester) async {
    await pumpShades(tester);
    await openShade(tester, 'monitor');
    expect(find.text(_warning), findsNothing);
    final window = tester.getRect(sizeSlider);
    await chooseShade(tester, ImageShade.half);
    expect(find.text(_warning), findsOneWidget);
    expect(tester.getRect(sizeSlider), window);
    await pressInDialog(tester, 'Guardar');

    await openShade(tester, 'monitor');
    await pressInDialog(tester, 'Restablecer');
    expect(chosenShade(tester), 100);
    expect(find.text(_warning), findsNothing);
    expect(shadeIn(tester, preview(0)), ImageShade.half);

    await pressInDialog(tester, 'Guardar');
    expect(shadeIn(tester, preview(0)), ImageShade.full);
  });

  testWidgets('024 CA-16 losing the image closes the window', (tester) async {
    final bible = FakeBible();
    await pumpShades(tester, bible: bible);
    final saved = bible.settings;
    await openShade(tester, 'monitor');
    await chooseShade(tester, ImageShade.quarter);

    await useColor(tester);

    expect(sizeDialog, findsNothing);
    expect(outputCard('monitor'), findsOneWidget);
    expect(bible.settings, saved);
    expect(tester.takeException(), isNull);
  });
}
