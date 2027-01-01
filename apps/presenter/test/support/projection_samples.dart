import 'package:core/core.dart';

const outputSizes = <(int, int)>[
  (1024, 768),
  (1280, 720),
  (1920, 1080),
  (2560, 1080),
  (3840, 2160),
];

const songLine = Fragment(
  id: 'line-1',
  text: 'Primera frase de ejemplo\nSegunda frase de ejemplo',
);

const nextSongLine = Fragment(id: 'line-2', text: 'Tercera frase');

const verse = Fragment(
  id: 'verse-16',
  text: 'Texto de ejemplo del versículo, con varias palabras',
  citation: 'Juan 3:16',
  attribution: 'RVR1960',
);

ProjectionState liveState(
  Fragment fragment, {
  ProjectionMode mode = ProjectionMode.normal,
}) => ProjectionState(
  liveContent: ProjectableContent(
    origin: const ContentOrigin(module: 'samples', id: 'sample-1'),
    title: 'Contenido de ejemplo',
    fragments: [fragment],
  ),
  liveFragment: fragment,
  mode: mode,
);
