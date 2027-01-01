import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/assets/widgets/moving_screen.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_bible.dart';
import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

const _usb = AssetLocation(path: '/Volumes/USB', permission: 'abc');
const _usbFolder = '/Volumes/USB/fci/assets';

void main() {
  late FakeAssets assets;
  late FakeBible bible;

  setUpAll(FakeAssets.prepare);
  setUp(() {
    assets = FakeAssets()..nextLocation = _usb;
    bible = FakeBible();
  });

  Future<void> openSettings(WidgetTester tester) async {
    await pumpLibraryApp(
      tester,
      bible: bible,
      assets: assets,
      songs: FakeSongRepository([shortSongEntity]),
    );
    await openContent(tester, shortSong);
    await tapOn(tester, lineTile(2));
    await openSection(tester, 'settings');
  }

  bool isEnabled(WidgetTester tester, String label) => tester
      .widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text(label),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      )
      .enabled;

  Future<void> chooseAndApply(WidgetTester tester) async {
    await tapText(tester, 'Cambiar ubicación');
    await tapText(tester, 'Aplicar');
  }

  testWidgets('CA-06 shows the folder and opens it', (tester) async {
    await openSettings(tester);
    expect(find.text(FakeAssets.defaultFolder), findsOneWidget);
    await tapText(tester, 'Abrir carpeta');
    expect(assets.calls.last, 'reveal ${FakeAssets.defaultFolder}');
  });

  testWidgets('CA-03 CA-04 nothing happens until it is confirmed', (
    tester,
  ) async {
    await openSettings(tester);
    await tapText(tester, 'Cambiar ubicación');
    expect(find.text(_usbFolder), findsOneWidget);
    expect(isEnabled(tester, 'Abrir carpeta'), isFalse);

    await tapText(tester, 'Aplicar');
    Finder inDialog(String text) =>
        find.descendant(of: find.byType(Dialog), matching: find.text(text));
    for (final text in [
      'Mover la carpeta de recursos',
      '2 archivos',
      'De',
      FakeAssets.defaultFolder,
      'A',
      _usbFolder,
    ]) {
      expect(inDialog(text), findsOneWidget);
    }
    double heightOf(String label) => tester
        .getSize(
          find.ancestor(
            of: find.text(label),
            matching: find.bySubtype<ButtonStyleButton>(),
          ),
        )
        .height;
    for (final label in [
      'Cancelar',
      'Mover',
      'Aplicar',
      'Restablecer',
      'Cambiar ubicación',
      'Limpiar',
    ]) {
      expect(heightOf(label), 38, reason: label);
    }
    await tapText(tester, 'Cancelar');

    expect(assets.calls, isNot(contains('copy')));
    expect(assets.folders.keys, [FakeAssets.defaultFolder]);
    expect(bible.settings.assetLocation, isNull);
  });

  testWidgets('CA-04 canceling the system window changes nothing', (
    tester,
  ) async {
    assets.nextLocation = null;
    await openSettings(tester);

    await tapText(tester, 'Cambiar ubicación');

    expect(find.text(FakeAssets.defaultFolder), findsOneWidget);
    expect(isEnabled(tester, 'Aplicar'), isFalse);
  });

  testWidgets('CA-08 the originals are removed after saving the new place', (
    tester,
  ) async {
    await openSettings(tester);
    await chooseAndApply(tester);
    await tapText(tester, 'Mover');

    expect(bible.settings.assetLocation, _usb);
    expect(assets.folders, {
      _usbFolder: {'cielo.jpg', 'mar.png'},
    });
    expect(assets.calls.where((call) => !call.startsWith('read')).skip(1), [
      'copy',
      'open $_usbFolder',
      'remove ${FakeAssets.defaultFolder}',
    ]);
    expect(find.textContaining('ahora están en $_usbFolder'), findsOneWidget);
    expect(isEnabled(tester, 'Aplicar'), isFalse);
  });

  testWidgets('CA-12 the flame blocks the panel and keeps what is live', (
    tester,
  ) async {
    final gate = assets.copyGate = Completer<void>();
    await openSettings(tester);
    final live = shownState(tester);
    await chooseAndApply(tester);
    await tester.tap(find.text('Mover'));
    await tester.pumpAndSettle();

    expect(find.byType(MovingScreen), findsOneWidget);
    expect(find.text('Moviendo las imágenes'), findsOneWidget);
    for (final key in [
      LogicalKeyboardKey.escape,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await press(tester, key);
    }
    await pressHideText(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MovingScreen), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(MovingScreen), findsNothing);
    expect(shownState(tester), live);

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(liveText(tester), 'Tres, texto 3');
  });

  testWidgets('CA-09 a failed copy keeps the previous folder', (tester) async {
    assets.failsToCopy = true;
    await openSettings(tester);
    await chooseAndApply(tester);
    await tapText(tester, 'Mover');

    expect(bible.settings.assetLocation, isNull);
    expect(assets.folders.keys, [FakeAssets.defaultFolder]);
    expect(
      find.textContaining('Siguen en ${FakeAssets.defaultFolder}'),
      findsOneWidget,
    );
  });

  testWidgets('CA-09 without saving, the copies are undone', (tester) async {
    bible.failsToSaveSettings = true;
    await openSettings(tester);
    await chooseAndApply(tester);
    await tapText(tester, 'Mover');

    expect(assets.calls, contains('undo'));
    expect(assets.calls.where((call) => call.startsWith('remove')), isEmpty);
    expect(assets.folders.keys, [FakeAssets.defaultFolder]);
    expect(isEnabled(tester, 'Aplicar'), isTrue);
  });

  testWidgets('CA-08 a previous folder with more things is explained', (
    tester,
  ) async {
    assets.hasSubfolders = true;
    await openSettings(tester);
    await chooseAndApply(tester);
    await tapText(tester, 'Mover');

    expect(find.textContaining('no se borró'), findsOneWidget);
    expect(assets.folders, hasLength(2));
  });

  testWidgets('CA-07 a missing previous folder is never touched', (
    tester,
  ) async {
    bible.settings = const AppSettings(assetLocation: _usb);
    assets
      ..unavailable.add(_usbFolder)
      ..nextLocation = const AssetLocation(path: '/Users/iglesia');
    await openSettings(tester);
    expect(find.textContaining('No se puede usar'), findsOneWidget);

    await chooseAndApply(tester);
    await tapText(tester, 'Usar la nueva');

    expect(bible.settings.assetLocation?.path, '/Users/iglesia');
    expect(assets.calls, isNot(contains('copy')));
  });

  testWidgets('CA-07 the same place can be allowed again', (tester) async {
    bible.settings = const AppSettings(assetLocation: _usb);
    assets.nextLocation = _usb.copyWith(permission: 'new');
    await openSettings(tester);

    await chooseAndApply(tester);

    expect(bible.settings.assetLocation?.permission, 'new');
    expect(assets.calls, isNot(contains('copy')));
  });

  testWidgets('CA-07 a place that cannot be used changes nothing', (
    tester,
  ) async {
    assets.unavailable.add(_usbFolder);
    await openSettings(tester);

    await chooseAndApply(tester);

    expect(find.textContaining('No cambió nada'), findsOneWidget);
    expect(bible.settings.assetLocation, isNull);
  });
}
