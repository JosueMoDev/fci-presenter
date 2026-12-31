import 'package:presenter/features/library/library_section.dart';

typedef HelpKey = ({String keys, String action});
typedef HelpGroup = ({String name, String title, List<HelpKey> keys});

const HelpGroup _general = (
  name: 'general',
  title: 'En todas las pestañas',
  keys: [
    (keys: '↓ →', action: 'Proyecta la línea o el versículo siguiente'),
    (keys: '↑ ←', action: 'Proyecta el anterior'),
    (
      keys: 'Espacio',
      action: 'Pausa o sigue el video, o las imágenes que pasan solas',
    ),
    (keys: '← →', action: 'Con un video en vivo, 10 segundos atrás o adelante'),
    (keys: '1 2 3… Enter', action: 'Proyecta esa línea o ese versículo'),
    (keys: '⌥ ⌫', action: 'Quita o devuelve el texto y deja el fondo'),
    (keys: '⌘ ⌫', action: 'Limpia lo que está en vivo'),
    (keys: '⌘ ← →', action: 'Cambia de pestaña'),
    (keys: '⌘ L', action: 'Abre los libros de la Biblia'),
    (keys: 'Esc', action: 'Cancela, quita la marca o vuelve a la lista'),
    (keys: 'Tab', action: 'Pasa al control siguiente. Con ⇧, al anterior'),
    (keys: '⇧ ↓ ↑ ← →', action: 'Va al control más cercano en esa dirección'),
    (keys: 'Espacio', action: 'Activa el control con foco, igual que Enter'),
    (keys: 'F1', action: 'Abre esta ayuda'),
  ],
);

const HelpGroup _editor = (
  name: 'editor',
  title: 'Al escribir una canción o un anuncio',
  keys: [
    (keys: '⌘ S', action: 'Guarda'),
    (keys: 'Esc', action: 'Cancela. Con cambios, pregunta antes'),
  ],
);

const List<HelpKey> _list = [
  (keys: '⌘ K', action: 'Va al buscador'),
  (keys: '↓ ↑', action: 'En el buscador, pasan de un resultado a otro'),
  (keys: '⌘ ↓ ↑', action: 'Marcan una fila, sin proyectar'),
  (keys: 'Enter', action: 'Abre la fila marcada'),
  (keys: '⌥ Enter', action: 'La proyecta'),
  (keys: '⌘ Enter', action: 'La agrega a Mi servicio'),
  (keys: '⌫', action: 'La borra, después de confirmar'),
];

const HelpGroup _songs = (
  name: 'songs',
  title: 'Música',
  keys: [..._list, (keys: '⌘ N', action: 'Escribe una canción nueva')],
);

const HelpGroup _announcements = (
  name: 'announcements',
  title: 'Anuncios',
  keys: [..._list, (keys: '⌘ N', action: 'Escribe un anuncio nuevo')],
);

const HelpGroup _bible = (
  name: 'bible',
  title: 'Biblia',
  keys: [
    (keys: '⌘ K', action: 'Va al buscador'),
    (keys: '⌘ ↓ ↑', action: 'Recorren los versículos o los resultados'),
    (keys: 'Enter', action: 'Proyecta el versículo o abre el resultado'),
    (keys: '⌘ Enter', action: 'Agrega el versículo a Mi servicio'),
    (keys: '⌥ ← →', action: 'Cambia de versión'),
  ],
);

const HelpGroup _service = (
  name: 'service',
  title: 'Mi servicio',
  keys: [
    (keys: '⌥ ← →', action: 'Cambia de paso'),
    (keys: '⌘ ↓ ↑', action: 'Marcan un elemento, sin proyectar'),
    (
      keys: '⌥ Enter',
      action:
          'Proyecta el elemento marcado. En Mi servicio, también lo detiene',
    ),
    (keys: '⌘ P', action: 'Elige en qué pantalla, con dos o más proyectando'),
    (keys: 'Enter', action: 'Lo abre'),
    (keys: '⌥ ↓ ↑', action: 'Lo mueven dentro de su paso'),
    (keys: '⌫', action: 'Lo quita'),
    (keys: '⌘ K', action: 'Va al primer campo del paso'),
  ],
);

List<HelpGroup> helpFor(LibrarySection section) {
  const groups = [_general, _songs, _bible, _announcements, _service, _editor];
  return [
    ...groups.where((group) => group.name == section.name),
    ...groups.where((group) => group.name != section.name),
  ];
}

String keysFor(String keys, {required bool isApple}) => isApple
    ? keys
    : keys
          .replaceAll('⌘', 'Ctrl')
          .replaceAll('⌥', 'Alt')
          .replaceAll('⌫', 'Retroceso');
