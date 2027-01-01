import 'package:core/core.dart';

enum SongBackgroundKind {
  motion('Animación'),
  media('Media'),
  none('Ninguno');

  new(this.label);

  final String label;

  static SongBackgroundKind of(SongBackground? background) =>
      switch (background) {
        SongMotion() => motion,
        SongImages() => media,
        null => none,
      };
}
