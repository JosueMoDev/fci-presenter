import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/projection/widgets/output_toggle.dart';

import '../../support/fake_display_gateway.dart';
import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/stuck_display_gateway.dart';
import '../../support/text_sizes.dart';

const _failure = 'No se pudo cambiar la salida. Intenta de nuevo.';

void main() {
  Future<void> pumpOutputs(
    WidgetTester tester,
    FakeDisplayGateway gateway,
  ) async {
    await pumpLibraryApp(
      tester,
      gateway: gateway,
      songs: FakeSongRepository([longSongEntity]),
    );
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(1));
    await openSection(tester, 'outputs');
    gateway.connect([monitor, tablet]);
    await tester.pumpAndSettle();
  }

  bool isEnabled(WidgetTester tester, String id) => tester
      .widget<ButtonStyleButton>(
        find.descendant(
          of: inCard(id, find.byType(OutputToggle)),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      )
      .enabled;

  testWidgets('025 CA-01 CA-02 CA-08 a stuck output only blocks itself', (
    tester,
  ) async {
    final gateway = StuckDisplayGateway();
    await pumpOutputs(tester, gateway);
    final live = shownState(tester);
    final answer = gateway.stuck['monitor'] = Completer();

    await pressInCard(tester, 'monitor', 'Proyectar');
    expect(isEnabled(tester, 'monitor'), isFalse);
    expect(isEnabled(tester, 'tablet'), isTrue);

    await pressInCard(tester, 'tablet', 'Proyectar');
    expect(inCard('tablet', find.text('Dejar de proyectar')), findsOneWidget);
    await pressInCard(tester, 'tablet', 'Dejar de proyectar');
    await pressInCard(tester, 'tablet', 'Proyectar');
    expect(isEnabled(tester, 'monitor'), isFalse);

    answer.complete(false);
    gateway.stuck.clear();
    await tester.pumpAndSettle();

    expect(find.text(_failure), findsOneWidget);
    expect(inCard('tablet', find.text('Dejar de proyectar')), findsOneWidget);
    expect(shownState(tester), live);

    await pressInCard(tester, 'monitor', 'Proyectar');
    expect(find.text(_failure), findsNothing);
    expect(inCard('monitor', find.text('Dejar de proyectar')), findsOneWidget);
  });

  testWidgets('025 CA-01 CA-02 closing can be stuck too', (tester) async {
    final gateway = StuckDisplayGateway();
    await pumpOutputs(tester, gateway);
    await pressInCard(tester, 'monitor', 'Proyectar');
    final answer = gateway.stuck['monitor'] = Completer();

    await pressInCard(tester, 'monitor', 'Dejar de proyectar');
    expect(isEnabled(tester, 'monitor'), isFalse);
    expect(isEnabled(tester, 'tablet'), isTrue);

    answer.complete(false);
    await tester.pumpAndSettle();
    expect(find.text(_failure), findsOneWidget);
    expect(inCard('monitor', find.text('Proyectar')), findsOneWidget);
    expect(isEnabled(tester, 'monitor'), isTrue);
  });

  testWidgets('025 CA-03 an unexpected error does not block the buttons', (
    tester,
  ) async {
    final gateway = StuckDisplayGateway()..broken.add('monitor');
    await pumpOutputs(tester, gateway);

    await pressInCard(tester, 'monitor', 'Proyectar');

    expect(tester.takeException(), isNull);
    expect(find.text(_failure), findsOneWidget);
    for (final id in ['monitor', 'tablet']) {
      expect(isEnabled(tester, id), isTrue);
    }
  });

  testWidgets('025 CA-07 a reconnected output keeps working', (tester) async {
    final gateway = FakeDisplayGateway();
    await pumpOutputs(tester, gateway);
    for (final id in ['monitor', 'tablet']) {
      await pressInCard(tester, id, 'Proyectar');
    }
    final live = shownState(tester);

    gateway.connect([tablet]);
    await tester.pumpAndSettle();
    gateway.connect([monitor, tablet]);
    await tester.pumpAndSettle();

    expect(shownState(tester), live);
    await pressInCard(tester, 'monitor', 'Dejar de proyectar');
    await pressInCard(tester, 'monitor', 'Proyectar');
    for (final id in ['monitor', 'tablet']) {
      expect(inCard(id, find.text('Dejar de proyectar')), findsOneWidget);
    }
  });

  testWidgets('025 CA-11 nothing projects when the app opens again', (
    tester,
  ) async {
    await pumpOutputs(tester, FakeDisplayGateway());
    for (final id in ['monitor', 'tablet']) {
      await pressInCard(tester, id, 'Proyectar');
    }

    await tester.pumpWidget(const SizedBox.shrink());
    final reopened = FakeDisplayGateway();
    await pumpOutputs(tester, reopened);

    expect(reopened.calls, isEmpty);
    for (final id in ['monitor', 'tablet']) {
      expect(inCard(id, find.text('Proyectar')), findsOneWidget);
      expect(inCard(id, find.text('Sin proyectar')), findsWidgets);
    }
  });
}
