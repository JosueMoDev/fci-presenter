import 'package:core/src/projection/domain/fragment.dart';

final _lineBreak = RegExp(r'\r\n?');
final _blankLines = RegExp(r'\n\s*\n');

List<String> projectableLines(String text) => [
  for (final block in text.replaceAll(_lineBreak, '\n').split(_blankLines))
    if (block.trim().isNotEmpty)
      block.trim().split('\n').map((phrase) => phrase.trim()).join('\n'),
];

List<Fragment> lineFragments(String text) => [
  for (final (index, line) in projectableLines(text).indexed)
    Fragment(id: 'line-${index + 1}', text: line),
];
