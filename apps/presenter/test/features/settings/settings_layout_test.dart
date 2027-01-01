import 'package:core/core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/features/projection/projection_screen.dart';
import 'package:presenter/features/settings/widgets/settings_panel.dart';
import 'package:presenter/features/settings/widgets/theme_sample.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_bible.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';
import '../../support/real_fonts.dart';

const _desktop = Size(1280, 800);
const _narrow = Size(800, 700);
const _tolerance = 2.0;
const _longLocation = AssetLocation(
  path:
      '/Volumes/Disco de la iglesia/Multimedia/Proyección/Domingos '
      'e imágenes para el culto de la mañana y de la noche',
  permission: 'abc',
);

double _contrast(Color one, Color other) {
  final lights = [one.computeLuminance(), other.computeLuminance()]..sort();
  return (lights.last + 0.05) / (lights.first + 0.05);
}

void main() {
  late FakeAssets assets;
  late FakeBible bible;

  setUpAll(() async {
    await loadRealFonts();
    await FakeAssets.prepare();
  });
  setUp(() {
    assets = FakeAssets();
    bible = FakeBible();
  });

  Future<void> openSettings(
    WidgetTester tester, {
    Size window = _desktop,
  }) async {
    await pumpLibraryApp(tester, bible: bible, assets: assets);
    tester.view.physicalSize = window;
    await tester.pumpAndSettle();
    await openSection(tester, 'settings');
  }

  Finder inSettings(Finder finder) =>
      find.descendant(of: find.byType(SettingsPanel), matching: finder);

  Finder option(String label) => find.ancestor(
    of: inSettings(find.text(label)),
    matching: find.byType(ChoiceButton),
  );

  Finder inOption(String label, Finder finder) =>
      find.descendant(of: option(label), matching: finder);

  TextStyle? letterStyle(WidgetTester tester, String label, String letter) =>
      tester.widget<Text>(inOption(label, find.text(letter))).style;

  ButtonStyle? buttonStyle(WidgetTester tester, Finder choice) => tester
      .widget<OutlinedButton>(
        find.descendant(of: choice, matching: find.byType(OutlinedButton)),
      )
      .style;

  void expectChosen(WidgetTester tester, Finder choice) {
    final palette = tester.element(find.byType(ProjectionScreen)).palette;
    final style = buttonStyle(tester, choice);
    expect(style?.backgroundColor?.resolve({}), palette.accentSurface);
    expect(style?.side?.resolve({})?.color, palette.accent);
  }

  BoxDecoration circleOf(WidgetTester tester, String label) => tester
      .widgetList<DecoratedBox>(inOption(label, find.byType(DecoratedBox)))
      .map((box) => box.decoration)
      .whereType<BoxDecoration>()
      .singleWhere((decoration) => decoration.shape == BoxShape.circle);

  testWidgets('CA-01 everything is seen without scrolling', (tester) async {
    await openSettings(tester);

    expect(tester.takeException(), isNull);
    for (final text in [
      'Tema de proyección',
      'Con sombra',
      'Oscuro',
      'ABC',
      'Carpeta de recursos',
      'Cambiar ubicación',
      'Restablecer',
      'Aplicar',
    ]) {
      expect(inSettings(find.text(text)).hitTestable(), findsOneWidget);
    }
    for (final scrollable in tester.stateList<ScrollableState>(
      inSettings(find.byType(Scrollable)),
    )) {
      expect(scrollable.position.maxScrollExtent, 0);
    }
  });

  testWidgets('CA-02 a narrow window uses one column', (tester) async {
    await openSettings(tester, window: _narrow);

    expect(tester.takeException(), isNull);
    expect(find.text('Aplicar').hitTestable(), findsOneWidget);
    final sample = tester.getRect(find.byType(ThemeSample));
    final family = tester.getRect(inSettings(find.text('Letra')));
    expect(family.top, greaterThanOrEqualTo(sample.bottom));
    expect(family.left, closeTo(sample.left, _tolerance));
  });

  testWidgets('CA-03 the sections follow the approved order', (tester) async {
    await openSettings(tester);
    Rect at(String text) => tester.getRect(inSettings(find.text(text)));
    final sample = tester.getRect(find.byType(ThemeSample));

    expect(at('Tema de proyección').bottom, lessThan(sample.top));
    for (final label in ['Letra', 'Grosor']) {
      expect(at(label).left, greaterThan(sample.right));
      expect(at(label).top, greaterThanOrEqualTo(sample.top));
      expect(at(label).bottom, lessThan(sample.bottom));
    }
    for (final (left, right) in [
      ('Tamaño máximo', 'Color del texto'),
      ('Alineación', 'Sombra'),
      ('Biblia', 'Apariencia'),
    ]) {
      expect(at(left).top, closeTo(at(right).top, _tolerance));
      expect(at(left).left, closeTo(sample.left, _tolerance));
      expect(at(right).left, closeTo(at('Letra').left, _tolerance));
    }
    final tops = [
      sample.bottom,
      at('Tamaño máximo').top,
      at('Alineación').top,
      at('Biblia').top,
      at('Carpeta de recursos').top,
      at('Aplicar').top,
    ];
    expect(tops, [...tops]..sort());
  });

  testWidgets('CA-04 letter samples look like what is projected', (
    tester,
  ) async {
    await openSettings(tester);

    for (final (label, theme) in [
      ('Sencilla', const ProjectionTheme()),
      ('Con serifa', const ProjectionTheme(family: TextFamily.serif)),
    ]) {
      expect(
        letterStyle(tester, label, 'Aa')?.fontFamily,
        OutputStyle.text(20, theme).fontFamily,
      );
    }
    expect(letterStyle(tester, 'Delgada', 'Aa')?.fontWeight, FontWeight.w400);
    expect(letterStyle(tester, 'Gruesa', 'Aa')?.fontWeight, FontWeight.w700);
    for (final label in ['Sencilla', 'Con serifa', 'Delgada', 'Gruesa']) {
      expect(
        letterStyle(tester, label, 'Aa')?.fontSize,
        letterStyle(tester, 'Sin sombra', 'A')?.fontSize,
      );
    }
    final sizes = [
      for (final label in ['Grande', 'Mediano', 'Pequeño'])
        letterStyle(tester, label, 'A')?.fontSize ?? 0,
    ];
    expect(sizes[0], greaterThan(sizes[1]));
    expect(sizes[1], greaterThan(sizes[2]));
    expect(letterStyle(tester, 'Sin sombra', 'A')?.shadows ?? [], isEmpty);
    expect(letterStyle(tester, 'Con sombra', 'A')?.shadows, isNotEmpty);
  });

  testWidgets('CA-04 color, alignment and appearance have a sample', (
    tester,
  ) async {
    await openSettings(tester);

    for (final (index, label) in ['Blanco', 'Crema', 'Lila'].indexed) {
      expect(
        circleOf(tester, label).color,
        OutputStyle.colorOf(TextTone.values[index]),
      );
    }
    final icons = {
      for (final label in ['Centro', 'Justificado'])
        tester.widget<LineIcon>(inOption(label, find.byType(LineIcon))).icon,
    };
    expect(icons, hasLength(2));
    for (final (label, name) in [
      ('Sistema', 'system'),
      ('Claro', 'light'),
      ('Oscuro', 'dark'),
    ]) {
      expect(
        inOption(label, find.byKey(ValueKey('appearance-sample-$name'))),
        findsOneWidget,
      );
    }
  });

  testWidgets('CA-05 the chosen option stands out and is announced', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openSettings(tester);
    expectChosen(tester, option('Sencilla'));

    await tapText(tester, 'Con serifa');

    expectChosen(tester, option('Con serifa'));
    expect(
      buttonStyle(tester, option('Sencilla'))?.backgroundColor?.resolve({}),
      isNot(tester.element(find.byType(SettingsPanel)).palette.accentSurface),
    );
    expect(
      tester.getSemantics(option('Con serifa')),
      isSemantics(label: 'Con serifa', isSelected: true),
    );
    semantics.dispose();
  });

  for (final appearance in [Appearance.light, Appearance.dark]) {
    testWidgets('CA-06 color samples stand out in ${appearance.name}', (
      tester,
    ) async {
      bible.settings = AppSettings(appearance: appearance);
      await openSettings(tester);
      final palette = tester.element(find.byType(SettingsPanel)).palette;

      for (final label in ['Blanco', 'Crema', 'Lila']) {
        final circle = circleOf(tester, label);
        final edges = [?circle.color, ?circle.border?.top.color];
        for (final surface in [palette.raised, palette.accentSurface]) {
          expect(
            edges.any((edge) => _contrast(edge, surface) >= 3),
            isTrue,
            reason: label,
          );
        }
      }
    });
  }

  testWidgets('CA-07 a long path never moves or covers the buttons', (
    tester,
  ) async {
    await openSettings(tester);
    final change = tester.getRect(find.text('Cambiar ubicación'));
    assets.nextLocation = _longLocation;

    await tapText(tester, 'Cambiar ubicación');

    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text('Cambiar ubicación')), change);
    expect(find.text('Abrir carpeta').hitTestable(), findsOneWidget);
    expect(
      tester.getRect(find.text(_longLocation.folder)).right,
      lessThan(change.left),
    );
    expect(find.byTooltip(_longLocation.folder), findsOneWidget);
    expect(find.textContaining('se moverán'), findsNothing);
  });

  testWidgets('CA-07 the card shows the folder without a count', (
    tester,
  ) async {
    await openSettings(tester);

    final title = tester.getRect(find.text('Carpeta de recursos'));
    final path = tester.getRect(find.text(FakeAssets.defaultFolder));
    expect(path.top, greaterThanOrEqualTo(title.bottom));
    expect(inSettings(find.textContaining('2 imágenes')), findsNothing);
  });

  testWidgets('CA-09 the sizes are the approved ones', (tester) async {
    await openSettings(tester);
    Rect button(String label) => tester.getRect(option(label));
    final sample = tester.getRect(find.byType(ThemeSample));

    expect(sample.width / sample.height, closeTo(16 / 9, 0.02));
    expect(button('Sencilla').left - sample.right, closeTo(18, _tolerance));
    for (final label in ['Sencilla', 'Con serifa', 'Delgada', 'Gruesa']) {
      expect(button(label).height, closeTo(49, _tolerance));
    }
    for (final label in ['Grande', 'Lila', 'Centro', 'Con sombra', 'Claro']) {
      expect(button(label).height, closeTo(38, _tolerance));
    }
    for (final (first, last) in [
      ('Sencilla', 'Con serifa'),
      ('Delgada', 'Gruesa'),
      ('Grande', 'Pequeño'),
      ('Blanco', 'Lila'),
      ('Centro', 'Justificado'),
      ('Sin sombra', 'Con sombra'),
      ('Sistema', 'Oscuro'),
    ]) {
      expect(
        button(last).right - button(first).left,
        closeTo(sample.width, _tolerance),
        reason: first,
      );
    }
    expect(
      button('Con serifa').left - button('Sencilla').right,
      closeTo(8, _tolerance),
    );
  });

  testWidgets('CA-14 samples and names are aligned', (tester) async {
    await openSettings(tester);
    double baselineOf(Finder text) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: text, matching: find.byType(RichText)),
      );
      final baseline = paragraph.getDryBaseline(
        paragraph.constraints,
        TextBaseline.alphabetic,
      );
      return tester.getTopLeft(text).dy + (baseline ?? 0);
    }

    for (final (label, letter) in [
      for (final label in ['Sencilla', 'Con serifa', 'Delgada', 'Gruesa'])
        (label, 'Aa'),
      for (final label in ['Grande', 'Mediano', 'Pequeño', 'Con sombra'])
        (label, 'A'),
    ]) {
      expect(
        baselineOf(inOption(label, find.text(letter))),
        closeTo(baselineOf(inOption(label, find.text(label))), 0.5),
        reason: label,
      );
    }
    expect(
      tester.getRect(option('Sistema')).top,
      closeTo(tester.getRect(option('ABC')).top, 0.5),
    );
    for (final label in ['Centro', 'Justificado']) {
      expect(
        tester.getCenter(inOption(label, find.byType(LineIcon))).dy,
        closeTo(tester.getCenter(option(label)).dy, 0.5),
      );
    }
  });

  testWidgets('CA-10 the Bible tab uses the same chosen style', (tester) async {
    await openSettings(tester);
    await openSection(tester, 'bible');

    expectChosen(
      tester,
      find.byWidgetPredicate(
        (widget) => widget is ChoiceButton && widget.isSelected,
      ),
    );
  });

  testWidgets('CA-11 lilac replaces yellow and can be read', (tester) async {
    await openSettings(tester);
    expect(find.text('Amarillo'), findsNothing);

    await tapText(tester, 'Lila');

    final tone = tester
        .widget<ThemeSample>(find.byType(ThemeSample))
        .theme
        .tone;
    final color = OutputStyle.colorOf(tone);
    expect(color, const Color(0xFFE9E0FF));
    for (final style in OutputBackgroundStyle.values) {
      for (final background in style.gradient.colors) {
        expect(_contrast(color, background), greaterThan(4.2));
      }
    }
  });
}
