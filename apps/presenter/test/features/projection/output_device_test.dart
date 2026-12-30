import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/projection/widgets/connection_icon.dart';

import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';

const _monitor = Output(
  id: 'monitor',
  name: 'PA278QV',
  width: 2560,
  height: 1440,
  brand: 'ASUS',
  connection: OutputConnection.cable,
);
const _tablet = Output(
  id: 'tablet',
  name: 'Sidecar Display',
  width: 2138,
  height: 1332,
  connection: OutputConnection.sidecar,
  device: OutputDevice.tablet,
);
const _television = Output(
  id: 'tv',
  name: 'Samsung 6 Series (55)',
  width: 1920,
  height: 1080,
  connection: OutputConnection.airPlay,
);
const _unknown = Output(
  id: 'unknown',
  name: 'Proyector',
  width: 1920,
  height: 1080,
);

void main() {
  setUpAll(loadRealFonts);

  testWidgets('027 CA-07 each card has its resolution and its connection', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_monitor, _tablet, _television, _unknown]);
    final icons = <LineIcons>{};

    for (final (id, resolution, connection) in [
      ('monitor', '2560 × 1440 px', 'Cable'),
      ('tablet', '2138 × 1332 px', 'Sidecar'),
      ('tv', '1920 × 1080 px', 'AirPlay'),
    ]) {
      expect(inCard(id, find.text(resolution)), findsOneWidget);
      expect(inCard(id, find.text('Conexión')), findsOneWidget);
      expect(inCard(id, find.text(connection)), findsOneWidget);
      final icon = find.descendant(
        of: find.byType(ConnectionIcon),
        matching: find.byType(LineIcon),
      );
      icons.add(tester.widget<LineIcon>(inCard(id, icon)).icon);
    }

    expect(icons, hasLength(3));
    expect(inCard('unknown', find.text('1920 × 1080 px')), findsOneWidget);
    expect(inCard('unknown', find.text('Conexión')), findsNothing);
  });

  testWidgets('027 CA-07 the brand is in the hint of the name', (tester) async {
    await pumpOutputCards(tester, [_monitor, _unknown]);

    expect(inCard('monitor', find.byTooltip('PA278QV · ASUS')), findsOneWidget);
    expect(inCard('monitor', find.text('ASUS')), findsNothing);
    expect(
      tester.getSize(outputCard('unknown')),
      tester.getSize(outputCard('monitor')),
    );
  });

  testWidgets('027 CA-08 each device has its icon', (tester) async {
    await pumpOutputCards(tester, [_monitor, _tablet, _television, _unknown]);
    final icons = <LineIcons>{};

    for (final (id, device) in [
      ('monitor', 'monitor'),
      ('tablet', 'tablet'),
      ('tv', 'television'),
      ('unknown', 'monitor'),
    ]) {
      expect(outputIcon(id, device), findsOneWidget);
      final icon = find.descendant(
        of: outputIcon(id, device),
        matching: find.byType(LineIcon),
      );
      icons.add(tester.widget<LineIcon>(icon).icon);
    }

    expect(icons, hasLength(3));
  });
}
