import 'dart:io';

import 'package:core/core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/files/file_import_notifier.dart';
import 'package:presenter/features/files/widgets/picture_grid.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_pictures.dart';
import '../../support/focus.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

void main() {
  final grid = find.byType(PictureGrid);
  final play = find.text('Reproducir');

  Finder card(int index) => planRow(ServiceSection.files, index);
  Finder tile(int number) => keyed('picture-$number');

  late Directory folder;
  late File report;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('files');
    report = File('${folder.path}/Informe.pdf')..writeAsStringSync('%PDF-3');
  });
  tearDown(() => folder.deleteSync(recursive: true));
  setUpAll(FakeAssets.prepare);

  Future<ServiceApp> openFiles(
    WidgetTester tester, {
    bool hasPdf = false,
    int pages = 3,
  }) async {
    final assets = FakeAssets();
    final app = ServiceApp(
      assets: assets,
      plan: hasPdf
          ? const ServicePlan().add(storedPdf(assets, pages: pages))
          : const ServicePlan(),
    );
    await app.open(tester);
    await openStep(tester, ServiceStep.files);
    return app;
  }

  Future<void> pick(
    WidgetTester tester,
    ServiceApp app,
    List<XFile> files,
  ) async {
    app.assets.nextFiles = files;
    await tapAndSettle(tester, keyed('add-files'));
  }

  Future<void> dragFile(
    WidgetTester tester,
    String event,
    Object? arguments,
  ) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'desktop_drop',
      const StandardMethodCodec().encodeMethodCall(
        MethodCall(event, arguments),
      ),
      (_) {},
    );
    await tester.pump();
  }

  Future<void> dropFile(WidgetTester tester, String path) async {
    await dragFile(tester, 'performOperation_macos', [
      {
        'path': path,
        'apple-bookmark': Uint8List(4),
        'isDirectory': false,
        'fromPromise': false,
      },
    ]);
    for (var step = 0; step < 10; step++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  testWidgets('033 CA-01 dropped files become cards and nothing is projected', (
    tester,
  ) async {
    final app = await openFiles(tester);
    final live = app.live;
    await dragFile(tester, 'updated', const [40.0, 850.0]);
    expect(find.text('Suelta aquí los archivos'), findsOneWidget);
    await dropFile(tester, report.path);
    expect(find.text('Suelta aquí los archivos'), findsNothing);
    await tester.pumpAndSettle();
    expect(inside(card(0), find.text('Informe.pdf')), findsOneWidget);
    expect(inside(card(0), find.text('3 páginas')), findsOneWidget);
    expect(inside(card(0), lineIcon(LineIcons.document)), findsOneWidget);
    expect(app.live, live);
    expect(app.assets.saved, hasLength(1));
  });

  testWidgets('033 CA-01 nothing is dropped behind an open window', (
    tester,
  ) async {
    final app = await openFiles(tester);
    await tapAndSettle(tester, find.text('?'));
    await dragFile(tester, 'updated', const [40.0, 850.0]);
    await dropFile(tester, report.path);
    await tester.pumpAndSettle();
    expect(app.assets.saved, isEmpty);
  });

  testWidgets('033 CA-01 photos picked together are one group', (tester) async {
    final app = await openFiles(tester);
    await pick(tester, app, [
      photoFile('b.jpg'),
      photoFile('a.jpg'),
      pdfFile('Informe.pdf'),
    ]);
    expect(inside(card(0), find.text('Informe.pdf')), findsOneWidget);
    expect(inside(card(1), find.text('a.jpg y 1 más')), findsOneWidget);
    expect(inside(card(1), find.text('2 imágenes')), findsOneWidget);
    expect(inside(card(1), lineIcon(LineIcons.image)), findsOneWidget);
  });

  testWidgets('033 CA-02 CA-03 the files are there when it opens again', (
    tester,
  ) async {
    final app = await openFiles(tester);
    await pick(tester, app, [pdfFile('Informe.pdf')]);
    await app.open(tester);
    await openStep(tester, ServiceStep.files);
    await tapAndSettle(tester, inside(card(0), play));
    expect(app.live.liveFragment?.picture?.page, 1);
  });

  testWidgets('033 CA-04 play projects the first page and opens the file', (
    tester,
  ) async {
    final app = await openFiles(tester, hasPdf: true);
    await tapAndSettle(tester, inside(card(0), play));
    expect(app.live.liveContent?.title, 'Informe.pdf');
    expect(app.live.liveFragment?.id, 'page-1');
    expect(grid, findsOneWidget);
    expect(find.text('3 PÁGINAS'), findsOneWidget);
    expect(find.text('Editar'), findsNothing);
  });

  testWidgets('033 CA-04 a click on the card only opens it', (tester) async {
    final app = await openFiles(tester, hasPdf: true);
    final live = app.live;
    await tapAndSettle(tester, inside(card(0), find.text('Informe.pdf')));
    expect(grid, findsOneWidget);
    expect(app.live, live);
  });

  testWidgets('033 CA-04 click, arrows and number project that page', (
    tester,
  ) async {
    final app = await openFiles(tester, hasPdf: true);
    await tapAndSettle(tester, inside(card(0), play));
    int? page() => app.live.liveFragment?.picture?.page;

    await tapAndSettle(tester, tile(3));
    expect(page(), 3);
    await tapKey(tester, left);
    expect(page(), 2);
    await tapKey(tester, right);
    expect(page(), 3);
    await typeDigits(tester, '1');
    expect(page(), 1);
  });

  testWidgets('033 CA-07 it says why a file was not added', (tester) async {
    final app = await openFiles(tester);
    final live = app.live;
    await pick(tester, app, [
      lockedPdfFile('clave.pdf'),
      pickedFile('video.mov'),
      brokenPhotoFile('rota.jpg'),
    ]);
    expect(find.textContaining('clave.pdf: tiene contraseña'), findsOneWidget);
    expect(find.textContaining('video.mov: solo se pueden'), findsOneWidget);
    expect(find.textContaining('rota.jpg: está dañado'), findsOneWidget);
    expect(card(0), findsNothing);
    expect(app.live, live);
    await tapAndSettle(tester, find.byTooltip('Cerrar aviso'));
    expect(find.textContaining('No se pudo agregar'), findsNothing);
  });

  testWidgets('033 CA-07 without the folder it asks to check it', (
    tester,
  ) async {
    final app = await openFiles(tester);
    app.assets.failsToSave = true;
    await pick(tester, app, [pdfFile('Informe.pdf')]);
    expect(find.textContaining('no se pudo guardar'), findsOneWidget);
    expect(app.container.read(fileImportProvider).isBusy, isFalse);
  });

  testWidgets('033 CA-07 a missing copy does not change what is live', (
    tester,
  ) async {
    final app = await openFiles(tester, hasPdf: true);
    final live = app.live;
    app.assets.saved.clear();
    app.container.invalidate(servicePlanProvider);
    await tester.pumpAndSettle();
    await tapAndSettle(tester, inside(card(0), play));
    expect(app.live, live);
    expect(find.text('No se encuentra Informe.pdf.'), findsOneWidget);
  });

  testWidgets('033 the images of a group are sorted and removed', (
    tester,
  ) async {
    final app = await openFiles(tester);
    await pick(tester, app, [
      photoFile('a.jpg'),
      photoFile('b.jpg'),
      photoFile('c.jpg'),
    ]);
    await tapAndSettle(tester, inside(card(0), play));
    List<String> names() => [
      for (final fragment in app.service.plan.items.single.content.fragments)
        fragment.text,
    ];

    await tapAndSettle(
      tester,
      inside(tile(1), find.byTooltip('Mover después')),
    );
    expect(names(), ['b.jpg', 'a.jpg', 'c.jpg']);
    expect(app.liveText, 'a.jpg');
    expect(inside(tile(2), find.byTooltip('Está en vivo')), findsOneWidget);

    await tapKey(tester, right);
    expect(app.liveText, 'c.jpg');
    await tapAndSettle(
      tester,
      inside(tile(1), find.byTooltip('Quitar imagen')),
    );
    expect(names(), ['a.jpg', 'c.jpg']);
    expect(app.assets.saved, hasLength(2));
    expect(app.liveText, 'c.jpg');
  });

  testWidgets('033 the copies are deleted when nobody uses them', (
    tester,
  ) async {
    final app = await openFiles(tester, hasPdf: true);
    final service = app.container.read(servicePlanProvider.notifier);
    await service.finish();
    expect(app.assets.saved, hasLength(1));
    await service.recover();
    await tester.pumpAndSettle();
    await openStep(tester, ServiceStep.files);
    await removeRow(tester, card(0));
    expect(card(0), findsNothing);
    expect(app.assets.saved, isEmpty);
  });

  testWidgets('033 CA-09 it clears and it restores the live page', (
    tester,
  ) async {
    final app = await openFiles(tester, hasPdf: true);
    await tapAndSettle(tester, inside(card(0), play));
    await tapKey(tester, right);
    await app.open(tester);
    expect(app.live.liveFragment?.picture?.page, 2);
    await tapKey(tester, delete, holding: command);
    expect(app.live.liveFragment, isNull);
  });

  testWidgets('033 CA-10 everything is done with the keyboard', (tester) async {
    final app = await openFiles(tester);
    app.assets.nextFiles = [photoFile('a.jpg'), photoFile('b.jpg')];
    await tabTo(tester, keyed('add-files'));
    await tapKey(tester, LogicalKeyboardKey.space);
    expect(card(0), findsOneWidget);

    await tapKey(tester, escapeKey);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, enter, holding: option);
    expect(app.liveText, 'a.jpg');
    expect(grid, findsOneWidget);
    await tabTo(tester, inside(tile(1), find.byTooltip('Mover después')));
    await tapKey(tester, LogicalKeyboardKey.space);
    expect(app.live.liveContent?.title, 'b.jpg y 1 más');
  });

  testWidgets('033 it fits in a small window', (tester) async {
    final app = await openFiles(tester, hasPdf: true);
    for (final window in [const Size(1100, 620), const Size(800, 900)]) {
      await app.open(tester, window: window);
      await openStep(tester, ServiceStep.files);
      await tapAndSettle(tester, inside(card(0), find.text('Informe.pdf')));
      expect(tester.takeException(), isNull);
      expect(grid, findsOneWidget);
    }
  });
}
