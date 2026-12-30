import 'package:core/core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/projection/widgets/output_previews.dart';
import 'package:presenter/output/output_view.dart';

import 'fake_assets.dart';
import 'fake_bible.dart';
import 'fake_display_gateway.dart';
import 'fake_repositories.dart';
import 'library_app.dart';
import 'operator_panel.dart';
import 'output_cards.dart';

const monitor = Output(
  id: 'monitor',
  name: 'PA278QV',
  width: 2560,
  height: 1440,
);
const tablet = Output(
  id: 'tablet',
  name: 'Sidecar Display',
  width: 2138,
  height: 1332,
);

Finder get sizeDialog => find.byType(Dialog);

Finder inDialog(Finder finder) =>
    find.descendant(of: sizeDialog, matching: finder);

Finder get sizeSample => inDialog(find.byType(OutputView));

Finder cardDrawing(String id) => inCard(id, find.byType(OutputView));

Finder preview(int index) => find
    .descendant(
      of: find.byType(OutputPreviews),
      matching: find.byType(OutputView),
    )
    .at(index);

double textSizeIn(WidgetTester tester, Finder view) {
  final text = find.descendant(of: view, matching: find.byType(RichText)).first;
  return tester.renderObject<RenderParagraph>(text).text.style?.fontSize ?? 0;
}

Future<FakeDisplayGateway> pumpTextSizes(
  WidgetTester tester, {
  List<Output> outputs = const [monitor, tablet],
  FakeBible? bible,
  Size window = desktopWindow,
  bool isLive = true,
  FakeAssets? assets,
}) async {
  final gateway = FakeDisplayGateway();
  await pumpLibraryApp(
    tester,
    gateway: gateway,
    bible: bible,
    assets: assets,
    songs: FakeSongRepository([longSongEntity]),
  );
  if (isLive) {
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(1));
  }
  tester.view.physicalSize = window;
  await tester.pumpAndSettle();
  await openSection(tester, 'outputs');
  gateway.connect(outputs);
  await tester.pumpAndSettle();
  return gateway;
}

Finder sizeButton(String id, int percent) => inCard(
  id,
  find.byWidgetPredicate(
    (widget) =>
        widget is Text &&
        widget.data == 'Aa' &&
        widget.semanticsLabel == 'Tamaño del texto, $percent %',
  ),
);

Finder get sizeSlider => inDialog(find.byType(Slider));

int chosenPercent(WidgetTester tester) => OutputTextSize
    .values[tester.widget<Slider>(sizeSlider).value.round()]
    .percent;

Offset sizeStop(WidgetTester tester, num index) {
  const thumbRadius = 13;
  final slider = tester.getRect(sizeSlider);
  final step =
      (slider.width - thumbRadius * 2) / (OutputTextSize.values.length - 1);
  return Offset(slider.left + thumbRadius + step * index, slider.center.dy);
}

Future<void> chooseSize(WidgetTester tester, OutputTextSize size) async {
  await tester.tapAt(sizeStop(tester, size.index));
  await tester.pumpAndSettle();
}

Future<void> pressInDialog(WidgetTester tester, String label) async {
  await tester.tap(inDialog(find.text(label)));
  await tester.pumpAndSettle();
}

Future<void> applySize(
  WidgetTester tester,
  String id,
  OutputTextSize size,
) async {
  await pressInCard(tester, id, 'Aa');
  await chooseSize(tester, size);
  await pressInDialog(tester, 'Guardar');
}
