import 'package:core/src/announcements/domain/announcement.dart';
import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/projectable_content.dart';

const defaultWelcome = 'Bienvenidos a Fraternidad Cristiana';

const welcomeOrigin = ContentOrigin(module: 'service', id: 'welcome');

const offeringAnnouncement = Announcement(
  id: 'offering',
  title: 'Ofrendas y diezmos',
  text: 'Ofrendas y diezmos',
);

ProjectableContent welcomeContent(String text) => ProjectableContent(
  origin: welcomeOrigin,
  title: 'Bienvenida',
  fragments: [Fragment(id: 'welcome', text: text.trim())],
);
