import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/projection/close_guard.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

import '../../support/fake_bible.dart';
import '../../support/fake_display_gateway.dart';
import '../../support/fake_repositories.dart';
import '../../support/operator_panel.dart';

const _hall = Output(id: 'hall', name: 'Salón', width: 1920, height: 1080);

void main() {
  late FakeDisplayGateway gateway;
  late ProviderContainer container;
  late CloseGuard guard;

  final question = find.textContaining('Hay pantallas de proyección abiertas');

  Future<void> openApp(WidgetTester tester) async {
    gateway = FakeDisplayGateway();
    container = ProviderContainer(
      overrides: [
        displayGatewayProvider.overrideWithValue(gateway),
        ...FakeBible().overrides,
        servicePlanRepositoryProvider.overrideWithValue(
          FakeServicePlanRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
    guard = CloseGuard(container);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: PresenterApp(
          navigatorKey: guard.navigatorKey,
          home: const Scaffold(),
        ),
      ),
    );
  }

  Future<void> openOutput() =>
      container.read(outputsProvider.notifier).toggle(_hall);

  testWidgets('CA-04 without outputs it closes without asking', (tester) async {
    await openApp(tester);

    expect(await guard.confirmClose(), isTrue);

    await openOutput();
    await openOutput();
    expect(await guard.confirmClose(), isTrue);
    await tester.pump();
    expect(question, findsNothing);
  });

  testWidgets('CA-05 canceling changes nothing and it can ask again', (
    tester,
  ) async {
    await openApp(tester);
    await openOutput();
    container
        .read(projectionProvider.notifier)
        .project(longSong, longSong.fragments.first);
    final live = container.read(projectionProvider);

    for (var time = 0; time < 2; time++) {
      final answer = guard.confirmClose();
      await tester.pumpAndSettle();
      expect(question, findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(await answer, isFalse);
    }

    expect(container.read(projectionProvider), live);
    expect(gateway.calls, ['open hall']);
  });

  testWidgets('CA-06 it closes after confirming', (tester) async {
    await openApp(tester);
    await openOutput();

    final answer = guard.confirmClose();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();

    expect(await answer, isTrue);
  });

  testWidgets('CA-07 insisting does not ask twice', (tester) async {
    await openApp(tester);
    await openOutput();

    final answer = guard.confirmClose();
    await tester.pumpAndSettle();
    expect(await guard.confirmClose(), isFalse);
    await tester.pumpAndSettle();
    expect(question, findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(await answer, isFalse);
  });
}
