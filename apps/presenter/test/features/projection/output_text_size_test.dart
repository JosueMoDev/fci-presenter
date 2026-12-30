import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/fake_bible.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';
import '../../support/text_sizes.dart';

const _tolerance = 2.0;
const _notSaved = 'No se pudo guardar el tamaño. Vale hasta cerrar la app.';
const _operatorMonitor = Output(
  id: 'operator',
  name: 'Monitor del operador',
  width: 1920,
  height: 1080,
  hasOperator: true,
);

void main() {
  setUpAll(loadRealFonts);

  bool hasFocus(WidgetTester tester, Finder finder) =>
      finder.evaluate().isNotEmpty &&
      Focus.of(tester.element(finder)).hasPrimaryFocus;

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tabTo(WidgetTester tester, Finder finder) async {
    for (var step = 0; step < 40 && !hasFocus(tester, finder); step++) {
      await press(tester, LogicalKeyboardKey.tab);
    }
    expect(hasFocus(tester, finder), isTrue);
  }

  testWidgets('023 CA-01 every card has its button', (tester) async {
    await pumpTextSizes(tester);
    await pressInCard(tester, 'monitor', 'Proyectar');

    for (final id in ['monitor', 'tablet']) {
      expect(sizeButton(id, 100).hitTestable(), findsOneWidget);
    }

    await applySize(tester, 'tablet', OutputTextSize.eighty);

    expect(sizeButton('tablet', 80), findsOneWidget);
    expect(sizeButton('monitor', 100), findsOneWidget);

    await applySize(tester, 'tablet', OutputTextSize.normal);

    expect(sizeButton('tablet', 100), findsOneWidget);
  });

  testWidgets('023 CA-02 the window belongs to its output', (tester) async {
    await pumpTextSizes(tester);
    await applySize(tester, 'tablet', OutputTextSize.seventy);

    for (final (output, size) in [(monitor, 100), (tablet, 70)]) {
      await pressInCard(tester, output.id, 'Aa');

      expect(inDialog(find.text('Tamaño del texto')), findsOneWidget);
      expect(inDialog(find.text(output.name)), findsOneWidget);
      expect(chosenPercent(tester), size);
      expect(inDialog(find.text('$size %')), findsOneWidget);
      expect(
        tester.getSize(sizeSample).aspectRatio,
        closeTo(output.width / output.height, 0.02),
      );
      expect(
        tester.widget<OutputView>(sizeSample).state.liveFragment,
        longSong.fragments.first,
      );
      await pressInDialog(tester, 'Cancelar');
    }
  });

  testWidgets('023 CA-02 without live text the window has an example', (
    tester,
  ) async {
    await pumpTextSizes(tester, isLive: false);

    await pressInCard(tester, 'monitor', 'Aa');

    final sample = tester.widget<OutputView>(sizeSample).state;
    expect(sample.liveFragment?.text, isNotEmpty);
    expect(shownState(tester).liveFragment, isNull);
  });

  testWidgets('023 CA-03 choosing a size only changes the example', (
    tester,
  ) async {
    final bible = FakeBible();
    await pumpTextSizes(tester, bible: bible);
    await pressInCard(tester, 'monitor', 'Proyectar');
    final saved = bible.settings;
    final drawn = textSizeIn(tester, cardDrawing('monitor'));
    final previewed = textSizeIn(tester, preview(0));
    await pressInCard(tester, 'monitor', 'Aa');
    final full = textSizeIn(tester, sizeSample);

    await chooseSize(tester, OutputTextSize.seventy);

    expect(chosenPercent(tester), 70);
    expect(textSizeIn(tester, sizeSample), closeTo(full * 0.7, 0.01));
    expect(textSizeIn(tester, cardDrawing('monitor')), drawn);
    expect(textSizeIn(tester, preview(0)), previewed);
    expect(bible.settings, saved);
  });

  testWidgets('023 CA-04 CA-05 applying changes only that output', (
    tester,
  ) async {
    await pumpTextSizes(tester);
    for (final id in ['monitor', 'tablet']) {
      await pressInCard(tester, id, 'Proyectar');
    }
    final views = [
      cardDrawing('monitor'),
      preview(0),
      cardDrawing('tablet'),
      preview(1),
    ];
    final before = [for (final view in views) textSizeIn(tester, view)];
    final live = shownState(tester);

    await applySize(tester, 'monitor', OutputTextSize.eighty);

    expect(sizeDialog, findsNothing);
    for (final (index, share) in [0.8, 0.8, 1.0, 1.0].indexed) {
      expect(
        textSizeIn(tester, views[index]),
        closeTo(before[index] * share, 0.01),
      );
    }
    expect(shownState(tester), live);
  });

  for (final (name, close) in <(String, Future<void> Function(WidgetTester))>[
    ('Cancelar', (tester) => pressInDialog(tester, 'Cancelar')),
    (
      'Esc',
      (tester) async {
        await press(tester, LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      },
    ),
  ]) {
    testWidgets('023 CA-06 $name changes nothing', (tester) async {
      final bible = FakeBible();
      await pumpTextSizes(tester, bible: bible);
      final saved = bible.settings;
      final previewed = textSizeIn(tester, preview(0));
      await pressInCard(tester, 'monitor', 'Aa');
      await chooseSize(tester, OutputTextSize.seventy);

      await close(tester);

      expect(sizeDialog, findsNothing);
      expect(sizeButton('monitor', 100), findsOneWidget);
      expect(textSizeIn(tester, preview(0)), previewed);
      expect(bible.settings, saved);
    });
  }

  testWidgets('023 CA-09 the size returns with its output', (tester) async {
    final bible = FakeBible();
    final gateway = await pumpTextSizes(tester, bible: bible);
    await applySize(tester, 'monitor', OutputTextSize.eighty);

    gateway.connect([tablet]);
    await tester.pumpAndSettle();
    expect(outputCard('monitor'), findsNothing);
    gateway.connect([monitor, tablet]);
    await tester.pumpAndSettle();
    expect(sizeButton('monitor', 80), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpTextSizes(tester, bible: bible);
    expect(sizeButton('monitor', 80), findsOneWidget);
    expect(sizeButton('tablet', 100), findsOneWidget);
  });

  testWidgets('023 CA-11 the settings and the sizes keep each other', (
    tester,
  ) async {
    final bible = FakeBible();
    await pumpTextSizes(tester, bible: bible);
    await applySize(tester, 'monitor', OutputTextSize.eighty);

    await openSection(tester, 'settings');
    await tapText(tester, 'Lila');
    await tapText(tester, 'Aplicar');
    await openSection(tester, 'outputs');

    expect(sizeButton('monitor', 80), findsOneWidget);
    expect(bible.settings.theme.tone, TextTone.lilac);

    await applySize(tester, 'tablet', OutputTextSize.oneHundredTwenty);

    expect(sizeButton('tablet', 120), findsOneWidget);
    expect(sizeButton('monitor', 80), findsOneWidget);
    expect(bible.settings.theme.tone, TextTone.lilac);
  });

  testWidgets('023 CA-12 a size that cannot be saved still applies', (
    tester,
  ) async {
    await pumpTextSizes(tester, bible: FakeBible()..failsToSaveSettings = true);

    await applySize(tester, 'monitor', OutputTextSize.eighty);

    expect(sizeButton('monitor', 80), findsOneWidget);
    expect(find.text(_notSaved), findsOneWidget);
  });

  testWidgets('023 CA-13 the keyboard is enough', (tester) async {
    await pumpTextSizes(tester);
    final live = shownState(tester);
    await tabTo(tester, sizeButton('monitor', 100));
    await press(tester, LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(sizeDialog, findsOneWidget);

    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(chosenPercent(tester), 110);
    for (var step = 0; step < 3; step++) {
      await press(tester, LogicalKeyboardKey.arrowLeft);
    }
    expect(chosenPercent(tester), 80);
    await tabTo(tester, inDialog(find.text('Guardar')));
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(sizeDialog, findsNothing);
    final button = sizeButton('monitor', 80);
    expect(button, findsOneWidget);
    expect(hasFocus(tester, button), isTrue);
    expect(shownState(tester), live);
  });

  for (final window in [desktopWindow, narrowWindow]) {
    testWidgets('023 CA-14 nothing is cut in $window', (tester) async {
      await pumpTextSizes(
        tester,
        outputs: [monitor, _operatorMonitor],
        window: window,
      );
      await reveal(tester, inCard('monitor', find.text('Proyectar')));
      await pressInCard(tester, 'monitor', 'Proyectar');

      for (final (id, toggle) in [
        ('monitor', 'Dejar de proyectar'),
        ('operator', 'Proyectar en ventana pequeña'),
      ]) {
        final card = tester.getRect(outputCard(id));
        final projecting = tester.getRect(inCard(id, find.text(toggle)));
        final text = tester.getRect(sizeButton(id, 100));
        for (final rect in [projecting, text]) {
          expect(card.expandToInclude(rect), card);
        }
        expect(projecting.overlaps(text), isFalse);
      }

      await reveal(tester, sizeButton('monitor', 100));
      await pressInCard(tester, 'monitor', 'Aa');

      expect(sizeSlider.hitTestable(), findsOneWidget);
      for (final label in ['Restablecer', 'Cancelar', 'Guardar']) {
        expect(inDialog(find.text(label)).hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('023 CA-16 the slider only rests on its seven sizes', (
    tester,
  ) async {
    await pumpTextSizes(tester);
    await pressInCard(tester, 'monitor', 'Aa');

    for (final (index, size) in OutputTextSize.values.indexed) {
      await tester.tapAt(sizeStop(tester, index));
      await tester.pumpAndSettle();
      expect(chosenPercent(tester), size.percent);
      final percent = inDialog(find.text('${size.percent} %'));
      expect(
        tester.getCenter(percent).dx,
        closeTo(sizeStop(tester, index).dx, 0.5),
      );
      expect(inDialog(find.textContaining('%')), findsOneWidget);

      final stop = tester.getCenter(
        inDialog(find.byKey(ValueKey('slider-stop-$index'))),
      );
      expect(stop.dx, closeTo(sizeStop(tester, index).dx, 0.5));
    }
    expect(find.byKey(const ValueKey('slider-stop-7')), findsNothing);

    await tester.tapAt(sizeStop(tester, 1.3));
    await tester.pumpAndSettle();
    expect(chosenPercent(tester), 80);

    await tester.dragFrom(
      sizeStop(tester, 1),
      sizeStop(tester, 5.2) - sizeStop(tester, 1),
    );
    await tester.pumpAndSettle();
    expect(chosenPercent(tester), 120);

    Color? colorOf(int index) {
      final box = tester.widget<DecoratedBox>(
        find.byKey(ValueKey('slider-stop-$index')),
      );
      return (box.decoration as BoxDecoration).color;
    }

    final palette = tester.element(sizeSlider).palette;
    for (var index = 0; index < 7; index++) {
      expect(colorOf(index) == palette.text, index == 3);
    }
  });

  testWidgets('023 CA-17 resetting waits for the save', (tester) async {
    await pumpTextSizes(tester);
    final normal = textSizeIn(tester, preview(0));
    await applySize(tester, 'monitor', OutputTextSize.eighty);
    await pressInCard(tester, 'monitor', 'Aa');
    final small = textSizeIn(tester, sizeSample);

    await pressInDialog(tester, 'Restablecer');

    expect(chosenPercent(tester), 100);
    expect(textSizeIn(tester, sizeSample), closeTo(small / 0.8, 0.01));
    expect(textSizeIn(tester, preview(0)), closeTo(normal * 0.8, 0.01));

    await pressInDialog(tester, 'Guardar');

    expect(sizeButton('monitor', 100), findsOneWidget);
    expect(textSizeIn(tester, preview(0)), closeTo(normal, 0.01));
  });

  testWidgets('023 CA-18 the sizes are the approved ones', (tester) async {
    await pumpTextSizes(tester);
    await pressInCard(tester, 'monitor', 'Aa');

    final window = tester.getRect(
      find.descendant(of: sizeDialog, matching: find.byType(Material)).first,
    );
    final sample = tester.getRect(sizeSample);
    expect(window.width, closeTo(560, _tolerance));
    expect(sample.width, closeTo(512, _tolerance));
    expect(sample.left - window.left, closeTo(24, _tolerance));

    final slider = SliderTheme.of(tester.element(sizeSlider));
    expect(slider.trackHeight, 6);
    expect(
      slider.thumbShape?.getPreferredSize(true, true),
      const Size.square(26),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('slider-stop-0'))),
      const Size.square(4),
    );
    final buttons = inDialog(find.bySubtype<ButtonStyleButton>());
    expect(buttons, findsNWidgets(3));
    for (var index = 0; index < 3; index++) {
      expect(tester.getSize(buttons.at(index)).height, 38);
    }
    expect(
      tester.getRect(find.text('Restablecer')).left - window.left,
      closeTo(24, _tolerance),
    );
    expect(
      window.right - tester.getRect(buttons.last).right,
      closeTo(24, _tolerance),
    );
  });
}
