import 'package:display/display.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';

ProviderContainer createPresenterContainer() => ProviderContainer(
  overrides: [
    displayGatewayProvider.overrideWith((ref) {
      final gateway = WindowDisplayGateway(
        buildOutput: () => UncontrolledProviderScope(
          container: ref.container,
          child: const LiveOutput(),
        ),
      );
      ref.onDispose(gateway.dispose);
      return gateway;
    }),
  ],
);

void runPresenter(ProviderContainer container) => runOperatorApp(
  title: PresenterApp.title,
  app: UncontrolledProviderScope(
    container: container,
    child: const PresenterApp(),
  ),
);
