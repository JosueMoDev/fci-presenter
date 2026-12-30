import 'package:presenter/design_system/line_icons.dart';

enum LibrarySection {
  songs('Música', LineIcons.music),
  bible('Biblia', LineIcons.book),
  announcements('Anuncios', LineIcons.megaphone),
  service('Mi servicio', LineIcons.checklist),
  outputs('Pantallas', LineIcons.screen),
  settings('Ajustes', LineIcons.sliders);

  new(this.label, this.icon);

  final String label;
  final LineIcons icon;
}
