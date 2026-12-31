import 'package:core/core.dart';

extension ServiceStepText on ServiceStep {
  int get number => index + 1;

  String get label => switch (this) {
    ServiceStep.welcome => 'Bienvenida',
    ServiceStep.reading => 'Lectura inicial',
    ServiceStep.music => 'Alabanza',
    ServiceStep.sermon => 'Predicación',
    ServiceStep.announcements => 'Anuncios',
    ServiceStep.files => 'Archivos',
  };

  String get help => switch (this) {
    ServiceStep.welcome =>
      'Este anuncio sale solo al abrir la app. Puedes cambiar el mensaje.',
    ServiceStep.reading =>
      'Un versículo o un rango para leer al iniciar el culto. '
          'No se proyecta solo.',
    ServiceStep.music => 'Busca y elige las canciones de este servicio.',
    ServiceStep.sermon =>
      'El tema, quién predica y los versículos que va a usar.',
    ServiceStep.announcements =>
      'Los que siempre van y los que son solo de este culto.',
    ServiceStep.files =>
      'Presentaciones en PDF y fotos de este servicio. '
          'Agregarlos no los proyecta.',
  };
}
