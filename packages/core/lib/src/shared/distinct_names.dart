import 'package:core/src/shared/search_text.dart';

List<String> distinctNames(Iterable<String> names) {
  final byKey = <String, String>{};
  for (final name in names.map((name) => name.trim())) {
    if (name.isEmpty) continue;
    byKey.putIfAbsent(searchWords(name).join(' '), () => name);
  }
  return byKey.values.toList();
}
