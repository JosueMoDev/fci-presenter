import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<List<ProjectableContent>> availableContentsProvider = Provider(
  (ref) => [
    _sample('songs', 'song-1', 'Canción de ejemplo', [
      for (var number = 1; number <= 12; number++)
        'Primera frase de la línea $number\nSegunda frase de la línea',
    ]),
    _sample('songs', 'song-2', 'Otra canción de ejemplo', [
      'Una frase corta',
      'Con tildes: corazón, canción',
    ]),
    _sample('announcements', 'announcement-1', 'Bienvenidos a casa', [
      'Bienvenidos a casa',
      'Nos alegra que estés aquí',
    ]),
    _sample('announcements', 'announcement-2', 'Unidos en oración', [
      'Unidos en oración',
      'Comparte tu petición con nuestro equipo',
    ]),
  ],
);

ProjectableContent _sample(
  String module,
  String id,
  String title,
  List<String> lines,
) => ProjectableContent(
  origin: ContentOrigin(module: module, id: id),
  title: title,
  fragments: [
    for (final (index, text) in lines.indexed)
      Fragment(id: '${index + 1}', text: text),
  ],
);
