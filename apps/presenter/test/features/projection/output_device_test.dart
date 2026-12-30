import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
);
const _tablet = Output(
  id: 'tablet',
  name: 'Sidecar Display',
  width: 2138,
  height: 1332,
  brand: 'Apple',
  device: OutputDevice.tablet,
);
const _unknown = Output(
  id: 'unknown',
  name: 'Proyector',
  width: 1920,
  height: 1080,
);

void main() {
  setUpAll(loadRealFonts);

  testWidgets('CA-05 the brand is below the name', (tester) async {
    await pumpOutputCards(tester, [_monitor, _tablet]);

    final name = tester.getRect(inCard('monitor', find.text('PA278QV')));
    final brand = tester.getRect(inCard('monitor', find.text('ASUS')));
    expect(brand.top, greaterThanOrEqualTo(name.bottom));
    expect(brand.left, name.left);
    expect(inCard('tablet', find.text('Apple')), findsOneWidget);
  });

  testWidgets('CA-01 CA-05 an unknown brand keeps both cards equal', (
    tester,
  ) async {
    await pumpOutputCards(tester, [_monitor, _unknown]);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(outputCard('unknown')),
      tester.getSize(outputCard('monitor')),
    );
  });

  testWidgets('CA-06 each connection has its icon and its name', (
    tester,
  ) async {
    final icons = <LineIcons>{};
    for (final (connection, name) in [
      (OutputConnection.cable, 'Cable'),
      (OutputConnection.airPlay, 'AirPlay'),
      (OutputConnection.sidecar, 'Sidecar'),
    ]) {
      await pumpOutputCards(tester, [
        _monitor.copyWith(connection: connection),
        _unknown,
      ]);

      final icon = find.descendant(
        of: find.byType(ConnectionIcon),
        matching: find.byType(LineIcon),
      );
      expect(inCard('monitor', icon), findsOneWidget);
      final tooltip = tester.widget<Tooltip>(
        find.descendant(
          of: find.byType(ConnectionIcon),
          matching: find.byType(Tooltip),
        ),
      );
      expect(tooltip.message, name);
      expect(inCard('monitor', find.bySemanticsLabel(name)), findsOneWidget);
      expect(inCard('monitor', find.text('Conexión')), findsOneWidget);
      expect(inCard('unknown', find.text('Conexión')), findsNothing);
      icons.add(tester.widget<LineIcon>(icon).icon);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    expect(icons, hasLength(3));
  });

  testWidgets('CA-09 only Sidecar is drawn as a tablet', (tester) async {
    await pumpOutputCards(tester, [_monitor, _tablet]);

    Finder drawing(String name) => find.byKey(ValueKey('drawing-$name'));
    expect(inCard('monitor', drawing('monitor')), findsOneWidget);
    expect(inCard('monitor', drawing('tablet')), findsNothing);
    expect(inCard('tablet', drawing('tablet')), findsOneWidget);
    expect(inCard('tablet', drawing('monitor')), findsNothing);
  });
}
