import 'package:material_ui/material_ui.dart';

enum LibrarySection {
  songs('Música', Icons.music_note_outlined),
  bible('Biblia', Icons.menu_book_outlined),
  announcements('Anuncios', Icons.campaign_outlined),
  outputs('Pantallas', Icons.desktop_windows_outlined);

  new(this.label, this.icon);

  final String label;
  final IconData icon;

  static LibrarySection ofModule(String module) => switch (module) {
    'announcements' => announcements,
    'bible' => bible,
    _ => songs,
  };
}
