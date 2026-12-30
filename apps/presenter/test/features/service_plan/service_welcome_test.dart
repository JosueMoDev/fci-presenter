import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

const _hall = Output(id: 'hall', name: 'Salón', width: 1920, height: 1080);
final ServicePlan _plan = const ServicePlan(
  sermon: Sermon(topic: 'La fe', preacher: 'Ana Ruiz'),
).add(praise.toProjectable());

void main() {
  Future<bool?> askToClose(
    WidgetTester tester,
    ServiceApp app, {
    String? answering,
  }) async {
    bool? canClose;
    final question = app.guard.confirmClose().then((it) => canClose = it);
    await tester.pumpAndSettle();
    if (answering != null) {
      await tester.tap(find.text(answering).last);
      await tester.pumpAndSettle();
      await question;
    }
    return canClose;
  }

  testWidgets('CA-02 the welcome is live and no output opens itself', (
    tester,
  ) async {
    final app = ServiceApp();
    await app.open(tester);
    app.gateway.connect([_hall]);
    await tester.pumpAndSettle();

    expect(app.liveText, welcomeText);
    expect(app.live.liveContent?.title, 'Bienvenida');
    expect(find.text('En vivo: Bienvenida'), findsOneWidget);
    expect(app.gateway.calls, isEmpty);
  });

  testWidgets('CA-03 an unfinished service continues where it was', (
    tester,
  ) async {
    final app = ServiceApp(plan: _plan);
    await app.open(tester);
    await openStep(tester, ServiceStep.music);
    await projectRow(tester, planRow(ServiceSection.music, 0));
    expect(app.liveText, 'Uno');

    await app.open(tester);

    expect(app.liveText, 'Uno');
    await openStep(tester, ServiceStep.music);
    expect(planRow(ServiceSection.music, 0), findsOneWidget);
  });

  testWidgets('CA-03 a finished service starts with the welcome', (
    tester,
  ) async {
    final app = ServiceApp(plan: _plan);
    await app.open(tester);
    await tapAndSettle(tester, find.text('Finalizar servicio'));
    await tapAndSettle(tester, find.text('Finalizar'));
    expect(app.live, const ProjectionState());

    await app.open(tester);

    expect(app.liveText, welcomeText);
  });

  testWidgets('CA-03 the live welcome comes back with its last text', (
    tester,
  ) async {
    final app = ServiceApp();
    await app.open(tester);
    await write(tester, 'welcome-text', 'Hola a todos');

    await app.open(tester);

    expect(app.liveText, 'Hola a todos');
  });

  testWidgets('CA-04 with nothing to finish it closes without asking', (
    tester,
  ) async {
    final app = ServiceApp();
    await app.open(tester);

    expect(await askToClose(tester, app), isTrue);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('CA-04 canceling keeps the app and the service', (tester) async {
    final app = ServiceApp(plan: _plan);
    await app.open(tester);
    final live = app.live;

    expect(await askToClose(tester, app), isNull);
    expect(find.text('¿Finalizar el servicio?'), findsOneWidget);
    expect(find.textContaining('pantallas de proyección'), findsNothing);
    await tapAndSettle(tester, find.text('Cancelar'));

    expect(await askToClose(tester, app, answering: 'Cancelar'), isFalse);
    expect(app.service.plan, _plan);
    expect(app.live, live);
  });

  testWidgets('CA-04 closing without finishing keeps everything', (
    tester,
  ) async {
    final app = ServiceApp(plan: _plan);
    await app.open(tester);

    expect(
      await askToClose(tester, app, answering: 'Cerrar sin finalizar'),
      isTrue,
    );
    expect(app.service.plan, _plan);
  });

  testWidgets('CA-04 finishing and closing starts clean the next time', (
    tester,
  ) async {
    final app = ServiceApp(plan: _plan);
    await app.open(tester);
    await openStep(tester, ServiceStep.music);
    await projectRow(tester, planRow(ServiceSection.music, 0));

    expect(
      await askToClose(tester, app, answering: 'Finalizar y cerrar'),
      isTrue,
    );
    expect(app.service.plan, const ServicePlan());
    expect(app.session.session?.projection, const ProjectionState());
  });

  testWidgets('CA-04 one window warns about the open outputs too', (
    tester,
  ) async {
    final app = ServiceApp(plan: _plan);
    await app.open(tester);
    app.gateway.connect([_hall]);
    await tester.pumpAndSettle();
    await openSection(tester, 'outputs');
    await tapAndSettle(tester, find.text('Proyectar').last);

    await askToClose(tester, app);

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('¿Finalizar el servicio?'), findsOneWidget);
    expect(
      find.textContaining('Hay pantallas de proyección abiertas'),
      findsOneWidget,
    );
  });

  testWidgets('CA-04 a verse projected without a service also asks', (
    tester,
  ) async {
    final app = ServiceApp();
    await app.open(tester);
    await openSection(tester, 'songs');
    await tapAndSettle(tester, keyed('open-forever'));
    await tapAndSettle(tester, lineTile(1));

    await askToClose(tester, app);

    expect(find.text('¿Finalizar el servicio?'), findsOneWidget);
  });

  testWidgets('CA-04 if it cannot finish the app stays open', (tester) async {
    final app = ServiceApp(plan: _plan);
    await app.open(tester);
    app.service.fails = true;

    expect(
      await askToClose(tester, app, answering: 'Finalizar y cerrar'),
      isFalse,
    );
    expect(find.textContaining('No se pudo'), findsWidgets);
    expect(app.liveText, welcomeText);
  });

  testWidgets('CA-05 finishing is confirmed and can be recovered', (
    tester,
  ) async {
    final app = ServiceApp(plan: _plan);
    await app.open(tester);
    await write(tester, 'welcome-text', 'Hola a todos');

    await tapAndSettle(tester, find.text('Finalizar servicio'));
    await tapAndSettle(tester, find.text('Cancelar'));
    expect(app.service.plan.items, _plan.items);

    await tapAndSettle(tester, find.text('Finalizar servicio'));
    await tapAndSettle(tester, find.text('Finalizar'));
    expect(app.live, const ProjectionState());
    expect(app.service.plan, const ServicePlan(welcome: 'Hola a todos'));

    await tapAndSettle(tester, find.text('Recuperar el anterior'));
    expect(app.service.plan, _plan.copyWith(welcome: 'Hola a todos'));
    expect(app.live, const ProjectionState());
  });

  testWidgets('CA-06 writing changes the sample and not what is live', (
    tester,
  ) async {
    final app = ServiceApp();
    await app.open(tester);

    await write(tester, 'welcome-text', 'Hola a todos');

    final sample = keyed('welcome-sample');
    expect(
      inside(sample, find.text('Hola a todos', findRichText: true)),
      findsOneWidget,
    );
    expect(app.liveText, welcomeText);
    expect(app.service.plan.welcome, 'Hola a todos');

    await tapAndSettle(tester, keyed('project-welcome'));
    expect(app.liveText, 'Hola a todos');
  });

  testWidgets('CA-06 an empty welcome is neither saved nor projected', (
    tester,
  ) async {
    final app = ServiceApp();
    await app.open(tester);

    await write(tester, 'welcome-text', '  ');

    expect(app.service.plan.welcome, welcomeText);
    expect(
      tester.widget<ButtonStyleButton>(keyed('project-welcome')).enabled,
      isFalse,
    );
  });

  testWidgets('CA-19 without a service everything projects as always', (
    tester,
  ) async {
    const notice = Announcement(id: 'n', title: 'Retiro', text: 'Pronto');
    final app = ServiceApp(announcements: [notice]);
    await app.open(tester);

    await openSection(tester, 'songs');
    await tapAndSettle(tester, keyed('open-praise'));
    await tapAndSettle(tester, lineTile(2));
    expect(app.liveText, 'Dos');

    await openSection(tester, 'announcements');
    await projectRow(tester, keyed('open-n'));
    expect(app.liveText, 'Pronto');
  });
}
