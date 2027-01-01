import 'package:core/src/service_plan/domain/listed_texts.dart';

typedef PastedLine = ({String text, bool isSubpoint});

final _number = RegExp(
  r'^(?:punto\s+)?\d{1,2}\s*(?:[.)](?!\d)|[:\-–—](?=\s|$))',
  caseSensitive: false,
);
final _letter = RegExp(r'^(?:[a-z][.)]|o(?=\t))\s*', caseSensitive: false);
final _bullet = RegExp(r'^[•·▪◦‣●○*\-–—§]\s*');
final _indent = RegExp(r'^(?:\t| {2,}|\u00a0{2,})');

List<PastedLine> pastedLinesIn(String written) {
  final lines = <PastedLine>[];
  var isUnderNumber = false;
  for (final line in written.split(RegExp(r'[\r\n\u2028]+'))) {
    final tidy = line.trim();
    final isNumbered = _number.hasMatch(tidy);
    final isListed = _letter.hasMatch(tidy) || _bullet.hasMatch(tidy);
    final text = isNumbered
        ? listedTextsIn(tidy).firstOrNull ?? ''
        : tidy.replaceFirst(_letter, '').replaceFirst(_bullet, '').trim();
    if (text.isEmpty) continue;
    isUnderNumber = isUnderNumber || isNumbered;
    lines.add((
      text: text,
      isSubpoint:
          isUnderNumber && !isNumbered && (isListed || _indent.hasMatch(line)),
    ));
  }
  return lines;
}
