import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/confirmation_dialog.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/session_keeper.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/finish_question.dart';

class CloseGuard {
  new(this._container);

  final ProviderContainer _container;
  final navigatorKey = GlobalKey<NavigatorState>();
  bool _isAsking = false;

  Future<bool> confirmClose() async {
    if (_isAsking) return false;
    final hasOutputs = _container.read(outputsProvider).openIds.isNotEmpty;
    final hasService = hasUnfinishedService(_container);
    if (!hasOutputs && !hasService) return true;
    final context = navigatorKey.currentContext;
    if (context == null) return true;
    _isAsking = true;
    try {
      if (hasService) {
        final choice = await askToFinish(context, hasOutputs: hasOutputs);
        return await _closeAfter(choice);
      }
      return await askConfirmation(
        context,
        icon: LineIcons.power,
        title: 'Cerrar la app',
        message:
            'Hay pantallas de proyección abiertas. '
            'Si cierras, dejan de mostrar el contenido.',
        confirmLabel: 'Cerrar',
      );
    } finally {
      _isAsking = false;
    }
  }

  Future<bool> _closeAfter(CloseChoice choice) async {
    switch (choice) {
      case CloseChoice.cancel:
        return false;
      case CloseChoice.close:
        return true;
      case CloseChoice.finishAndClose:
        final hasFinished = await _container
            .read(servicePlanProvider.notifier)
            .finish();
        if (hasFinished) await saveSession(_container);
        return hasFinished;
    }
  }
}
