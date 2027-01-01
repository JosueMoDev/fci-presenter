import 'package:core/src/shared/new_id.dart';

final RegExp _pattern = RegExp(r'^servicio-[0-9a-z-]+\.(pdf|jpg|png|mp4|mov)$');

String newServiceFileName(String extension) => 'servicio-${newId()}.$extension';

bool isServiceFileName(String name) => _pattern.hasMatch(name);
