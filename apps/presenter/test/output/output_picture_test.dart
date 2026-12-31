import 'dart:async';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/output/output_picture.dart';
import 'package:presenter/output/output_text.dart';
import 'package:presenter/output/output_view.dart';
import 'package:presenter/output/picture_cache.dart';

final ProjectableContent _pdf = ServiceFile.pdf(
  id: 'pdf',
  name: 'Informe.pdf',
  file: 'servicio-1.pdf',
  pageCount: 200,
);
const _line = Fragment(id: '1', text: 'Canto');
const _song = ProjectionState(
  liveContent: ProjectableContent(
    origin: ContentOrigin(module: 'songs', id: 's'),
    title: 'Canto',
    fragments: [_line],
  ),
  liveFragment: _line,
);

ProjectionState _page(int number) => ProjectionState(
  liveContent: _pdf,
  liveFragment: _pdf.fragments[number - 1],
);

void main() {
  late Map<int, ui.Image> images;
  late List<int> loaded;
  late Map<int, Completer<void>> gates;
  late Set<int> missing;
  late PictureCache pictures;

  setUp(() async {
    images = {
      for (var page = 1; page <= 20; page++)
        page: await createTestImage(width: page),
    };
    loaded = [];
    gates = {};
    missing = {};
  });

  void createPictures() {
    pictures = PictureCache(
      load: (picture) async {
        final page = picture.page ?? 0;
        loaded.add(page);
        await gates[page]?.future;
        return missing.contains(page) ? null : images[page]?.clone();
      },
    );
    addTearDown(pictures.dispose);
  }

  Future<void> show(WidgetTester tester, ProjectionState state) async {
    await tester.pumpWidget(OutputView(state: state, pictures: pictures));
    await tester.pumpAndSettle();
  }

  int? shownPage(WidgetTester tester) {
    final shown = find.byType(OutputPicture).evaluate().firstOrNull?.widget;
    return shown is OutputPicture ? shown.picture.width : null;
  }

  testWidgets('033 CA-05 the page is whole, on black, without text', (
    tester,
  ) async {
    createPictures();
    await show(tester, _page(2));
    expect(shownPage(tester), 2);
    final image = tester.widget<RawImage>(find.byType(RawImage));
    expect(image.fit, BoxFit.contain);
    expect(find.byType(OutputText), findsNothing);
    final box = find.descendant(
      of: find.byType(OutputPicture),
      matching: find.byType(ColoredBox),
    );
    expect(tester.widget<ColoredBox>(box).color, const Color(0xFF000000));
  });

  testWidgets('033 CA-06 the current one stays until the next is ready', (
    tester,
  ) async {
    createPictures();
    await show(tester, _song);
    gates[5] = Completer();
    await show(tester, _page(5));
    expect(find.byType(OutputText), findsOneWidget);
    gates[5]?.complete();
    await tester.pumpAndSettle();
    expect(shownPage(tester), 5);

    gates[9] = Completer();
    await show(tester, _page(9));
    expect(shownPage(tester), 5);
    await show(tester, _page(1));
    gates[9]?.complete();
    await tester.pumpAndSettle();
    expect(shownPage(tester), 1);
  });

  testWidgets('033 CA-06 the neighbors are ready before they are asked', (
    tester,
  ) async {
    createPictures();
    await show(tester, _page(5));
    expect(loaded, [5, 6, 4]);
    await tester.pumpWidget(OutputView(state: _page(6), pictures: pictures));
    expect(shownPage(tester), 6);
  });

  testWidgets('033 CA-07 a page that fails keeps the current one', (
    tester,
  ) async {
    createPictures();
    missing.add(8);
    await show(tester, _page(1));
    await show(tester, _page(8));
    expect(shownPage(tester), 1);
    await show(tester, _page(2));
    expect(shownPage(tester), 2);
  });

  testWidgets('033 CA-08 only a few pages stay in memory', (tester) async {
    createPictures();
    for (var page = 1; page <= 20; page++) {
      await show(tester, _page(page));
    }
    var open = 0;
    for (var page = 1; page <= 20; page++) {
      final kept = pictures.take(Picture(file: 'servicio-1.pdf', page: page));
      if (kept != null) open++;
      kept?.dispose();
    }
    expect(open, lessThanOrEqualTo(6));
  });

  testWidgets('033 CA-09 black, clear and hide act without waiting', (
    tester,
  ) async {
    createPictures();
    await show(tester, _page(1));
    gates[9] = Completer();
    await show(tester, _page(9));
    await tester.pumpWidget(
      OutputView(
        state: _page(9).copyWith(mode: ProjectionMode.black),
        pictures: pictures,
      ),
    );
    expect(find.byType(OutputPicture), findsNothing);
    await tester.pumpWidget(
      OutputView(state: const ProjectionState(), pictures: pictures),
    );
    expect(find.byType(OutputPicture), findsNothing);
    gates[9]?.complete();
    await tester.pumpAndSettle();
    expect(find.byType(OutputPicture), findsNothing);
  });

  test('033 what nobody waits for is not loaded', () async {
    createPictures();
    gates[1] = Completer();
    final first = pictures.load(
      const Picture(file: 'a', page: 1),
      isWanted: () => true,
    );
    final skipped = pictures.load(
      const Picture(file: 'a', page: 2),
      isWanted: () => false,
    );
    gates[1]?.complete();
    (await first)?.dispose();
    expect(await skipped, isNull);
    expect(loaded, [1]);
  });
}
