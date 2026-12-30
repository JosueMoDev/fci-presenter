import 'package:core/core.dart';

String bibleFailureText(BibleFailure failure) => switch (failure) {
  BibleFailure.versionNotFound =>
    'Esta versión no está disponible. Elige una en la lista de versiones.',
  BibleFailure.unavailable => 'No se pudo leer la Biblia. Intenta de nuevo.',
};
