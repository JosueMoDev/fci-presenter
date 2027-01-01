import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/projection/projection_screen.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/output/output_view.dart';

import 'fake_bible.dart';
import 'fake_display_gateway.dart';
import 'output_cards.dart';
import 'text_sizes.dart';

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(ProjectionScreen)));

Future<void> useImage(WidgetTester tester) async {
  unawaited(
    _container(tester).read(backgroundImageProvider.notifier).use('cielo.jpg'),
  );
  await tester.pumpAndSettle();
}

Future<void> useColor(WidgetTester tester) async {
  _container(tester).read(backgroundImageProvider.notifier).clear();
  await tester.pumpAndSettle();
}

Future<FakeDisplayGateway> pumpShades(
  WidgetTester tester, {
  List<Output> outputs = const [monitor, tablet],
  FakeBible? bible,
  Size window = desktopWindow,
  bool isLive = true,
}) async {
  final gateway = await pumpTextSizes(
    tester,
    outputs: outputs,
    bible: bible,
    window: window,
    isLive: isLive,
  );
  await useImage(tester);
  return gateway;
}

Finder shadeButton(String id, int percent) => inCard(
  id,
  find.byWidgetPredicate(
    (widget) =>
        widget is Semantics &&
        widget.properties.label == 'Degradado de la imagen, $percent %',
  ),
);

Finder anyShadeButton(String id) => inCard(
  id,
  find.byWidgetPredicate(
    (widget) => widget is Tooltip && widget.message == 'Degradado de la imagen',
  ),
);

ImageShade shadeIn(WidgetTester tester, Finder view) =>
    tester.widget<OutputView>(view).imageShade;

int chosenShade(WidgetTester tester) =>
    ImageShade.values[tester.widget<Slider>(sizeSlider).value.round()].percent;

Offset shadeStop(WidgetTester tester, int index) {
  const thumbRadius = 13;
  final slider = tester.getRect(sizeSlider);
  final step =
      (slider.width - thumbRadius * 2) / (ImageShade.values.length - 1);
  return Offset(slider.left + thumbRadius + step * index, slider.center.dy);
}

Future<void> openShade(WidgetTester tester, String id) async {
  await tester.ensureVisible(anyShadeButton(id));
  await tester.pumpAndSettle();
  await tester.tap(anyShadeButton(id));
  await tester.pumpAndSettle();
}

Future<void> chooseShade(WidgetTester tester, ImageShade shade) async {
  await tester.tapAt(shadeStop(tester, shade.index));
  await tester.pumpAndSettle();
}

Future<void> applyShade(
  WidgetTester tester,
  String id,
  ImageShade shade,
) async {
  await openShade(tester, id);
  await chooseShade(tester, shade);
  await pressInDialog(tester, 'Guardar');
}
