import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/confirmation_dialog.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';

class CloseGuard {
  new(this._container);

  final ProviderContainer _container;
  final navigatorKey = GlobalKey<NavigatorState>();
  bool _isAsking = false;

  Future<bool> confirmClose() async {
    if (_isAsking) return false;
    if (_container.read(outputsProvider).openIds.isEmpty) return true;
    final context = navigatorKey.currentContext;
    if (context == null) return true;
    _isAsking = true;
    try {
      return await askConfirmation(
        context,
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
}
