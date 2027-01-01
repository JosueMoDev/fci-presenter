import 'package:core/core.dart';

String rejectedFileText(RejectedFile file) =>
    '${file.name}: ${_reasonOf(file.reason)}';

String _reasonOf(FileFailure reason) => switch (reason) {
  FileFailure.unsupported => 'solo se pueden agregar PDF, JPG, PNG, MP4 y MOV.',
  FileFailure.unreadable => 'no se pudo leer. Agrégalo otra vez.',
  FileFailure.damaged => 'está dañado y no se puede abrir.',
  FileFailure.needsPassword => 'tiene contraseña. Guárdalo sin ella.',
  FileFailure.notConverted => 'no se pudo convertir.',
  FileFailure.notSaved =>
    'no se pudo guardar. Revisa la carpeta de imágenes en Ajustes.',
};
