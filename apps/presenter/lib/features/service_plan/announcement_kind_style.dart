import 'dart:ui';

import 'package:core/core.dart';
import 'package:presenter/design_system/line_icons.dart';

extension AnnouncementKindStyle on AnnouncementKind {
  String get label => switch (this) {
    AnnouncementKind.offering => 'Fijo',
    AnnouncementKind.notice => 'Aviso',
    AnnouncementKind.birthday => 'Cumpleaños',
    AnnouncementKind.christmas => 'Navidad',
  };

  LineIcons get icon => switch (this) {
    AnnouncementKind.offering => LineIcons.coins,
    AnnouncementKind.notice => LineIcons.megaphone,
    AnnouncementKind.birthday => LineIcons.cake,
    AnnouncementKind.christmas => LineIcons.snowflake,
  };

  Color colorIn(Brightness brightness) => switch ((this, brightness)) {
    (AnnouncementKind.offering, Brightness.dark) => const Color(0xFFF2C14E),
    (AnnouncementKind.notice, Brightness.dark) => const Color(0xFF7CC4F5),
    (AnnouncementKind.birthday, Brightness.dark) => const Color(0xFFF58FB0),
    (AnnouncementKind.christmas, Brightness.dark) => const Color(0xFFCBE6FF),
    (AnnouncementKind.offering, Brightness.light) => const Color(0xFF8A5A00),
    (AnnouncementKind.notice, Brightness.light) => const Color(0xFF0B629C),
    (AnnouncementKind.birthday, Brightness.light) => const Color(0xFFB02358),
    (AnnouncementKind.christmas, Brightness.light) => const Color(0xFF2F5F8F),
  };
}
